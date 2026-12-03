import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

import { afterEach, describe, expect, it } from 'vitest';

import { loadConfig, parseConfig } from './config';

const REQUIRED = { budgetMinutes: 15, timeoutMs: 60_000 };

function parse(config: Record<string, unknown>): ReturnType<typeof parseConfig> {
  return parseConfig(JSON.stringify(config));
}

describe('parseConfig', () => {
  it('reads the two required keys and leaves the optional ones unset', () => {
    expect(parse(REQUIRED)).toEqual({
      budgetMinutes: 15,
      timeoutMs: 60_000,
      vitestConfig: undefined,
      ignorePatterns: [],
      dryRunTimeoutMinutes: undefined,
    });
  });

  it('reads the optional keys', () => {
    expect(parse({ ...REQUIRED, vitestConfig: 'tools/vitest.config.ts', ignorePatterns: [ '**', '!/src/**' ], dryRunTimeoutMinutes: 10 }))
      .toMatchObject({ vitestConfig: 'tools/vitest.config.ts', ignorePatterns: [ '**', '!/src/**' ], dryRunTimeoutMinutes: 10 });
  });

  // A default here would bound a second consumer's run by the first one's numbers.
  it('has no default for the budget or the timeout', () => {
    expect(() => parse({ timeoutMs: 60_000 })).toThrow('mutation-testing.config.json: budgetMinutes is required');
    expect(() => parse({ budgetMinutes: 15 })).toThrow('mutation-testing.config.json: timeoutMs is required');
  });

  it('rejects a number that is not positive', () => {
    expect(() => parse({ ...REQUIRED, budgetMinutes: 0 })).toThrow('budgetMinutes must be a positive number');
    expect(() => parse({ ...REQUIRED, timeoutMs: '60000' })).toThrow('timeoutMs must be a positive number');
    expect(() => parse({ ...REQUIRED, dryRunTimeoutMinutes: -1 })).toThrow('dryRunTimeoutMinutes must be a positive number');
  });

  // JSON has no Infinity literal, but a number past the double range parses to it.
  it('rejects a number too large to be finite', () => {
    expect(() => parseConfig('{"budgetMinutes":1e999,"timeoutMs":60000}')).toThrow('budgetMinutes must be a positive number');
  });

  it('rejects a key it does not know, so a typo is not read as an unset option', () => {
    expect(() => parse({ ...REQUIRED, budgetMinute: 5 })).toThrow('unknown key budgetMinute');
  });

  it('rejects a value of the wrong type', () => {
    expect(() => parse({ ...REQUIRED, vitestConfig: 1 })).toThrow('vitestConfig must be a string');
    expect(() => parse({ ...REQUIRED, ignorePatterns: 'src' })).toThrow('ignorePatterns must be an array of strings');
    expect(() => parse({ ...REQUIRED, ignorePatterns: [ 1 ] })).toThrow('ignorePatterns must be an array of strings');
  });

  it('rejects a file that is not an object', () => {
    expect(() => parseConfig('[]')).toThrow('must be an object');
    expect(() => parseConfig('null')).toThrow('must be an object');
    expect(() => parseConfig('"15"')).toThrow('must be an object');
  });
});

describe('loadConfig', () => {
  let root = '';

  afterEach(() => {
    if (root) fs.rmSync(root, { recursive: true, force: true });
    root = '';
  });

  it('reads the file from the given directory', () => {
    root = fs.mkdtempSync(path.join(os.tmpdir(), 'mutation-config-'));
    fs.writeFileSync(path.join(root, 'mutation-testing.config.json'), JSON.stringify(REQUIRED));
    expect(loadConfig(root)).toMatchObject(REQUIRED);
  });

  it('names the directory when the file is missing', () => {
    root = fs.mkdtempSync(path.join(os.tmpdir(), 'mutation-config-'));
    expect(() => loadConfig(root)).toThrow(`mutation-testing.config.json: not found in ${ root }`);
  });
});
