// ─── The default compiler ────────────────────────────────────────────────────
//
// The compilers that fill the validator and lowering roles when a project, the
// user and the command line all leave them unnamed, in order of preference:
// sysml-toolkit where `@sysml/wasm` is installed (open source, in-process, no
// daemon, no licence), else SysIDE Pro where it is installed (its licence
// covers running it from another tool). No imports, so `effective.ts` can read
// it without naming a provider, and the test suites' config files can too.
// ─────────────────────────────────────────────────────────────────────────────

export const DEFAULT_COMPILERS: readonly string[] = ['sysml-toolkit', 'syside'];

/** The first of them: what the test suites and the baselines run under when nothing else is chosen. */
export const RECOMMENDED_COMPILER = DEFAULT_COMPILERS[0];
