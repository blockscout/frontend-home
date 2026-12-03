import { describe, expect, it } from 'vitest';

import type { MutationTestingConfig } from '../config';
import { buildStrykerConfig } from './config';

const CONFIG: MutationTestingConfig = {
  budgetMinutes: 15,
  timeoutMs: 60_000,
  vitestConfig: undefined,
  ignorePatterns: [],
  dryRunTimeoutMinutes: undefined,
};

describe('buildStrykerConfig', () => {
  it('passes the consumer\'s timeout and vitest config through', () => {
    expect(buildStrykerConfig({ ...CONFIG, vitestConfig: 'tools/vitest.config.ts', dryRunTimeoutMinutes: 10 })).toMatchObject({
      timeoutMS: 60_000,
      vitest: { configFile: 'tools/vitest.config.ts' },
      dryRunTimeoutMinutes: 10,
    });
  });

  // An explicit undefined would be written out as a key Stryker then validates.
  it('leaves an unset option out, so Stryker applies its own default', () => {
    const strykerConfig = buildStrykerConfig(CONFIG);
    expect(strykerConfig).not.toHaveProperty('vitest');
    expect(strykerConfig).not.toHaveProperty('dryRunTimeoutMinutes');
  });

  it('keeps the run\'s own output out of the sandbox, after the consumer\'s patterns', () => {
    expect(buildStrykerConfig({ ...CONFIG, ignorePatterns: [ '**', '!/src/**' ] }).ignorePatterns)
      .toEqual([ '**', '!/src/**', '/.mutation-testing' ]);
  });

  // A static mutant's verdict depends on module load order across the suite, so counting them would
  // make two runs over one tree disagree.
  it('ignores static mutants', () => {
    expect(buildStrykerConfig(CONFIG)).toMatchObject({ ignoreStatic: true });
  });

  it('leaves the five logic mutator classes on', () => {
    const { mutator } = buildStrykerConfig(CONFIG) as { readonly mutator: { readonly excludedMutations: ReadonlyArray<string> } };
    for (const kept of [ 'ConditionalExpression', 'EqualityOperator', 'LogicalOperator', 'ArithmeticOperator', 'BooleanLiteral' ]) {
      expect(mutator.excludedMutations).not.toContain(kept);
    }
  });
});
