// The library entry, `frontend-home/cli`: what a consumer's own tools share with home's commands. A name
// leaves this file only when no consumer imports it.

export type { LineRange } from './diff';
export { getAllSourceFiles, getChangedFiles, getChangedLineRanges, resolveBaseCommit } from './diff';
export type { FlagSpec, ParsedArgs, UnknownTokenPolicy } from './flags';
export { parseArgs } from './flags';
