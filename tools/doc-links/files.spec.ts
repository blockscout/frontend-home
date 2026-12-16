import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

import { describe, it, expect, beforeEach, afterEach } from 'vitest';

import { listFiles } from './files';

let root: string;

function write(rel: string, body = ''): void {
  const absPath = path.join(root, rel);
  fs.mkdirSync(path.dirname(absPath), { recursive: true });
  fs.writeFileSync(absPath, body);
}

function git(cwd: string, ...args: Array<string>): void {
  execFileSync('git', args, { cwd, stdio: 'ignore' });
}

beforeEach(() => {
  root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), 'doc-links-files-')));
  git(root, 'init');
});

afterEach(() => {
  fs.rmSync(root, { recursive: true, force: true });
});

describe('listFiles', () => {
  it('lists a staged file', () => {
    write('tools/thing/CONTEXT.md');
    git(root, 'add', 'tools/thing/CONTEXT.md');

    expect(listFiles(root)).toEqual([ 'tools/thing/CONTEXT.md' ]);
  });

  it('lists a new file that is not staged yet, so a document is checked before its first commit', () => {
    write('tools/thing/CONTEXT.md');

    expect(listFiles(root)).toEqual([ 'tools/thing/CONTEXT.md' ]);
  });

  it('leaves out an ignored file', () => {
    write('.gitignore', 'dist/\n');
    write('tools/thing/dist/README.md');

    expect(listFiles(root)).toEqual([ '.gitignore' ]);
  });

  it('leaves out a repository nested in this one, which git reports as a directory', () => {
    write('README.md');
    write('worktrees/task/CONTEXT.md');
    git(path.join(root, 'worktrees/task'), 'init');

    expect(listFiles(root)).toEqual([ 'README.md' ]);
  });
});
