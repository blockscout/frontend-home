import { execFileSync } from 'node:child_process';

// A file written a moment ago is listed before it is staged, so the check an author runs on a new document
// reads it. An ignored file is build output or a local note and stays out. A repository nested in this one
// and not ignored, a task worktree for one, comes back from git as a single directory entry with a trailing
// slash: it is no file of this repository.
export function listFiles(root: string): Array<string> {
  return execFileSync('git', [ 'ls-files', '--cached', '--others', '--exclude-standard' ], { cwd: root, encoding: 'utf8' })
    .split('\n')
    .filter((line) => line !== '' && !line.endsWith('/'));
}
