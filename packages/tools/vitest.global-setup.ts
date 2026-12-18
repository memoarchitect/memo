import type { TestProject } from 'vitest/node';
import { suiteCannotRun } from './src/testing/compile-source.js';

// The suite runs only where everything it tests is present: a missing compiler or
// example fails the run here, rather than skipping the tests that need it.
export default function setup(project: TestProject): void {
    const problem = suiteCannotRun(project.config.env.MEMO_TOOLCHAIN_COMPILER);
    if (problem) throw new Error(`The MEMO Tools suite cannot run here:\n${problem}`);
}
