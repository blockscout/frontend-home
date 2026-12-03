import type { Rule } from 'eslint';

export type StrykerDisableProblem = 'noMutator' | 'fileScoped' | 'wildcard' | 'noReason';

export function strykerDisableProblem(comment: string): StrykerDisableProblem | undefined;

export const strykerDisableRule: Rule.RuleModule;
