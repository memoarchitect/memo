import { RECOMMENDED_COMPILER } from './src/toolchain/providers/recommended.js';
import { suiteCannotRun } from './src/testing/compile-source.js';

// The suite runs only where everything it tests is present: a missing compiler or
// example fails the run here, rather than skipping the tests that need it.
export default function setup(): void {
    const problem = suiteCannotRun(process.env.MEMO_TEST_COMPILER ?? RECOMMENDED_COMPILER);
    if (problem) throw new Error(`The MEMO Tools suite cannot run here:\n${problem}`);
}
