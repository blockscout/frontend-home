import fs from 'fs';
import { pathToFileURL } from 'url';

import type { FlagSpec } from '../cli/flags';
import { parseArgs as parseFlags } from '../cli/flags';
import { CONFIG_FILE as SCOPE_CONFIG_FILE, loadConfig as loadScopeConfig } from '../code-complexity/config';
import { createScopeRule } from '../code-complexity/select/scope';
import type { MutationTestingConfig } from './config';
import { CONFIG_FILE, HTML_REPORT_FILE, loadConfig, MINUTE_MS, OUTPUT_DIR } from './config';
import { formatFindings } from './render/findings';
import { githubAnnotations, stepSummary, truncationAnnotation } from './render/github';
import { formatTable } from './render/table';
import { formatTruncationNotice } from './render/truncation';
import type { MutateTarget, Selection } from './select/files';
import { selectFiles } from './select/files';
import type { RunOutcome } from './stryker/invoke';
import { runStryker } from './stryker/invoke';
import { acquireLock, formatHeldMessage, formatStaleMessage, releaseLock } from './stryker/lock';
import type { Findings } from './stryker/report';
import { buildFileScores, collectFindings, isFailingRun } from './stryker/report';
import type { RunResults } from './stryker/results';
import { readResults, testedNothing } from './stryker/results';

interface CliOptions {
  baseRef: string;
  diffSelected: boolean;
  focusPaths: Array<string>;
  budgetMs: number;
}

export interface CliDefaults {
  readonly baseRef: string;
  readonly budgetMinutes: number;
}

const USAGE = `Usage:
  mutation-testing
      Full mode (default): mutate every in-scope file that has a co-located vitest spec.

  mutation-testing <path...>
      Focused mode: mutate the given files. A file with no spec beside it is skipped.

  mutation-testing --changed[=<ref>] [--base <ref>]
      Diff mode: mutate only the lines this branch changed vs the base ref, resolved through the
      merge-base, so uncommitted edits count and base-branch churn does not.

  --budget <minutes>
      Wall-clock bound on the run. At expiry the run is stopped and everything tested so far is
      reported, marked as truncated.

  A file is mutated only when a vitest spec sits beside it (X.spec.ts / X.spec.tsx, or the X.isolated.spec form, next to
  X.ts / X.tsx) — an untested file would otherwise produce a run of unkillable mutants. In every mode, the
  lines inside a jsx render body are left alone. When the selection comes out empty the run says why
  and exits 0 without starting Stryker.

  The scope and the base ref default to ${ SCOPE_CONFIG_FILE } in the working directory, the budget
  and the Stryker settings to ${ CONFIG_FILE } beside it.`;

// A budget of zero or less would stop the run before it started, and a misspelt value must not
// silently fall back to the default — either way the flag would lie about what bounds the run.
function parseBudgetMinutes(value: string): number {
  const minutes = Number(value);
  if (!Number.isFinite(minutes) || minutes <= 0) throw new Error(`--budget takes a positive number of minutes, got: ${ value }`);
  return minutes;
}

const FLAGS: ReadonlyMap<string, FlagSpec<CliOptions>> = new Map<string, FlagSpec<CliOptions>>([
  [ '--changed', { kind: 'optional', apply: (options, value) => {
    options.diffSelected = true;
    if (value !== undefined) options.baseRef = value;
  } } ],
  [ '--base', { kind: 'value', apply: (options, value) => {
    options.diffSelected = true;
    options.baseRef = value;
  } } ],
  [ '--budget', { kind: 'value', apply: (options, value) => {
    options.budgetMs = parseBudgetMinutes(value) * MINUTE_MS;
  } } ],
]);

export function parseArgs(argv: ReadonlyArray<string>, defaults: CliDefaults): CliOptions {
  const { options, rest } = parseFlags<CliOptions>(argv, FLAGS, {
    baseRef: defaults.baseRef,
    diffSelected: false,
    focusPaths: [],
    budgetMs: defaults.budgetMinutes * MINUTE_MS,
  }, { kind: 'reject', usage: USAGE });

  options.focusPaths = rest;
  return options;
}

function describeSelection(options: CliOptions): string {
  if (options.focusPaths.length > 0) return options.focusPaths.join(', ');
  if (options.diffSelected) return `--changed vs ${ options.baseRef }`;
  return 'every eligible file';
}

// Taken only once there is something to run: an empty selection never touches the shared output, so
// it has nothing to protect and must not refuse because of a run that does.
function lockCheckout(options: CliOptions): void {
  fs.mkdirSync(OUTPUT_DIR, { recursive: true });
  const attempt = acquireLock(describeSelection(options));
  if (attempt.outcome === 'held') throw new Error(formatHeldMessage(attempt.holder));
  if (attempt.staleLockRemoved !== undefined) console.error(formatStaleMessage(attempt.staleLockRemoved));
}

function reportSelection(selection: Extract<Selection, { outcome: 'selected' }>): void {
  for (const file of selection.ineligible) {
    console.error(`› skipped ${ file }: no co-located vitest spec`);
  }
  console.error(`› Mutating ${ selection.targets.length } file(s)…`);
}

// Stryker writes the html report only when a whole run finishes, and ./stryker/invoke.ts deletes the
// previous one before starting — so the file existing is what makes the path this run's.
function reportHtmlLocation(): void {
  if (!fs.existsSync(HTML_REPORT_FILE)) return;
  console.log(`\nFull report: ${ pathToFileURL(HTML_REPORT_FILE).href }`);
}

function formatReport(results: RunResults, findings: Findings, budgetMs: number): string {
  const sections = [ formatTable(buildFileScores(results.report)) ];
  if (results.truncated) sections.push(formatTruncationNotice(results, budgetMs));
  sections.push(formatFindings(findings));
  return sections.join('\n\n');
}

interface Run {
  readonly targets: ReadonlyArray<MutateTarget>;
  readonly budgetMs: number;
  readonly config: MutationTestingConfig;
}

// A log group folds Stryker's own narration away in CI instead of silencing it: when Stryker fails,
// its output is the diagnosis.
async function runGrouped({ targets, budgetMs, config }: Run): Promise<RunOutcome> {
  if (!process.env.GITHUB_ACTIONS) return runStryker(targets, budgetMs, config);

  console.log('::group::Stryker output');
  try {
    return await runStryker(targets, budgetMs, config);
  } finally {
    console.log('::endgroup::');
  }
}

// Under $GITHUB_ACTIONS, repeat the findings as annotation directives so they land on the PR diff.
// The plain-stdout report has already been printed, and is what a local run reads.
function emitGithubActionsOutput(findings: Findings, results: RunResults, budgetMs: number): void {
  for (const annotation of githubAnnotations(findings)) console.log(annotation);
  if (results.truncated) console.log(truncationAnnotation(formatTruncationNotice(results, budgetMs)));
}

// $GITHUB_STEP_SUMMARY is absent in Actions runtimes that provide no summary file.
function writeStepSummary(report: string): void {
  const summaryFile = process.env.GITHUB_STEP_SUMMARY;
  if (summaryFile === undefined) return;
  fs.appendFileSync(summaryFile, stepSummary(report));
}

const HELP_FLAGS: ReadonlySet<string> = new Set([ '--help', '-h' ]);

// The working directory is the consumer's package root: both config files are read there, and every path in
// them and on the command line is relative to it.
export async function main(argv: ReadonlyArray<string>): Promise<void> {
  // Answered before the configs are read, so that the usage text is there for a repository with no config yet.
  if (argv.some((arg) => HELP_FLAGS.has(arg))) {
    console.log(USAGE);
    return;
  }

  const cwd = process.cwd();
  // The complexity gate's scope and base ref, so that the two gates of a consumer select alike.
  const scopeConfig = loadScopeConfig(cwd);
  const config = loadConfig(cwd);
  const options = parseArgs(argv, { baseRef: scopeConfig.baseRef, budgetMinutes: config.budgetMinutes });
  const selection = selectFiles(options, cwd, createScopeRule(scopeConfig.scope));

  if (selection.outcome === 'empty') {
    console.log(selection.reason);
    return;
  }

  lockCheckout(options);
  reportSelection(selection);
  let results: RunResults;
  try {
    results = readResults(await runGrouped({ targets: selection.targets, budgetMs: options.budgetMs, config }));
  } finally {
    releaseLock();
  }
  const findings = collectFindings(results.report);

  const report = formatReport(results, findings, options.budgetMs);
  console.log(report);

  if (process.env.GITHUB_ACTIONS) {
    emitGithubActionsOutput(findings, results, options.budgetMs);
    writeStepSummary(report);
  } else {
    reportHtmlLocation();
  }

  if (isFailingRun(findings) || testedNothing(results)) process.exitCode = 1;
}
