import { cpSync, existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, relative, resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import type { MEMOConfig } from '../model/config.js';
import { discoverProjectSources } from '../model/native-project.js';
import { apiProjectSourcePackages } from '../stage2/project-from-api.js';
import { createDefaultRegistry } from '../toolchain/default-registry.js';
import { resolveToolchain } from '../toolchain/effective.js';
import { compileWithSysmlToolkit } from '../toolchain/providers/sysml-toolkit-lowering.js';
import {
    SYSML_TOOLKIT_PROVIDER_ID,
    parseToolkitCheckFindings,
    probeSysmlToolkit,
    resolveSysmlToolkitWasmDir,
} from '../toolchain/providers/sysml-toolkit.js';

const config = (toolchain: MEMOConfig['toolchain']): MEMOConfig => ({ modelName: 'test', toolchain });

describe('sysml-toolkit provider registration and probe', () => {
    it('is registered as both validator and lowering provider', () => {
        const registry = createDefaultRegistry();
        const effective = resolveToolchain(config({ compiler: SYSML_TOOLKIT_PROVIDER_ID }), registry);
        expect(effective.validator).toBe(SYSML_TOOLKIT_PROVIDER_ID);
        expect(effective.lowering).toBe(SYSML_TOOLKIT_PROVIDER_ID);
        expect(registry.schema().some(leaf => leaf.path === `${SYSML_TOOLKIT_PROVIDER_ID}.wasm`)).toBe(true);
    });

    it('reports unavailable when wasm path points to a missing directory', () => {
        const avail = probeSysmlToolkit(config({
            [SYSML_TOOLKIT_PROVIDER_ID]: { wasm: '/nonexistent/sysml-wasm-dir' },
        }));
        expect(avail.available).toBe(false);
        expect(avail.transport).toBe('in-process');
    });

    it('maps toolkit JSON findings into MEMO diagnostics', () => {
        const raw = JSON.stringify({
            findings: [
                { severity: 'error', stage: 'context', message: 'duplicate name', unit: 10, line: 4, column: 7 },
                { severity: 'warn', stage: 'referential', message: 'unused private import', unit: 11, line: 2, col: 3 },
            ],
        });
        const diagnostics = parseToolkitCheckFindings(raw, ['/proj/a.sysml', '/proj/b.sysml'], 10, '0.13.1');
        expect(diagnostics).toHaveLength(2);
        expect(diagnostics[0]).toMatchObject({
            domain: 'sysml',
            provider: SYSML_TOOLKIT_PROVIDER_ID,
            providerVersion: '0.13.1',
            severity: 'error',
            file: '/proj/a.sysml',
            code: 'context',
            range: { start: { line: 4, column: 7 } },
        });
        expect(diagnostics[1]).toMatchObject({
            severity: 'warning',
            file: '/proj/b.sysml',
            range: { start: { line: 2, column: 3 } },
        });
    });
});

import { EXAMPLES, examplesPresent } from '../testing/compile-source.js';

const HAS_WASM = resolveSysmlToolkitWasmDir(config({})) !== undefined;
const EXAMPLE_DIR = join(EXAMPLES, 'temperature-alarm');

describe.skipIf(!HAS_WASM || process.env.MEMO_TOOLCHAIN_COMPILER !== 'sysml-toolkit')('sysml-toolkit live compile', () => {
    it('rejects invalid SysML with error diagnostics and no model', async () => {
        const dir = mkdtempSync(join(tmpdir(), 'memo-toolkit-err-'));
        try {
            writeFileSync(join(dir, 'bad.sysml'), 'package Broken { part a; part a; }\n', 'utf8');
            const result = await compileWithSysmlToolkit({
                config: config({ compiler: SYSML_TOOLKIT_PROVIDER_ID }),
                projectDir: dir,
                libraryDirs: [],
                projectFiles: new Set(['bad.sysml']),
            });
            expect(result.accepted).toBe(false);
            expect(result.model).toBeUndefined();
            expect(result.diagnostics.some(d => d.severity === 'error')).toBe(true);
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });

    it.skipIf(!examplesPresent)('compiles temperature-alarm with Stage 2 output, disk cache, and warm edits', async () => {
        const tmpDir = mkdtempSync(join(tmpdir(), 'memo-toolkit-example-'));
        const cacheDir = join(tmpDir, 'cache');
        const projectCopy = join(tmpDir, 'temperature-alarm');
        try {
            cpSync(EXAMPLE_DIR, projectCopy, {
                recursive: true,
                filter: src => {
                    const rel = relative(EXAMPLE_DIR, src);
                    if (!rel) return true;
                    const first = rel.split('/')[0];
                    return !['.memo', '.venv', 'node_modules', 'output', '.git'].includes(first);
                },
            });
            const sources = discoverProjectSources(EXAMPLE_DIR);
            const libraryDirs = [...new Set(sources.libraryRoots.map(r => r.sysmlDir))];
            const projectFiles = new Set(sources.projectFiles.map(f => relative(EXAMPLE_DIR, f)));
            const opts = {
                config: config({ compiler: SYSML_TOOLKIT_PROVIDER_ID }),
                projectDir: projectCopy,
                libraryDirs,
                projectFiles,
                resolveProject: true,
                cacheDir,
            };

            const cold = await compileWithSysmlToolkit(opts);
            expect(cold.accepted).toBe(true);
            expect(cold.cached).toBe(false);
            const elemCount = cold.model?.elements.size ?? 0;
            const relCount = cold.model?.relationships.length ?? 0;
            expect(elemCount).toBeGreaterThan(0);
            expect(relCount).toBeGreaterThan(0);

            const { packages } = apiProjectSourcePackages(cold.api!, projectCopy);
            expect(packages.length).toBeGreaterThan(0);

            // Verify source byte spans and line/column are populated in ApiModel index.
            const sampleId = [...(cold.model?.elements.keys() ?? [])][0];
            const sampleElem = sampleId ? cold.api?.resolve(sampleId) : undefined;
            const sampleSource = sampleElem ? cold.api?.source(sampleElem['@id']) : undefined;
            expect(sampleSource?.startByte).toBeTypeOf('number');
            expect(sampleSource?.endByte).toBeTypeOf('number');
            expect(sampleSource?.line).toBeGreaterThan(0);

            // Second compile with no change hits disk cache.
            const cached = await compileWithSysmlToolkit(opts);
            expect(cached.accepted).toBe(true);
            expect(cached.cached).toBe(true);
            expect(cached.model?.elements.size).toBe(elemCount);
            expect(cached.model?.relationships.length).toBe(relCount);

            // Warm value edit reuses PreparedLibrary + settledOutcomes.
            const modelFile = join(projectCopy, 'model/systems/temperature_alarm/arch/logical/temperature_alarm.sysml');
            const orig = readFileSync(modelFile, 'utf8');
            writeFileSync(modelFile, `${orig}\n// warm edit comment\n`, 'utf8');
            const warm = await compileWithSysmlToolkit(opts);
            expect(warm.accepted).toBe(true);
            expect(warm.cached).toBe(false);
            expect(warm.model?.elements.size).toBe(elemCount);
            expect(warm.model?.relationships.length).toBe(relCount);
        } finally {
            rmSync(tmpDir, { recursive: true, force: true });
        }
    }, 30_000);

    it('compiles text that is not written yet, and caches it under that text', async () => {
        const dir = mkdtempSync(join(tmpdir(), 'memo-toolkit-sources-'));
        const cacheDir = join(dir, '.cache');
        const file = join(dir, 'a.sysml');
        try {
            writeFileSync(file, 'package A {\n    part def P;\n}\n', 'utf8');
            const edited = 'package A {\n    part def P;\n    part def Q;\n}\n';
            const opts = {
                config: config({ compiler: SYSML_TOOLKIT_PROVIDER_ID }),
                projectDir: dir,
                libraryDirs: [],
                projectFiles: new Set(['a.sysml']),
                cacheDir,
            };
            const checked = await compileWithSysmlToolkit({ ...opts, sources: new Map([[file, edited]]) });
            expect(checked.accepted).toBe(true);
            expect(readFileSync(file, 'utf8')).not.toContain('Q');
            const declared = (api: typeof checked.api) => api?.ofType('PartDefinition')
                .find(d => api.declaredName(d['@id']) === 'Q');
            expect(checked.api?.source(declared(checked.api)!['@id'])?.line).toBe(3);

            writeFileSync(file, edited, 'utf8');
            const written = await compileWithSysmlToolkit(opts);
            expect(written.cached).toBe(true);
            expect(written.api?.source(declared(written.api)!['@id'])?.line).toBe(3);
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });
});
