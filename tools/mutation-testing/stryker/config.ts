import type { MutationTestingConfig } from '../config';
import { HTML_REPORT_FILE, JSON_REPORT_FILE, OUTPUT_DIR, SANDBOX_DIR } from '../config';

// The Stryker configuration of a run, built from the consumer's settings. Everything the rest of the tool
// reads back or depends on is set here and not by the consumer: the reporters and where they write, the
// sandbox, and what the gate measures. Why each fixed setting is what it is: ../docs/SCOPE.md and
// ../docs/RUNNING.md.

// Every mutator class but the five logic ones: conditional expressions, equality, logical and arithmetic
// operators, and boolean literals.
const EXCLUDED_MUTATIONS: ReadonlyArray<string> = [
  'ArrayDeclaration',
  'ArrowFunction',
  'AssignmentOperator',
  'BlockStatement',
  'CallExpression',
  'MethodExpression',
  'ObjectLiteral',
  'OptionalChaining',
  'Regex',
  'StringLiteral',
  'UnaryOperator',
  'UpdateOperator',
];

// The name ./streaming-reporter.mts registers its reporter under.
export const STREAM_REPORTER_NAME = 'stream';

export function buildStrykerConfig(config: MutationTestingConfig): Record<string, unknown> {
  return {
    packageManager: 'pnpm',
    testRunner: 'vitest',
    ...(config.vitestConfig === undefined ? {} : { vitest: { configFile: config.vitestConfig } }),
    // Named explicitly: Stryker finds plugins by globbing its own node_modules scope, which pnpm's
    // isolated layout leaves empty.
    plugins: [ '@stryker-mutator/vitest-runner' ],
    reporters: [ 'json', 'html', STREAM_REPORTER_NAME ],
    jsonReporter: { fileName: JSON_REPORT_FILE },
    htmlReporter: { fileName: HTML_REPORT_FILE },
    tempDirName: SANDBOX_DIR,
    ignoreStatic: true,
    timeoutMS: config.timeoutMs,
    ...(config.dryRunTimeoutMinutes === undefined ? {} : { dryRunTimeoutMinutes: config.dryRunTimeoutMinutes }),
    mutator: { excludedMutations: EXCLUDED_MUTATIONS },
    // Last, so that an allowlist of the consumer cannot bring the run's own output into the sandbox.
    ignorePatterns: [ ...config.ignorePatterns, `/${ OUTPUT_DIR }` ],
  };
}
