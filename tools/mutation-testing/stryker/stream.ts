import fs from 'fs';

import { isDefined, isRecord } from '../../cli/guards';
import { STREAM_REPORT_FILE } from '../config';
import type { Mutant, MutationReport } from './report';
import { isMutant } from './report';

// One JSON object per line is what makes a file cut off mid-write usable: every complete line before
// the cut is still a whole record.

export type StreamRecord =
  // Emitted once, when Stryker has planned the run: the denominator for how much of the selection a
  // truncated run got through. Like `tested`, it leaves out the mutants Stryker ignores.
  { readonly kind: 'plan'; readonly mutants: number } |
  { readonly kind: 'mutant'; readonly file: string; readonly mutant: Mutant };

export interface StreamedRun {
  readonly report: MutationReport;
  readonly tested: number;
  // null when the run was stopped before Stryker finished planning, which leaves the total unknown
  // rather than zero.
  readonly planned: number | null;
}

export function formatStreamRecord(record: StreamRecord): string {
  return `${ JSON.stringify(record) }\n`;
}

function isStreamRecord(value: unknown): value is StreamRecord {
  if (!isRecord(value)) return false;
  if (value.kind === 'plan') return typeof value.mutants === 'number';
  return value.kind === 'mutant' && typeof value.file === 'string' && isMutant(value.mutant);
}

// Every line that is not a whole record is dropped, blank ones included — the trailing newline of
// the last complete record leaves one, and the last line of a stopped run can be half-written. Any
// other line that does not parse to a record is equally unusable, and dropping it beats failing the
// whole read.
function parseLine(line: string): StreamRecord | undefined {
  try {
    const parsed: unknown = JSON.parse(line);
    return isStreamRecord(parsed) ? parsed : undefined;
  } catch {
    return undefined;
  }
}

export function parseStream(contents: string): StreamedRun {
  const records = contents.split('\n').map(parseLine).filter(isDefined);

  const files: Record<string, { mutants: Array<Mutant> }> = {};
  let planned: number | null = null;
  let tested = 0;

  for (const record of records) {
    if (record.kind === 'plan') {
      planned = record.mutants;
      continue;
    }
    files[record.file] ??= { mutants: [] };
    files[record.file].mutants.push(record.mutant);
    // Stryker reports the mutants its config ignores before it tests anything, so counting them
    // would make a run stopped before its first real result look like one that tested something.
    if (record.mutant.status !== 'Ignored') tested += 1;
  }

  return { report: { files }, tested, planned };
}

// A run stopped before the plugin wrote anything leaves no file at all, which is a stream with
// nothing in it rather than an error: the report then says plainly that no mutant was tested.
export function readStream(): StreamedRun {
  const contents = fs.existsSync(STREAM_REPORT_FILE) ? fs.readFileSync(STREAM_REPORT_FILE, 'utf8') : '';
  return parseStream(contents);
}
