import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

import { describe, it, expect, beforeEach, afterEach } from 'vitest';

import { checkFile } from './check';
import type { RepoIndex } from './resolve';
import { buildRepoIndex } from './resolve';

const DOC = '.agents/AGENTS.md';

const FILES = [
  '.agents/AGENTS.md',
  '.agents/rules/docs.md',
  'src/api/types.ts',
  'src/toolkit/theme/theme.ts',
  'src/slices/token/types/api.ts',
  'src/slices/block/types/api.ts',
];

let root: string;
let repo: RepoIndex;

function write(rel: string, body = ''): void {
  const absPath = path.join(root, rel);
  fs.mkdirSync(path.dirname(absPath), { recursive: true });
  fs.writeFileSync(absPath, body);
}

async function messagesFor(...lines: ReadonlyArray<string>): Promise<Array<string>> {
  write(DOC, lines.join('\n'));
  return (await checkFile(repo, DOC)).map((finding) => finding.message);
}

beforeEach(() => {
  root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), 'doc-links-')));
  repo = buildRepoIndex(root, FILES);
  for (const rel of FILES) {
    write(rel);
  }
});

afterEach(() => {
  fs.rmSync(root, { recursive: true, force: true });
});

describe('the four reported classes', () => {
  it('reports a backtick path that resolves nowhere', async() => {
    expect(await messagesFor('See `src/api/gone.ts`.')).toEqual([ 'path reference does not exist: src/api/gone.ts' ]);
  });

  it('reports a link target that resolves nowhere', async() => {
    expect(await messagesFor('See [docs](./rules/gone.md).')).toEqual([ 'link target does not exist: ./rules/gone.md' ]);
  });

  it('reports an anchor missing from a target that does resolve', async() => {
    write('.agents/rules/docs.md', '# What earns a line');

    expect(await messagesFor('See [docs](./rules/docs.md#gone).'))
      .toEqual([ 'heading anchor not found in target: ./rules/docs.md#gone' ]);
  });

  it('accepts an anchor that matches a heading, case-insensitively', async() => {
    write('.agents/rules/docs.md', '# What earns a line');

    expect(await messagesFor('See [docs](./rules/docs.md#What-Earns-A-Line).')).toEqual([]);
  });

  it('accepts the two hyphens GitHub gives a dash between two words', async() => {
    write('.agents/rules/docs.md', '## Step 5 — Close');

    expect(await messagesFor('See [the close](./rules/docs.md#step-5--close).')).toEqual([]);
  });

  it('reports one hyphen for a dash between two words', async() => {
    write('.agents/rules/docs.md', '## Step 5 — Close');

    expect(await messagesFor('See [the close](./rules/docs.md#step-5-close).'))
      .toEqual([ 'heading anchor not found in target: ./rules/docs.md#step-5-close' ]);
  });

  it('reports an anchor that matches only a line of a fenced block in the target', async() => {
    write('.agents/rules/docs.md', [ '```md', '## Decision', '```' ].join('\n'));

    expect(await messagesFor('See [the decision](./rules/docs.md#decision).'))
      .toEqual([ 'heading anchor not found in target: ./rules/docs.md#decision' ]);
  });

  it('reports a sibling link written without a slash', async() => {
    expect(await messagesFor('See [docs](gone.md).')).toEqual([ 'link target does not exist: gone.md' ]);
  });

  it('accepts a link to a markdown file with no anchor', async() => {
    expect(await messagesFor('See [docs](./rules/docs.md).')).toEqual([]);
  });

  it('leaves an anchor on a target that is not markdown unchecked', async() => {
    expect(await messagesFor('See [the type](../src/api/types.ts#L20).')).toEqual([]);
  });

  it('reports a shorthand path in full', async() => {
    expect(await messagesFor('See `toolkit/theme/theme.ts`.'))
      .toEqual([ 'toolkit/theme/theme.ts is shorthand; write it in full: src/toolkit/theme/theme.ts' ]);
  });
});

describe('an in-page anchor', () => {
  it('accepts an anchor that matches a heading of its own file, case-insensitively', async() => {
    expect(await messagesFor('# The pause', 'See [the pause](#The-Pause).')).toEqual([]);
  });

  it('reports an anchor that matches no heading of its own file', async() => {
    expect(await messagesFor('# The pause', 'See [the resume](#the-resume).'))
      .toEqual([ 'heading anchor not found in this file: #the-resume' ]);
  });

  it('reports an anchor that matches only a line of a fenced block', async() => {
    expect(await messagesFor('```md', '## Decision', '```', 'See [the decision](#decision).'))
      .toEqual([ 'heading anchor not found in this file: #decision' ]);
  });

  it('is not satisfied by a heading of another file', async() => {
    write('.agents/rules/docs.md', '# What earns a line');

    expect(await messagesFor('See [docs](./rules/docs.md) and [the line](#what-earns-a-line).'))
      .toEqual([ 'heading anchor not found in this file: #what-earns-a-line' ]);
  });

  describe('in a file reached through a symlink', () => {
    const ENTRY = 'CLAUDE.md';

    async function findingsForEntry(...lines: ReadonlyArray<string>): ReturnType<typeof checkFile> {
      write(DOC, lines.join('\n'));
      fs.symlinkSync(path.join(root, DOC), path.join(root, ENTRY));
      return checkFile(repo, ENTRY);
    }

    it('accepts an anchor that matches a heading of the file', async() => {
      expect(await findingsForEntry('# The pause', 'See [the pause](#the-pause).')).toEqual([]);
    });

    it('reports an anchor that matches no heading of the file', async() => {
      expect(await findingsForEntry('# The pause', 'See [the resume](#the-resume).')).toEqual([
        { file: ENTRY, line: 2, message: 'heading anchor not found in this file: #the-resume' },
      ]);
    });
  });
});

describe('a child cloned inside the repository', () => {
  beforeEach(() => {
    const files = [ '.agents/GLOSSARY.md', 'docs/ENVS.md' ];
    repo = buildRepoIndex(root, FILES, [ { root: path.join(root, 'frontend'), files } ]);
    for (const rel of files) {
      write(`frontend/${ rel }`);
    }
  });

  it('accepts a path written from the child\'s root', async() => {
    expect(await messagesFor('See `.agents/GLOSSARY.md`.')).toEqual([]);
  });

  it('reports a path into the child that resolves nowhere', async() => {
    expect(await messagesFor('See `docs/GONE.md`.')).toEqual([ 'path reference does not exist: docs/GONE.md' ]);
  });

  describe('a document that lives in the child and is symlinked into the repository', () => {
    const SKILL = '.agents/skills/deploy/SKILL.md';

    async function messagesForChildDoc(line: string): Promise<Array<string>> {
      write(`frontend/${ SKILL }`, line);
      fs.mkdirSync(path.join(root, '.agents/skills'), { recursive: true });
      fs.symlinkSync(path.join(root, 'frontend/.agents/skills/deploy'), path.join(root, '.agents/skills/deploy'));
      return (await checkFile(repo, SKILL)).map((finding) => finding.message);
    }

    it('is not held to a directory that only the repository has', async() => {
      expect(await messagesForChildDoc('The configs repository keeps them in `src/widgets/`.')).toEqual([]);
    });

    it('is still held to the child\'s own directories', async() => {
      expect(await messagesForChildDoc('See `docs/GONE.md`.')).toEqual([ 'path reference does not exist: docs/GONE.md' ]);
    });
  });
});

describe('what is not a reference', () => {
  it.each([
    [ 'a fenced block', [ '```', '`src/api/gone.ts`', '[docs](./rules/gone.md)', '```' ] ],
    [ 'a placeholder segment', [ 'See `src/slices/<entity>/index.ts` and [spec](./tasks/<n>/spec.md).' ] ],
    [ 'a table-row arrow', [ '| Pattern | Output |', '| --- | --- |', '| `src/api/types.ts` | → `src/api/gone.ts` |' ] ],
    [ 'a backtick span that is not a path', [ 'Set `someConfigKey`, `a.b.c` and `no-slash-here`.' ] ],
    [ 'bracket text without a slash or an extension', [ 'See [just prose](notafile).' ] ],
    [ 'a protocol link', [ '[web](https://example.com), [mail](mailto:a@b.c)' ] ],
    [ 'a link to the top of its own file', [ '[top](#)' ] ],
    [ 'an in-page anchor with a placeholder', [ '[a section](#<slug>)' ] ],
    [ 'a backtick span containing whitespace', [ 'Run `node src/api/gone.ts --flag`.' ] ],
    [ 'a slash-bearing span with no file extension', [ 'The request runs through `src/api/resources`.' ] ],
    [ 'a path naming a shape rather than a location', [ 'Every slice has a `types/api.ts`.' ] ],
    [ 'a bare directory naming a convention', [ 'Each slice keeps a `hooks/` folder.' ] ],
  ])('exempts %s', async(_name, lines) => {
    expect(await messagesFor(...lines)).toEqual([]);
  });

  it('still checks a real reference standing beside an illustration', async() => {
    expect(await messagesFor('See `src/slices/<entity>/index.ts` and `src/api/gone.ts`.'))
      .toEqual([ 'path reference does not exist: src/api/gone.ts' ]);
  });

  it('does not read a markdown-link example inside a code span as a link', async() => {
    expect(await messagesFor('Write it as `[Link Text](./rules/gone.md)`.')).toEqual([]);
  });
});

describe('finding order and position', () => {
  it('numbers a finding by its line in the file, fences included', async() => {
    write(DOC, [ '```', 'x', '```', 'See `src/api/gone.ts`.' ].join('\n'));

    expect(await checkFile(repo, DOC)).toEqual([
      { file: DOC, line: 4, message: 'path reference does not exist: src/api/gone.ts' },
    ]);
  });

  it('reports the backtick paths of a line before its links', async() => {
    expect(await messagesFor('`src/api/gone.ts` and [docs](./rules/gone.md)')).toEqual([
      'path reference does not exist: src/api/gone.ts',
      'link target does not exist: ./rules/gone.md',
    ]);
  });

  it('resolves relative references from the realpath of a symlinked entry point', async() => {
    write('.agents/rules/docs.md');
    fs.symlinkSync(path.join(root, DOC), path.join(root, 'CLAUDE.md'));
    write(DOC, 'See `./rules/docs.md`.');

    expect(await checkFile(repo, 'CLAUDE.md')).toEqual([]);
  });
});
