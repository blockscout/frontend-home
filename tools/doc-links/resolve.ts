import { existsSync } from 'node:fs';
import { readFile } from 'node:fs/promises';
import path from 'node:path';

import { withoutFences } from './strip';

// A repository cloned inside the one being checked: one of home's children.
export interface Child {
  readonly root: string;
  readonly files: ReadonlyArray<string>;
}

export interface RepoIndex {
  readonly root: string;
  readonly files: ReadonlyArray<string>;
  // Derived rather than listed, so a new top-level directory needs no edit here. A path is only expected to
  // resolve when its first segment is one of these: `types/api.ts` names a kind of file, `src/api/types.ts`
  // a location. A child's directories count too, so a broken path into a child is still reported.
  readonly topLevel: ReadonlySet<string>;
  // A shared skill or rule in home names a child's file by its path from the child's root, so a
  // root-relative path may resolve in a child as well.
  readonly childRoots: ReadonlyArray<string>;
  // Each child as a repository of its own, for the documents that live in it.
  readonly children: ReadonlyArray<RepoIndex>;
}

const topLevelOf = (files: ReadonlyArray<string>): Array<string> =>
  files.filter((file) => file.includes('/')).map((file) => file.split('/')[0]);

export function buildRepoIndex(root: string, files: ReadonlyArray<string>, children: ReadonlyArray<Child> = []): RepoIndex {
  return {
    root,
    files,
    topLevel: new Set([ files, ...children.map((child) => child.files) ].flatMap(topLevelOf)),
    childRoots: children.map((child) => child.root),
    children: children.map((child) => buildRepoIndex(child.root, child.files)),
  };
}

// A child's document reaches the repository through a symlink, as a child's skill does. It is the child's
// own: its paths name the child's files, never the repository's, so it is judged as the child's own run
// judges it. Against the whole index a directory only the repository has would turn the child's prose into
// a reference.
export function indexFor(repo: RepoIndex, realPath: string): RepoIndex {
  return repo.children.find((child) => realPath.startsWith(child.root + path.sep)) ?? repo;
}

export const isPlaceholder = (target: string): boolean => /[<>{}*]|__/.test(target);

// Resolved against the file's realpath, so a symlinked entry point (`.claude/CLAUDE.md` → `.agents/AGENTS.md`)
// resolves its relative links from where the file really lives.
export function resolves(repo: RepoIndex, realDir: string, target: string): string | undefined {
  const clean = target.replace(/^\.\//, '');
  return [ realDir, repo.root, ...repo.childRoots ]
    .map((base) => path.resolve(base, clean))
    .find((candidate) => existsSync(candidate));
}

// A path that resolves nowhere may still name a real file written short — `toolkit/theme/theme.ts` for
// `src/toolkit/theme/theme.ts`. Reported only when exactly one file of the repository ends with it, which makes the
// intended file certain; `types/api.ts` matches thirty of them and so asserts no single location to check.
// Files only: a bare directory such as `hooks/` names a convention every slice follows, not one location,
// and nothing distinguishes that from shorthand.
export function shorthandFor(repo: RepoIndex, target: string): string | undefined {
  const matches = repo.files.filter((file) => file.endsWith(`/${ target }`));
  return matches.length === 1 ? matches[0] : undefined;
}

// A path whose parent directory sits beside the file was written relative to it — `components/Provider.tsx`
// in a CONTEXT.md is a reference to a neighbour, and its absence is a break. Without this the whole relative
// class goes unprotected: once broken, such a path is indistinguishable from `types/api.ts` naming a kind of
// file, so a renamed neighbour would fail silently.
export function nearby(realDir: string, target: string): boolean {
  const parent = path.dirname(target);
  return parent !== '.' && !target.endsWith('/') && existsSync(path.resolve(realDir, parent));
}

// The reference implementation of GitHub's heading anchor - https://github.com/Flet/github-slugger
export const slugify = (heading: string): string => heading
  .trim()
  .toLowerCase()
  .replace(/[^\p{Alphabetic}\p{M}\p{Nd}\p{Pc}\- ]/gu, '')
  .replace(/ /g, '-');

export async function headingSlugs(absPath: string): Promise<Set<string>> {
  const body = await readFile(absPath, 'utf8');
  return new Set(
    withoutFences(body)
      .filter((line) => /^#{1,6}\s/.test(line))
      .map((line) => slugify(line.replace(/^#{1,6}\s+/, ''))),
  );
}
