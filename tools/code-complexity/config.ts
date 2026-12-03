import fs from 'node:fs';
import path from 'node:path';

import { isRecord, isString, isStringArray } from '../cli/guards';
import type { JsonConfigReader, JsonObject } from '../cli/json-config';
import { createJsonConfigReader } from '../cli/json-config';

// Per-repository settings, read from `code-complexity.config.json` in the directory the gate runs in. Every
// path in the file is relative to that directory. What each key means for the gate: ./docs/RUNNING.md.

export const CONFIG_FILE = 'code-complexity.config.json';

export interface ScopeConfig {
  readonly roots: ReadonlyArray<string>;
  readonly extensions: ReadonlyArray<string>;
  readonly specPatterns: ReadonlyArray<string>;
  readonly generatedPatterns: ReadonlyArray<string>;
}

export type CoverageConfig =
  { readonly kind: 'off' } |
  { readonly kind: 'vitest'; readonly vitestConfig: string | undefined };

export interface CodeComplexityConfig {
  readonly scope: ScopeConfig;
  readonly maxCognitiveJsx: number;
  readonly maxCognitiveBehavior: number;
  readonly maxCrap: number | null;
  readonly baseRef: string;
  readonly coverage: CoverageConfig;
}

const DEFAULT_EXTENSIONS: ReadonlyArray<string> = [ '.ts', '.tsx', '.mjs', '.js', '.cjs' ];
const DEFAULT_SPEC_PATTERNS: ReadonlyArray<string> = [ '\\.spec\\.', '\\.config\\.' ];
const DEFAULT_GENERATED_PATTERNS: ReadonlyArray<string> = [ '/dist/' ];
const DEFAULT_BASE_REF = 'origin/main';

const KNOWN_KEYS: ReadonlySet<string> = new Set([
  'roots',
  'extensions',
  'specPatterns',
  'generatedPatterns',
  'maxCognitiveJsx',
  'maxCognitiveBehavior',
  'maxCrap',
  'baseRef',
  'coverage',
]);

const COVERAGE_KEYS: ReadonlySet<string> = new Set([ 'vitestConfig' ]);

const reader: JsonConfigReader = createJsonConfigReader(CONFIG_FILE);

function isCap(value: unknown): value is number {
  return typeof value === 'number' && Number.isFinite(value) && value >= 1;
}

function readCap(raw: JsonObject, key: string): number {
  return reader.readRequired(raw, key, isCap, 'a positive number');
}

function readStrings(raw: JsonObject, key: string, fallback: ReadonlyArray<string> | undefined): ReadonlyArray<string> {
  const value = raw[key];
  if (value === undefined) return fallback ?? reader.fail(`${ key } is required`);
  if (!isStringArray(value) || value.length === 0) return reader.fail(`${ key } must be a non-empty array of strings`);
  return value;
}

function readPatterns(raw: JsonObject, key: string, fallback: ReadonlyArray<string>): ReadonlyArray<string> {
  const value = raw[key];
  if (Array.isArray(value) && value.length === 0) return [];
  const patterns = readStrings(raw, key, fallback);
  for (const pattern of patterns) {
    try {
      new RegExp(pattern);
    } catch {
      reader.fail(`${ key } has an invalid regular expression: ${ pattern }`);
    }
  }
  return patterns;
}

function readCoverage(raw: JsonObject): CoverageConfig {
  const value = raw.coverage;
  if (value === false) return { kind: 'off' };
  if (value === undefined) return { kind: 'vitest', vitestConfig: undefined };
  if (!isRecord(value)) return reader.fail('coverage must be false or an object');

  reader.rejectUnknownKeys(value, COVERAGE_KEYS, 'coverage.');

  const { vitestConfig } = value;
  if (vitestConfig !== undefined && !isString(vitestConfig)) return reader.fail('coverage.vitestConfig must be a string');
  return { kind: 'vitest', vitestConfig };
}

export function parseConfig(jsonText: string): CodeComplexityConfig {
  const raw = reader.parseObject(jsonText, KNOWN_KEYS);
  const coverage = readCoverage(raw);
  const baseRef = reader.readOptional(raw, 'baseRef', isString, 'a string');

  return {
    scope: {
      roots: readStrings(raw, 'roots', undefined),
      extensions: readStrings(raw, 'extensions', DEFAULT_EXTENSIONS),
      specPatterns: readPatterns(raw, 'specPatterns', DEFAULT_SPEC_PATTERNS),
      generatedPatterns: readPatterns(raw, 'generatedPatterns', DEFAULT_GENERATED_PATTERNS),
    },
    maxCognitiveJsx: readCap(raw, 'maxCognitiveJsx'),
    maxCognitiveBehavior: readCap(raw, 'maxCognitiveBehavior'),
    // Without a coverage run there is no CRAP score to cap, so the cap may be left out.
    maxCrap: coverage.kind === 'off' && raw.maxCrap === undefined ? null : readCap(raw, 'maxCrap'),
    baseRef: baseRef ?? DEFAULT_BASE_REF,
    coverage,
  };
}

export function loadConfig(root: string): CodeComplexityConfig {
  const file = path.join(root, CONFIG_FILE);
  if (!fs.existsSync(file)) reader.fail(`not found in ${ root }`);
  return parseConfig(fs.readFileSync(file, 'utf8'));
}
