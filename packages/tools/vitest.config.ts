import { mkdtempSync } from 'node:fs';
import { availableParallelism, tmpdir, totalmem } from 'node:os';
import { join } from 'node:path';
import { defineConfig } from 'vitest/config';
import { RECOMMENDED_COMPILER } from './src/toolchain/providers/recommended.js';

const compiler = process.env.MEMO_TEST_COMPILER ?? process.env.MEMO_TOOLCHAIN_COMPILER ?? RECOMMENDED_COMPILER;

export default defineConfig({
    test: {
        // Each worker is given 3 GB for a test and the compiler it starts: more workers than memory holds make tests time out.
        // `--maxWorkers` or VITEST_MAX_WORKERS chooses another number.
        maxWorkers: Math.max(1, Math.min(availableParallelism() - 1, Math.floor(totalmem() / 2 ** 30 / 3))),
        include: ['src/**/*.{test,spec}.{ts,tsx}'],
        exclude: [
            'lib/**', 'node_modules/**',
            // Shared tests can use OpenSysML, but its dedicated suites stay disabled.
            '**/opensysml-*.test.ts',
            ...(compiler === 'syside' ? [] : ['**/syside-*.test.ts', '**/stage1-cache.test.ts']),
        ],
        globalSetup: ['./vitest.global-setup.ts'],
        // A test that needs a model compiles it with the selected compiler.
        testTimeout: 60_000,
        // The examples and templates name no compiler; the suite says which one
        // it runs under, as a user's own settings would. Commands it spawns inherit it.
        // Nor does the suite read or write the developer's own settings file
        // (`memo-architect init` puts a compiler there): it gets a directory of its own.
        env: {
            MEMO_TEST_COMPILER: compiler,
            MEMO_TOOLCHAIN_COMPILER: compiler,
            MEMO_CONFIG_DIR: mkdtempSync(join(tmpdir(), 'memo-test-config-')),
            // A pinned build installs its commit's ontology with npm; the suite does not reach the registry.
            MEMO_PINNED_INSTALL: 'off',
        },
    },
});
