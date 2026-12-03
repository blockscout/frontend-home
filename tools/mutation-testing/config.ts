import fs from 'node:fs';
import path from 'node:path';

// Per-repository settings, read from `mutation-testing.config.json` in the directory the gate runs in. Every
// path in the file is relative to that directory. What each key means for the gate: ./docs/RUNNING.md.

export const CONFIG_FILE = 'mutation-testing.config.json';

export interface MutationTestingConfig {
  readonly budgetMinutes: number;
  readonly timeoutMs: number;
  readonly vitestConfig: string | undefined;
  readonly ignorePatterns: ReadonlyArray<string>;
  readonly dryRunTimeoutMinutes: number | undefined;
}

// Everything a run writes sits in this one directory of the consumer, which the consumer git-ignores.
export const OUTPUT_DIR = '.mutation-testing';

export const STRYKER_CONFIG_FILE = path.join(OUTPUT_DIR, 'stryker.config.json');
export const JSON_REPORT_FILE = path.join(OUTPUT_DIR, 'reports', 'mutation.json');
export const HTML_REPORT_FILE = path.join(OUTPUT_DIR, 'reports', 'mutation.html');
export const STREAM_REPORT_FILE = path.join(OUTPUT_DIR, 'reports', 'mutation.ndjson');
export const SANDBOX_DIR = path.join(OUTPUT_DIR, '.stryker-tmp');
export const LOCK_FILE = path.join(OUTPUT_DIR, '.lock');

export const STRYKER_BIN = path.join('node_modules', '.bin', 'stryker');

export const MINUTE_MS = 60 * 1_000;

// How long the stopped process group gets to exit on its own before it is killed outright.
export const STOP_GRACE_MS = 5 * 1_000;

const KNOWN_KEYS: ReadonlySet<string> = new Set([
  'budgetMinutes',
  'timeoutMs',
  'vitestConfig',
  'ignorePatterns',
  'dryRunTimeoutMinutes',
]);

function fail(message: string): never {
  throw new Error(`${ CONFIG_FILE }: ${ message }`);
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

function isPositiveNumber(value: unknown): value is number {
  return Number.isFinite(value) && Number(value) > 0;
}

function readRequiredPositive(raw: Record<string, unknown>, key: string): number {
  const value = raw[key];
  if (value === undefined) return fail(`${ key } is required`);
  if (!isPositiveNumber(value)) return fail(`${ key } must be a positive number`);
  return value;
}

function readOptionalPositive(raw: Record<string, unknown>, key: string): number | undefined {
  const value = raw[key];
  if (value === undefined) return undefined;
  if (!isPositiveNumber(value)) return fail(`${ key } must be a positive number`);
  return value;
}

function readIgnorePatterns(raw: Record<string, unknown>): ReadonlyArray<string> {
  const value = raw.ignorePatterns;
  if (value === undefined) return [];
  if (!Array.isArray(value) || value.some((item) => typeof item !== 'string')) return fail('ignorePatterns must be an array of strings');
  return value as Array<string>;
}

export function parseConfig(jsonText: string): MutationTestingConfig {
  const raw: unknown = JSON.parse(jsonText);
  if (!isRecord(raw)) return fail('must be an object');

  const unknownKey = Object.keys(raw).find((key) => !KNOWN_KEYS.has(key));
  if (unknownKey !== undefined) fail(`unknown key ${ unknownKey }`);

  if (raw.vitestConfig !== undefined && typeof raw.vitestConfig !== 'string') fail('vitestConfig must be a string');

  return {
    budgetMinutes: readRequiredPositive(raw, 'budgetMinutes'),
    timeoutMs: readRequiredPositive(raw, 'timeoutMs'),
    vitestConfig: raw.vitestConfig,
    ignorePatterns: readIgnorePatterns(raw),
    dryRunTimeoutMinutes: readOptionalPositive(raw, 'dryRunTimeoutMinutes'),
  };
}

export function loadConfig(root: string): MutationTestingConfig {
  const file = path.join(root, CONFIG_FILE);
  if (!fs.existsSync(file)) fail(`not found in ${ root }`);
  return parseConfig(fs.readFileSync(file, 'utf8'));
}
