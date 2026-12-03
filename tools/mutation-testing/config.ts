import fs from 'node:fs';
import path from 'node:path';

import { isString, isStringArray } from '../cli/guards';
import type { JsonConfigReader } from '../cli/json-config';
import { createJsonConfigReader } from '../cli/json-config';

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

const reader: JsonConfigReader = createJsonConfigReader(CONFIG_FILE);

const POSITIVE_NUMBER = 'a positive number';

function isPositiveNumber(value: unknown): value is number {
  return Number.isFinite(value) && Number(value) > 0;
}

export function parseConfig(jsonText: string): MutationTestingConfig {
  const raw = reader.parseObject(jsonText, KNOWN_KEYS);

  return {
    budgetMinutes: reader.readRequired(raw, 'budgetMinutes', isPositiveNumber, POSITIVE_NUMBER),
    timeoutMs: reader.readRequired(raw, 'timeoutMs', isPositiveNumber, POSITIVE_NUMBER),
    vitestConfig: reader.readOptional(raw, 'vitestConfig', isString, 'a string'),
    ignorePatterns: reader.readOptional(raw, 'ignorePatterns', isStringArray, 'an array of strings') ?? [],
    dryRunTimeoutMinutes: reader.readOptional(raw, 'dryRunTimeoutMinutes', isPositiveNumber, POSITIVE_NUMBER),
  };
}

export function loadConfig(root: string): MutationTestingConfig {
  const file = path.join(root, CONFIG_FILE);
  if (!fs.existsSync(file)) reader.fail(`not found in ${ root }`);
  return parseConfig(fs.readFileSync(file, 'utf8'));
}
