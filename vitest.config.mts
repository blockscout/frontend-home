import { defineConfig } from 'vitest/config';

// The one vitest config of home: `pnpm test`, the coverage run of the code-complexity gate and the
// mutation-testing gate all read it.
export default defineConfig({
  test: {
    // Home's specs only. The children cloned inside home and the task worktrees have specs of their own,
    // which a default lookup from the root would pick up.
    include: [ 'tools/**/*.spec.{ts,mts}' ],
    // Named, so that vitest does not add its github-actions reporter under CI: Stryker ends one test run
    // per mutant, and each would write a block into the job summary.
    reporters: [ 'default' ],
    coverage: {
      // Only what the gates score. A file no spec imports is then in the report at 0%.
      include: [ 'tools/**/*.{ts,mts,mjs}' ],
      exclude: [ '**/dist/**', '**/*.spec.*', '**/*.d.ts', '**/*.d.mts' ],
    },
  },
});
