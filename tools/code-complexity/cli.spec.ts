import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import type { MockInstance } from 'vitest';
import { afterEach, beforeEach, describe, it, expect, vi } from 'vitest';

import { main, parseArgs as parseArgsWith } from './cli';
import type { CodeComplexityConfig } from './config';
import { CONFIG_FILE } from './config';

const CONFIG: CodeComplexityConfig = {
  scope: { roots: [ 'src/' ], extensions: [ '.ts' ], specPatterns: [], generatedPatterns: [] },
  maxCognitiveJsx: 25,
  maxCognitiveBehavior: 20,
  maxCrap: 80,
  baseRef: 'origin/main',
  coverage: { kind: 'vitest', vitestConfig: undefined },
};

const COGNITIVE_ONLY_CONFIG: CodeComplexityConfig = { ...CONFIG, maxCrap: null, coverage: { kind: 'off' } };

function parseArgs(argv: ReadonlyArray<string>): ReturnType<typeof parseArgsWith> {
  return parseArgsWith(argv, CONFIG);
}

// Caps used as flag values: arbitrary, but distinct from every default so an assertion can only pass
// if the flag actually took effect.
const CAP = 7;
const OTHER_CAP = 9;

describe('parseArgs', () => {
  it('defaults to full-repo mode with the caps and the base ref of the config', () => {
    expect(parseArgs([])).toEqual({
      baseRef: CONFIG.baseRef,
      diffSelected: false,
      maxCognitiveJsx: CONFIG.maxCognitiveJsx,
      maxCognitiveBehavior: CONFIG.maxCognitiveBehavior,
      maxCrap: CONFIG.maxCrap,
      coverageMode: 'generate',
      coverageFile: undefined,
      verbose: false,
      focusPaths: [],
    });
  });

  it('runs the cognitive gate alone by default when the config turns coverage off', () => {
    expect(parseArgsWith([], COGNITIVE_ONLY_CONFIG)).toMatchObject({ coverageMode: 'off', maxCrap: null });
  });

  it('lets --coverage-file feed the CRAP half of a config with coverage off, given a cap', () => {
    expect(parseArgsWith([ '--coverage-file', 'coverage/final.json', '--max-crap', String(CAP) ], COGNITIVE_ONLY_CONFIG)).toMatchObject({
      coverageMode: 'file',
      maxCrap: CAP,
    });
  });

  it('rejects a coverage run that has no CRAP cap from the config or a flag', () => {
    expect(() => parseArgsWith([ '--coverage-file', 'coverage/final.json' ], COGNITIVE_ONLY_CONFIG)).toThrow('A coverage run needs a CRAP cap');
  });

  it('collects non-flag arguments as focus paths', () => {
    expect(parseArgs([ 'src/a.ts', 'src/b.tsx' ]).focusPaths).toEqual([ 'src/a.ts', 'src/b.tsx' ]);
  });

  it('reads the switch flags', () => {
    expect(parseArgs([ '--verbose' ]).verbose).toBe(true);
    expect(parseArgs([ '--no-coverage' ]).coverageMode).toBe('off');
  });

  it('rejects a value passed to a switch flag', () => {
    expect(() => parseArgs([ '--verbose=yes' ])).toThrow('--verbose takes no value');
  });

  it('reads a value flag in both the separate-token and inline forms', () => {
    expect(parseArgs([ '--coverage-file', 'coverage/final.json' ])).toMatchObject({
      coverageMode: 'file',
      coverageFile: 'coverage/final.json',
    });
    expect(parseArgs([ '--coverage-file=coverage/final.json' ])).toMatchObject({
      coverageMode: 'file',
      coverageFile: 'coverage/final.json',
    });
  });

  it('does not let a value flag swallow the following flag', () => {
    expect(parseArgs([ '--coverage-file=coverage/final.json', '--verbose' ])).toMatchObject({
      coverageFile: 'coverage/final.json',
      verbose: true,
    });
  });

  it('selects diff mode from --changed, with an optional inline ref', () => {
    expect(parseArgs([ '--changed' ])).toMatchObject({ diffSelected: true, baseRef: CONFIG.baseRef });
    expect(parseArgs([ '--changed=upstream/main' ])).toMatchObject({ diffSelected: true, baseRef: 'upstream/main' });
  });

  // The CI invocation: --changed must not consume --coverage-file as its ref.
  it('leaves the token after a bare --changed alone', () => {
    expect(parseArgs([ '--changed', '--coverage-file', 'coverage/final.json' ])).toMatchObject({
      diffSelected: true,
      baseRef: CONFIG.baseRef,
      coverageMode: 'file',
      coverageFile: 'coverage/final.json',
    });
  });

  it('selects diff mode from --base and takes its ref', () => {
    expect(parseArgs([ '--base', 'upstream/main' ])).toMatchObject({ diffSelected: true, baseRef: 'upstream/main' });
    expect(parseArgs([ '--base=upstream/main' ])).toMatchObject({ diffSelected: true, baseRef: 'upstream/main' });
  });

  it('overrides the cognitive caps per class', () => {
    expect(parseArgs([ '--max-cognitive-jsx', String(CAP) ])).toMatchObject({
      maxCognitiveJsx: CAP,
      maxCognitiveBehavior: CONFIG.maxCognitiveBehavior,
    });
    expect(parseArgs([ '--max-cognitive-behavior', String(CAP) ])).toMatchObject({
      maxCognitiveJsx: CONFIG.maxCognitiveJsx,
      maxCognitiveBehavior: CAP,
    });
  });

  it('does not let --max-cognitive shadow its longer siblings', () => {
    expect(parseArgs([ '--max-cognitive-jsx=' + String(CAP) ]).maxCognitiveJsx).toBe(CAP);
    expect(parseArgs([ '--max-cognitive-jsx=' + String(CAP) ]).maxCognitiveBehavior).toBe(CONFIG.maxCognitiveBehavior);
  });

  it('clamps both cognitive caps from bare --max-cognitive', () => {
    expect(parseArgs([ '--max-cognitive', String(CAP) ])).toMatchObject({
      maxCognitiveJsx: CAP,
      maxCognitiveBehavior: CAP,
    });
  });

  it('overrides the CRAP cap', () => {
    expect(parseArgs([ '--max-crap', String(CAP) ]).maxCrap).toBe(CAP);
  });

  it('applies the last of two conflicting overrides', () => {
    expect(parseArgs([ '--max-crap', String(CAP), '--max-crap', String(OTHER_CAP) ]).maxCrap).toBe(OTHER_CAP);
  });

  it('combines flags and focus paths in any order', () => {
    expect(parseArgs([ '--verbose', 'src/a.ts', '--max-crap=' + String(CAP), 'src/b.ts' ])).toMatchObject({
      verbose: true,
      maxCrap: CAP,
      focusPaths: [ 'src/a.ts', 'src/b.ts' ],
    });
  });

  it('rejects an unknown flag', () => {
    expect(() => parseArgs([ '--nope' ])).toThrow('Unknown flag: --nope');
    // A near-miss of a real flag is unknown too, not a loose prefix match.
    expect(() => parseArgs([ '--max-crappy=1' ])).toThrow('Unknown flag: --max-crappy');
  });

  it('rejects a value flag with no value', () => {
    expect(() => parseArgs([ '--max-crap' ])).toThrow('Missing value for --max-crap');
    expect(() => parseArgs([ '--base' ])).toThrow('Missing value for --base');
  });

  it('rejects a cap that is not a positive number', () => {
    expect(() => parseArgs([ '--max-crap', 'abc' ])).toThrow('Invalid value for --max-crap: abc');
    expect(() => parseArgs([ '--max-crap', '0' ])).toThrow('Invalid value for --max-crap: 0');
    expect(() => parseArgs([ '--max-cognitive=-1' ])).toThrow('Invalid value for --max-cognitive: -1');
  });
});

describe('main', () => {
  let root: string;
  let log: MockInstance<typeof console.log>;

  function writeSource(name: string, source: string): string {
    const file = path.join(root, name);
    fs.writeFileSync(file, source);
    return file;
  }

  function printed(): string {
    return log.mock.calls.flat().join('\n');
  }

  beforeEach(() => {
    root = fs.mkdtempSync(path.join(os.tmpdir(), 'code-complexity-main-'));
    fs.writeFileSync(path.join(root, CONFIG_FILE), JSON.stringify({
      roots: [ 'src/' ],
      maxCognitiveJsx: 5,
      maxCognitiveBehavior: 5,
      coverage: false,
    }));
    // process.chdir() throws in the worker threads Stryker runs vitest in.
    vi.spyOn(process, 'cwd').mockReturnValue(root);
    vi.stubEnv('GITHUB_ACTIONS', '');
    log = vi.spyOn(console, 'log').mockImplementation(() => undefined);
  });

  afterEach(() => {
    vi.restoreAllMocks();
    vi.unstubAllEnvs();
    process.exitCode = undefined;
    fs.rmSync(root, { recursive: true, force: true });
  });

  it('prints the usage text without reading a config file', () => {
    fs.rmSync(path.join(root, CONFIG_FILE));

    main([ '--help' ]);
    expect(printed()).toContain('Usage:');
  });

  it('says so when the selection holds no function', () => {
    main([ writeSource('empty.ts', 'export const ANSWER = 42;\n') ]);

    expect(printed()).toBe('No functions to check.');
    expect(process.exitCode).toBeUndefined();
  });

  it('prints the table and passes when every function is within the caps of the config', () => {
    main([ writeSource('flat.ts', 'export function flat(a: boolean): number {\n  return a ? 1 : 0;\n}\n') ]);

    expect(printed()).toContain('flat');
    expect(printed()).toContain('within thresholds');
    expect(process.exitCode).toBeUndefined();
  });

  it('fails the run when a function is over a cap', () => {
    main([ writeSource('flat.ts', 'export function flat(a: boolean): number {\n  return a ? 1 : 0;\n}\n'), '--max-cognitive', '1' ]);

    expect(process.exitCode).toBeUndefined();

    main([
      writeSource('nested.ts', 'export function nested(a: boolean, b: boolean): number {\n  if (a) {\n    if (b) return 2;\n  }\n  return 0;\n}\n'),
      '--max-cognitive', '1',
    ]);

    expect(process.exitCode).toBe(1);
  });

  it('adds an annotation per offender under GitHub Actions', () => {
    vi.stubEnv('GITHUB_ACTIONS', 'true');
    vi.stubEnv('GITHUB_STEP_SUMMARY', path.join(root, 'summary.md'));

    main([
      writeSource('nested.ts', 'export function nested(a: boolean, b: boolean): number {\n  if (a) {\n    if (b) return 2;\n  }\n  return 0;\n}\n'),
      '--max-cognitive', '1',
    ]);

    expect(printed()).toContain('::error file=');
    expect(fs.readFileSync(path.join(root, 'summary.md'), 'utf8')).toContain('nested');
  });
});
