// ─── Models from SysML text, through the selected compiler ───────────────────
//
// MEMO parses no SysML, so a test that needs a model from a few lines of source
// compiles them: the same stage 1 and stage 2 a project goes through. The source
// is written to a scratch project, compiled with no library roots, and the
// scratch removed. A test that uses it runs only where a compiler is configured
// (`compilerConfigured`).
//
// A kind a test models with has to be declared, as it must be in any SysML:
// `stubKinds` declares each at the root, where every document sees it.
// ─────────────────────────────────────────────────────────────────────────────

import { mkdirSync, mkdtempSync, realpathSync, rmSync, writeFileSync, existsSync, cpSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join } from 'node:path';
import type { MEMOConfig } from '../model/config.js';
import type { BuilderRegistries } from '../model/complete-model.js';
import { resolveContentPackageRoot } from '../model/paths.js';
import type { MemoModel } from '../model/semantic.js';
import type { ApiModel } from '../stage2/api-model.js';
import { compileModelWithSelected, probeToolchain } from '../toolchain/operations.js';
import { loadProjectModel, type ProjectModel } from '../toolchain/project-model.js';
import { MULTI_SYSTEM_FILES } from './multi-system-fixture.js';

/**
 * OpenSysML as this run configures it: the `sysml-grpc` to start, and a Node
 * client module only when one overrides the pinned `@openmbee/opensysml`
 * dependency (MEMO_OPENSYSML_CLIENT). Undefined without a service binary.
 */
export const openSysMLUnderTest: { binary: string; client?: string } | undefined = process.env.OPENSYSML_BINARY
    ? { binary: process.env.OPENSYSML_BINARY, ...(process.env.MEMO_OPENSYSML_CLIENT ? { client: process.env.MEMO_OPENSYSML_CLIENT } : {}) }
    : undefined;

/** The `memo` flags that select OpenSysML as this run configures it. */
export function openSysMLFlags(opensysml: { binary: string; client?: string }): string[] {
    return [
        '--toolchain.compiler=opensysml',
        `--toolchain.opensysml.binary=${opensysml.binary}`,
        ...(opensysml.client ? [`--toolchain.opensysml.client=${opensysml.client}`] : []),
    ];
}

/** One source document: its text, and the project-relative file it is written to. */
export interface SourceDocument {
    source: string;
    filePath: string;
}

export interface CompiledSource {
    model: MemoModel;
    api: ApiModel;
    /** The scratch project's root, removed once compiled: the handoff names files relative to it. */
    root: string;
}

/** The suite's compiler, as a project's own settings would name it. */
const baseConfig = (config?: Partial<MEMOConfig>): MEMOConfig => ({
    modelName: 'test',
    toolchain: { compiler: process.env.MEMO_TOOLCHAIN_COMPILER },
    ...config,
}) as MEMOConfig;

/**
 * Why the suite's compiler cannot run, or undefined when it can: each role that
 * compiles (validator and lowering) asked through its provider's own probe.
 */
export function compilerUnavailable(compiler = process.env.MEMO_TOOLCHAIN_COMPILER): string | undefined {
    const probe = probeToolchain({ config: { modelName: 'test', toolchain: { compiler } } as MEMOConfig, projectDir: tmpdir() });
    const missing = probe.roles
        .filter(role => role.role === 'validator' || role.role === 'lowering')
        .filter(role => !role.availability.available)
        .map(role => `${role.role} ${role.provider}: ${role.availability.detail ?? 'not available'}`);
    return missing.length ? missing.join('; ') : undefined;
}

/** Whether the suite's compiler can run. The suite's global setup fails the run when it cannot. */
export const compilerConfigured = compilerUnavailable() === undefined;

/** Declare each kind a test uses as a part definition at the root of the model. */
export function stubKinds(names: Iterable<string>): string {
    return [...new Set(names)].map(name => `part def ${name};`).join('\n');
}

/**
 * Compile documents and return the model stage 2 builds from them.
 * Throws the compiler's errors when stage 1 rejects the source.
 */
export async function compileSources(
    documents: readonly SourceDocument[],
    options: { config?: Partial<MEMOConfig>; registries?: BuilderRegistries; stubs?: string; asGiven?: boolean } = {},
): Promise<CompiledSource> {
    return withCompiled(documents, options, compiled => compiled);
}

/**
 * Compile documents and run `use` on the result while the scratch project still
 * exists: a handoff names files by paths under it, which an outline reads.
 */
export async function withCompiled<T>(
    documents: readonly SourceDocument[],
    options: { config?: Partial<MEMOConfig>; registries?: BuilderRegistries; stubs?: string; asGiven?: boolean },
    use: (compiled: CompiledSource) => T | Promise<T>,
): Promise<T> {
    const root = realpathSync(mkdtempSync(join(tmpdir(), 'memo-source-')));
    try {
        const files = new Set<string>();
        for (const document of documents) {
            const relative = document.filePath.replace(/^[/\\]+/, '').replace(/[:*?"<>|]/g, '_') || 'test.sysml';
            // `asGiven` writes each document at its own project-relative path.
            const where = options.asGiven ? relative : join('model', relative);
            const target = join(root, where);
            mkdirSync(dirname(target), { recursive: true });
            writeFileSync(target, document.source, 'utf8');
            files.add(where);
        }
        if (options.stubs) {
            mkdirSync(join(root, 'model'), { recursive: true });
            writeFileSync(join(root, 'model', '__stubs.sysml'), options.stubs, 'utf8');
            files.add(join('model', '__stubs.sysml'));
        }
        const result = await compileModelWithSelected({
            config: baseConfig(options.config),
            projectDir: root,
            libraryDirs: [],
            projectFiles: files,
            registries: options.registries,
            provenance: false,
        });
        if (!result.accepted || !result.model || !result.api) {
            const errors = result.diagnostics.filter(d => d.severity === 'error').map(d => `${d.file ?? ''}:${d.range?.start.line ?? '?'} ${d.message}`);
            throw new Error(`the compiler rejected the test source:\n${errors.join('\n')}`);
        }
        return await use({ model: result.model, api: result.api, root });
    } finally {
        rmSync(root, { recursive: true, force: true });
    }
}

/** The model of one or more documents. */
export async function modelFromSources(
    documents: readonly SourceDocument[],
    options: { config?: Partial<MEMOConfig>; registries?: BuilderRegistries; stubs?: string; asGiven?: boolean } = {},
): Promise<MemoModel> {
    return (await compileSources(documents, options)).model;
}

// ─── A shipped example, compiled once ────────────────────────────────────────

/** The examples shipped inside the installed `@memoarchitect/ontology` package. */
export const EXAMPLES = join(resolveContentPackageRoot(), 'examples');

/**
 * The folder of an example shipped by `@memoarchitect/ontology`.
 * Throws when no such example exists in the installed ontology package.
 */
export function exampleDir(name: string): string {
    const own = join(EXAMPLES, name);
    if (existsSync(join(own, 'memo.package.yaml'))) return own;
    throw new Error(`There is no example "${name}" in ${EXAMPLES}.`);
}

/** What a copy of an example leaves out: caches, installs, a built site and a person's own settings. */
export function exampleCopyFilter(path: string): boolean {
    return !['.memo', 'node_modules', '_site', 'memo.user.yaml'].includes(basename(path));
}

/** Built-in test fixtures materialized on demand so engine tests need no external repository. */
const FIXTURES: Readonly<Record<string, Readonly<Record<string, string>>>> = {
    'multi-system': MULTI_SYSTEM_FILES,
};

/** Write a file map into a new scratch folder and return its real path. */
function materializeFixture(files: Readonly<Record<string, string>>, prefix = 'memo-fixture-'): string {
    const root = realpathSync(mkdtempSync(join(tmpdir(), prefix)));
    for (const [rel, text] of Object.entries(files)) {
        const target = join(root, rel);
        mkdirSync(dirname(target), { recursive: true });
        writeFileSync(target, text, 'utf8');
    }
    return root;
}

/** A copy of an example (or built-in fixture) in a scratch folder, which the caller removes: a test never writes into an example. */
export function copyExample(name: string, prefix = 'memo-example-'): string {
    const fixture = FIXTURES[name];
    if (fixture) return materializeFixture(fixture, prefix);
    const root = realpathSync(mkdtempSync(join(tmpdir(), prefix)));
    cpSync(exampleDir(name), root, { recursive: true, filter: exampleCopyFilter });
    return root;
}

const examples = new Map<string, Promise<ProjectModel>>();

/**
 * One of `@memoarchitect/ontology`'s shipped examples (or a built-in fixture such
 * as `'multi-system'`), compiled through the selected compiler: its handoff holds
 * the ontology and every extension a locator offers, so a test of the ontology
 * asks a compiled project rather than parsing a file. Compiled once per process.
 */
export function compiledExample(name = 'temperature-alarm'): Promise<ProjectModel> {
    let project = examples.get(name);
    if (!project) {
        const fixture = FIXTURES[name];
        if (fixture) {
            const root = materializeFixture(fixture, `memo-${name}-`);
            project = loadProjectModel({ projectRoot: root, config: baseConfig(), cache: false })
                .finally(() => rmSync(root, { recursive: true, force: true }));
        } else {
            project = loadProjectModel({ projectRoot: exampleDir(name), config: baseConfig(), cache: false });
        }
        examples.set(name, project);
    }
    return project;
}

/** Whether the installed `@memoarchitect/ontology` package ships its examples. */
export const examplesPresent = existsSync(join(EXAMPLES, 'temperature-alarm'));

/**
 * Why a suite that compiles examples cannot run here, or undefined when it can:
 * the compiler it selects and `@memoarchitect/ontology`'s examples.
 * A suite's global setup throws this, so a missing piece fails the run instead
 * of skipping the tests that need it.
 */
export function suiteCannotRun(compiler: string | undefined): string | undefined {
    const problems: string[] = [];
    const unavailable = compilerUnavailable(compiler);
    if (unavailable) problems.push(`The suite's compiler, ${compiler}, cannot run (${unavailable}). docs/test-environment.md in memo-meta says how to set it up.`);
    if (!examplesPresent) problems.push(`The @memoarchitect/ontology examples are not at ${EXAMPLES}.`);
    return problems.length ? problems.join('\n') : undefined;
}

// ─── Extra source compiled beside a shipped example ──────────────────────────


/**
 * Compile documents as part of a copy of one of the memo checkout's examples,
 * so they see the real ontology. `files` are written under the copy at the
 * project-relative paths given; the project is the example's own, extended.
 * `use` runs while the copy exists.
 */
export async function withExample<T>(
    files: Record<string, string>,
    use: (project: ProjectModel, root: string) => T | Promise<T>,
    example = 'temperature-alarm',
): Promise<T> {
    const root = copyExample(example);
    try {
        for (const [path, text] of Object.entries(files)) {
            mkdirSync(dirname(join(root, path)), { recursive: true });
            writeFileSync(join(root, path), text, 'utf8');
        }
        const project = await loadProjectModel({ projectRoot: root, config: baseConfig(), cache: false });
        return await use(project, root);
    } finally {
        rmSync(root, { recursive: true, force: true });
    }
}
