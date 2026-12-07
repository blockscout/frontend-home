import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { afterEach, describe, expect, it, vi } from 'vitest';

import { CONFIG_FILE as SCOPE_CONFIG_FILE } from '../code-complexity/config';
import type { CliDefaults } from './cli';
import { main, parseArgs as parseCliArgs } from './cli';
import { CONFIG_FILE, MINUTE_MS, OUTPUT_DIR } from './config';

const DEFAULTS: CliDefaults = { baseRef: 'origin/main', budgetMinutes: 15 };

function parseArgs(argv: ReadonlyArray<string>): ReturnType<typeof parseCliArgs> {
  return parseCliArgs(argv, DEFAULTS);
}

describe('parseArgs', () => {
  it('defaults to full mode against the configured base ref, under the configured budget', () => {
    expect(parseArgs([])).toEqual({
      baseRef: 'origin/main',
      diffSelected: false,
      focusPaths: [],
      budgetMs: 15 * MINUTE_MS,
    });
  });

  it('collects non-flag arguments as focus paths', () => {
    expect(parseArgs([ 'src/a.ts', 'src/b.tsx' ]).focusPaths).toEqual([ 'src/a.ts', 'src/b.tsx' ]);
  });

  it('selects diff mode from --changed, with an optional inline ref', () => {
    expect(parseArgs([ '--changed' ])).toMatchObject({ diffSelected: true, baseRef: 'origin/main' });
    expect(parseArgs([ '--changed=upstream/main' ])).toMatchObject({ diffSelected: true, baseRef: 'upstream/main' });
  });

  // The CI invocation: --changed must not consume the following token as its ref.
  it('leaves the token after a bare --changed alone', () => {
    expect(parseArgs([ '--changed', 'src/a.ts' ])).toMatchObject({
      diffSelected: true,
      baseRef: 'origin/main',
      focusPaths: [ 'src/a.ts' ],
    });
  });

  it('selects diff mode from --base and takes its ref', () => {
    expect(parseArgs([ '--base', 'upstream/main' ])).toMatchObject({ diffSelected: true, baseRef: 'upstream/main' });
    expect(parseArgs([ '--base=upstream/main' ])).toMatchObject({ diffSelected: true, baseRef: 'upstream/main' });
  });

  it('consumes the token after a value flag only when the value is not inline', () => {
    expect(parseArgs([ '--base', 'upstream/main', 'src/a.ts' ])).toMatchObject({
      baseRef: 'upstream/main',
      focusPaths: [ 'src/a.ts' ],
    });
    expect(parseArgs([ '--base=upstream/main', 'src/a.ts' ])).toMatchObject({
      baseRef: 'upstream/main',
      focusPaths: [ 'src/a.ts' ],
    });
  });

  it('combines flags and focus paths in any order', () => {
    expect(parseArgs([ 'src/a.ts', '--changed=upstream/main', 'src/b.ts' ])).toMatchObject({
      diffSelected: true,
      baseRef: 'upstream/main',
      focusPaths: [ 'src/a.ts', 'src/b.ts' ],
    });
  });

  it('takes the budget in minutes, overriding the configured one', () => {
    expect(parseArgs([ '--budget', '3' ]).budgetMs).toBe(3 * MINUTE_MS);
    expect(parseArgs([ '--budget=0.5' ]).budgetMs).toBe(MINUTE_MS / 2);
  });

  // Falling back to the default on a bad value would make the flag lie about what bounds the run.
  it('rejects a budget that is not a positive number of minutes', () => {
    expect(() => parseArgs([ '--budget', 'soon' ])).toThrow('--budget takes a positive number of minutes, got: soon');
    expect(() => parseArgs([ '--budget', '0' ])).toThrow('--budget takes a positive number of minutes, got: 0');
    expect(() => parseArgs([ '--budget', '-5' ])).toThrow('--budget takes a positive number of minutes, got: -5');
  });

  it('rejects an unknown flag', () => {
    expect(() => parseArgs([ '--nope' ])).toThrow('Unknown flag: --nope');
    // A near-miss of a real flag is unknown too, not a loose prefix match.
    expect(() => parseArgs([ '--change=main' ])).toThrow('Unknown flag: --change');
  });

  it('rejects a value flag with no value', () => {
    expect(() => parseArgs([ '--base' ])).toThrow('Missing value for --base');
  });
});

describe('main', () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  it('prints the usage text without reading a config file', async() => {
    const log = vi.spyOn(console, 'log').mockImplementation(() => undefined);

    await main([ '--help' ]);
    expect(log).toHaveBeenCalledWith(expect.stringContaining('Usage:'));
  });

  it('says why the selection is empty and starts no run', async() => {
    const root = fs.mkdtempSync(path.join(os.tmpdir(), 'mutation-testing-main-'));
    fs.writeFileSync(path.join(root, SCOPE_CONFIG_FILE), JSON.stringify({
      roots: [ 'src/' ],
      maxCognitiveJsx: 5,
      maxCognitiveBehavior: 5,
      coverage: false,
    }));
    fs.writeFileSync(path.join(root, CONFIG_FILE), JSON.stringify({ budgetMinutes: 1, timeoutMs: 1000 }));
    const untested = path.join(root, 'untested.ts');
    fs.writeFileSync(untested, 'export const isPositive = (value: number): boolean => value > 0;\n');
    // process.chdir() throws in the worker threads Stryker runs vitest in.
    vi.spyOn(process, 'cwd').mockReturnValue(root);
    const log = vi.spyOn(console, 'log').mockImplementation(() => undefined);

    try {
      await main([ untested ]);

      expect(log).toHaveBeenCalledWith('No given file has a co-located vitest spec — nothing to mutate.');
      expect(fs.existsSync(path.join(root, OUTPUT_DIR))).toBe(false);
      expect(process.exitCode).toBeUndefined();
    } finally {
      fs.rmSync(root, { recursive: true, force: true });
    }
  });
});
