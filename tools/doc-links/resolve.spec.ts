import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

import { describe, it, expect, beforeEach, afterEach } from 'vitest';

import type { RepoIndex } from './resolve';
import { buildRepoIndex, headingSlugs, isPlaceholder, nearby, resolves, shorthandFor, slugify } from './resolve';

const FILES = [
  'package.json',
  'src/api/types.ts',
  'src/toolkit/theme/theme.ts',
  'src/slices/token/types/api.ts',
  'src/slices/block/types/api.ts',
  '.agents/AGENTS.md',
];

let root: string;
let repo: RepoIndex;

function write(rel: string, body = ''): string {
  const absPath = path.join(root, rel);
  fs.mkdirSync(path.dirname(absPath), { recursive: true });
  fs.writeFileSync(absPath, body);
  return absPath;
}

beforeEach(() => {
  root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), 'doc-links-')));
  repo = buildRepoIndex(root, FILES);
});

afterEach(() => {
  fs.rmSync(root, { recursive: true, force: true });
});

describe('buildRepoIndex', () => {
  it('derives the top-level directories from the listed paths', () => {
    expect([ ...repo.topLevel ].sort()).toEqual([ '.agents', 'src' ]);
  });

  it('leaves out root-level files, which have no directory segment', () => {
    expect(repo.topLevel.has('package.json')).toBe(false);
  });

  it('adds the top-level directories of each child', () => {
    const withChild = buildRepoIndex(root, FILES, [ { root: path.join(root, 'frontend'), files: [ 'docs/ENVS.md' ] } ]);

    expect([ ...withChild.topLevel ].sort()).toEqual([ '.agents', 'docs', 'src' ]);
  });
});

describe('isPlaceholder', () => {
  it.each([
    'src/<entity>/index.ts',
    'src/{slice}/index.ts',
    'src/*/index.ts',
    'src/__name__/index.ts',
  ])('exempts the marked segment in %s', (target) => {
    expect(isPlaceholder(target)).toBe(true);
  });

  it('does not exempt an ordinary path', () => {
    expect(isPlaceholder('src/api/types.ts')).toBe(false);
  });
});

describe('resolves', () => {
  it('finds a path written relative to the referring file', () => {
    write('.agents/rules/docs.md');

    expect(resolves(repo, path.join(root, '.agents'), 'rules/docs.md')).toBe(path.join(root, '.agents/rules/docs.md'));
  });

  it('finds a path written from the repo root', () => {
    write('src/api/types.ts');

    expect(resolves(repo, path.join(root, '.agents'), 'src/api/types.ts')).toBe(path.join(root, 'src/api/types.ts'));
  });

  it('strips a leading ./ before resolving', () => {
    write('.agents/rules/docs.md');

    expect(resolves(repo, path.join(root, '.agents'), './rules/docs.md')).toBeDefined();
  });

  it('prefers the file beside the referrer when both candidates exist', () => {
    write('rules/docs.md');
    write('.agents/rules/docs.md');

    expect(resolves(repo, path.join(root, '.agents'), 'rules/docs.md')).toBe(path.join(root, '.agents/rules/docs.md'));
  });

  it('finds a path written from a child\'s root', () => {
    write('frontend/docs/ENVS.md');
    const child = path.join(root, 'frontend');
    const withChild = buildRepoIndex(root, FILES, [ { root: child, files: [ 'docs/ENVS.md' ] } ]);

    expect(resolves(withChild, path.join(root, '.agents'), 'docs/ENVS.md')).toBe(path.join(child, 'docs/ENVS.md'));
  });

  it('returns undefined when neither candidate exists', () => {
    expect(resolves(repo, path.join(root, '.agents'), 'rules/gone.md')).toBeUndefined();
  });
});

describe('shorthandFor', () => {
  it('names the full path when exactly one file ends with the target', () => {
    expect(shorthandFor(repo, 'toolkit/theme/theme.ts')).toBe('src/toolkit/theme/theme.ts');
  });

  it('stays silent when several files end with the target — no single location to point at', () => {
    expect(shorthandFor(repo, 'types/api.ts')).toBeUndefined();
  });

  it('stays silent when nothing matches', () => {
    expect(shorthandFor(repo, 'nowhere/at/all.ts')).toBeUndefined();
  });
});

describe('nearby', () => {
  it('is true when the parent directory of the target sits beside the referring file', () => {
    write('.agents/rules/docs.md');

    expect(nearby(path.join(root, '.agents'), 'rules/gone.md')).toBe(true);
  });

  it('is false for a bare filename, even though the referring directory itself exists', () => {
    write('.agents/AGENTS.md');

    expect(nearby(path.join(root, '.agents'), 'gone.md')).toBe(false);
  });

  it('is false for a directory target — a trailing slash names a convention, not one location', () => {
    write('.agents/rules/docs.md');

    expect(nearby(path.join(root, '.agents'), 'rules/')).toBe(false);
  });
});

// cspell:ignore dont depuración
describe('slugify', () => {
  it.each([
    [ 'What earns a line', 'what-earns-a-line' ],
    [ 'Gotchas (these bit us; don\'t re-learn them)', 'gotchas-these-bit-us-dont-re-learn-them' ],
    [ 'Web Workers and `node:worker_threads`', 'web-workers-and-nodeworker_threads' ],
    [ '`__dirname`', '__dirname' ],
  ])('lowers the case and drops the punctuation of %s', (heading, slug) => {
    expect(slugify(heading)).toBe(slug);
  });

  it.each([
    [ 'Step 5 — Close', 'step-5--close' ],
    [ 'Data & API', 'data--api' ],
  ])('gives each space of %s one hyphen', (heading, slug) => {
    expect(slugify(heading)).toBe(slug);
  });

  it.each([
    [ '🚀 New Features', '-new-features' ],
    [ '`?.` and `??` are not counted', '-and--are-not-counted' ],
    [ 'Honk 🪿', 'honk-' ],
  ])('keeps the hyphen at either end of %s', (heading, slug) => {
    expect(slugify(heading)).toBe(slug);
  });

  it('keeps a letter outside ASCII', () => {
    expect(slugify('Depuración del sistema')).toBe('depuración-del-sistema');
  });

  it('keeps the variation selector an emoji leaves behind', () => {
    expect(slugify('🛠\uFE0F DX & Tooling')).toBe('\uFE0F-dx--tooling');
  });
});

describe('headingSlugs', () => {
  it('collects every heading level and ignores non-heading lines', async() => {
    const lines = [ '# Documenting the code', 'body', '###### The gotcha test', 'not # a heading', '####### too deep' ];
    const absPath = write('doc.md', lines.join('\n'));

    expect(await headingSlugs(absPath)).toEqual(new Set([ 'documenting-the-code', 'the-gotcha-test' ]));
  });

  it('ignores a hash with no space after it', async() => {
    const absPath = write('doc.md', '#NotAHeading');

    expect(await headingSlugs(absPath)).toEqual(new Set());
  });

  it('gives no anchor to a line of a fenced block that starts with a hash', async() => {
    const absPath = write('doc.md', [ '## Template', '```md', '## Decision', '```', '## Optional sections' ].join('\n'));

    expect(await headingSlugs(absPath)).toEqual(new Set([ 'template', 'optional-sections' ]));
  });
});
