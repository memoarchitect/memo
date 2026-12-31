import { existsSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { afterEach, describe, expect, it } from 'vitest';
import { resolveLayerFromPath, resolveNamespaceFromPath } from '../model/layer-resolver.js';
import { discoverLibraryRoots, discoverProjectSources, unlistedPackages, type LibraryRoot } from '../model/native-project.js';
import { applyPackageMigration, planPackageMigration } from '../model/package-migration.js';
import { libraryDirectories, loadLibrary, originalPath } from '../model/reference-library.js';
import type { MEMOConfig } from '../model/config.js';
import { bundledPackagesFirst, useBundledPackages } from '../model/installed-packages.js';
import { checkLockFile } from '../model/lock.js';
import { compileResolvedProject } from '../toolchain/operations.js';

// From 1.2 the methodology and each extension are packages of their own, installed from npm or Sysand.

let base = '';
afterEach(() => { if (base) rmSync(base, { recursive: true, force: true }); base = ''; });

/** A project on disk: its files by path. */
function project(files: Record<string, string>): string {
    base = realpathSync(mkdtempSync(join(tmpdir(), 'memo-packages-')));
    mkdirSync(join(base, '.git'));
    const root = join(base, 'device');
    for (const [path, text] of Object.entries({ 'memo.package.yaml': 'name: device\nentrypoint: model/methodology/project.sysml\ninclude: [model]\n', ...files })) {
        mkdirSync(dirname(join(root, path)), { recursive: true });
        writeFileSync(join(root, path), text);
    }
    return root;
}

/** An environment as `sysand sync` writes it. */
const environment = (...packages: { publisher: string; name: string; version: string; folder: string }[]) =>
    ['version = "0.1"', ...packages.map(p => `\n[[project]]\npublisher = "${p.publisher}"\nname = "${p.name}"\nversion = "${p.version}"\npath = "lib/${p.folder}"\nidentifiers = [\n    "pkg:sysand/${p.publisher}/${p.name}",\n]`)].join('\n');
const npmPackage = (name: string, version: string, dependencies: Record<string, string> = {}) => ({
    [`node_modules/${name}/package.json`]: JSON.stringify({ name, version, dependencies }),
    [`node_modules/${name}/memo.package.yaml`]: `name: '${name}'\nversion: ${version}\nsysmlDir: ./src\n`,
    [`node_modules/${name}/src/p.sysml`]: `package ${name.replace(/\W/g, '_')} { }\n`,
});
const ENTRY = 'model/methodology/project.sysml';

describe('packages installed by Sysand', () => {
    it('are library roots, MEMO\'s under their npm name and any other publisher\'s under its own', () => {
        const root = project({
            [ENTRY]: 'package device { }\n',
            '.sysand/env.toml': environment(
                { publisher: 'memoarchitect', name: 'memo-extension-clinical', version: '1.2.0', folder: 'clinical' },
                { publisher: 'acme', name: 'pumps', version: '0.3.0', folder: 'pumps' }),
            '.sysand/lib/clinical/src/clinical.sysml': 'package memo_extension_clinical { }\n',
            '.sysand/lib/pumps/pumps.sysml': 'package pumps { }\n',
        });
        const roots = new Map(discoverLibraryRoots(root).map(r => [r.packageName, r]));
        expect(roots.get('@memoarchitect/extension-clinical')).toMatchObject({ packageVersion: '1.2.0', sysmlDir: join(root, '.sysand/lib/clinical/src') });
        expect(roots.get('acme/pumps')).toMatchObject({ packageVersion: '0.3.0', sysmlDir: join(root, '.sysand/lib/pumps') });
    });

    it('win over the same package from npm, and a warning names both versions only when they differ', () => {
        // MEMO Tools carries this package too, at the version it has in the repository, so the project's is that one.
        const version: string = JSON.parse(readFileSync(new URL('../../../extension-clinical/package.json', import.meta.url), 'utf8')).version;
        const files = (npm: string) => ({
            [ENTRY]: 'package device { }\n',
            'package.json': JSON.stringify({ name: 'device', dependencies: { '@memoarchitect/extension-clinical': npm } }),
            ...npmPackage('@memoarchitect/extension-clinical', npm),
            '.sysand/env.toml': environment({ publisher: 'memoarchitect', name: 'memo-extension-clinical', version: version, folder: 'clinical' }),
            '.sysand/lib/clinical/src/clinical.sysml': 'package memo_extension_clinical { }\n',
        });
        const warnings = (root: string) => discoverProjectSources(root).diagnostics.map(d => d.message).filter(m => m.includes('extension-clinical'));
        const root = project(files('99.0.0'));
        expect(discoverLibraryRoots(root).filter((r: LibraryRoot) => r.packageName === '@memoarchitect/extension-clinical').map(r => r.dir)).toEqual([join(root, '.sysand/lib/clinical')]);
        expect(warnings(root)).toHaveLength(1);
        expect(warnings(root)[0]).toContain(version);
        expect(warnings(root)[0]).toContain('99.0.0');
        rmSync(base, { recursive: true, force: true });
        expect(warnings(project(files(version)))).toEqual([]);
    });
});

describe('a project that keeps an ontology from before 2.0', () => {
    const SCOPE = '@memoarchitect/';
    const uses = (...names: string[]) => JSON.stringify({ usage: names.map(name => ({ resource: `pkg:sysand/memoarchitect/memo-${name}` })) });
    const files = (clinical: string, listed: string[], ontology = '1.2.1') => ({
        [ENTRY]: 'package device { }\n',
        'package.json': JSON.stringify({ name: 'device', dependencies: Object.fromEntries(listed.map(name => [SCOPE + name, '^1.2.0'])) }),
        '.sysand/env.toml': environment(...[['ontology', ontology], ['core', '2.0.0'], ['risk', '2.0.0'], ['extension-clinical', clinical]]
            .map(([name, version]) => ({ publisher: 'memoarchitect', name: `memo-${name}`, version, folder: name }))),
        ...Object.fromEntries(['ontology', 'core', 'risk', 'extension-clinical'].map(name => [`.sysand/lib/${name}/src/p.sysml`, 'package p { }\n'])),
        '.sysand/lib/ontology/.project.json': ontology.startsWith('1.2.') ? uses() : uses('core', 'risk', 'extension-clinical'),
        '.sysand/lib/core/.project.json': uses(),
        '.sysand/lib/risk/.project.json': uses('core'),
        '.sysand/lib/extension-clinical/.project.json': clinical === '1.2.1' ? uses('ontology') : uses('operational'),
    });
    const names = (root: string) => discoverLibraryRoots(root).map(r => r.packageName);
    const problems = (root: string) => discoverProjectSources(root).diagnostics.filter(d => d.code === 'package-ontology-mismatch').map(d => d.message);

    it('has the layers and disciplines in it, so the separate ones are left out', () => {
        const root = project(files('1.2.1', ['ontology', 'extension-clinical']));
        expect(names(root)).toEqual(expect.arrayContaining([`${SCOPE}ontology`, `${SCOPE}extension-clinical`, `${SCOPE}methodology-default`]));
        for (const part of ['core', 'risk', 'operational', 'assurance']) expect(names(root)).not.toContain(SCOPE + part);
        expect(problems(root)).toEqual([]);
    });

    it('is not read in MEMO Architect, which uses the packages it comes with and says so', () => {
        const root = project(files('1.2.0', ['ontology', 'extension-clinical'], '1.2.0'));
        try {
            useBundledPackages();
            const found = discoverProjectSources(root);
            for (const { packageName, dir } of found.libraryRoots) expect([packageName, dir.startsWith(root)]).toEqual([packageName, false]);
            expect(names(root)).toEqual(expect.arrayContaining([`${SCOPE}core`, `${SCOPE}risk`, `${SCOPE}extension-clinical`]));
            const [notice, ...rest] = found.diagnostics.filter(({ code }) => code === 'project-lists-other-versions');
            expect(rest).toEqual([]);
            expect(notice.message).toContain('The project lists other versions: ontology 1.2.0, extension-clinical 1.2.0. Run');
            expect(found.diagnostics.map(({ code }) => code)).not.toContain('library-root-shadowed');
            // A lock file that names the older ontology is no change of the project.
            writeFileSync(join(root, 'memo.lock.yaml'), `ontology: "${SCOPE}ontology"\nversion: "1.1.0"\npackages: []\n`);
            const roots = [{ ...found.libraryRoots.find(({ packageName }) => packageName === `${SCOPE}ontology`)!, origin: 'ontology', importDepth: 1 }];
            expect(checkLockFile(root, roots as never).ok).toBe(true);
            delete process.env.MEMO_BUNDLED_PACKAGES;
            expect(checkLockFile(root, roots as never).ok).toBe(false);
            useBundledPackages();
            const pinned = join(root, '.memo/pinned/abc');
            expect(bundledPackagesFirst(root)).toBe(true);
            expect(bundledPackagesFirst(pinned)).toBe(false);
        } finally { delete process.env.MEMO_BUNDLED_PACKAGES; }
        expect(names(root)).not.toContain(`${SCOPE}core`);
    });

    it('gets one error that names both versions when it lists a package from the other side of 2.0', async () => {
        const root = project(files('2.0.0', ['ontology', 'extension-clinical']));
        const message = expect.stringMatching(/extension-clinical 2\.0\.0 cannot be used with @memoarchitect\/ontology 1\.2\.1.*memo upgrade/);
        expect(problems(root)).toEqual([message]);
        expect(await compileResolvedProject({ config: { modelName: 'device', toolchain: { compiler: 'sysml-toolkit' } } as MEMOConfig, projectDir: root })).toMatchObject({ accepted: false, diagnostics: [{ severity: 'error', message }] });
        // One it does not list came with MEMO Tools.
        rmSync(base, { recursive: true, force: true });
        expect(problems(project(files('2.0.0', ['ontology'])))).toEqual([]);
        // The other way round, and the two at one version.
        rmSync(base, { recursive: true, force: true });
        expect(problems(project(files('1.2.1', ['ontology', 'extension-clinical'], '2.0.0')))).toEqual([expect.stringMatching(/extension-clinical 1\.2\.1 cannot be used with @memoarchitect\/ontology 2\.0\.0/)]);
        rmSync(base, { recursive: true, force: true });
        expect(problems(project(files('2.0.0', ['ontology', 'extension-clinical'], '2.0.0')))).toEqual([]);
    });
});

describe('memo migrate-packages', () => {
    const at = (version: string) => () => version;
    const OLD = `package device {
    private import memo::*;
    // Not a use: MethodologyDefinition
    part binding : ModelMethodBinding { ref :>> selectedMethodology = mdDefaultDefinition; }
}
`;
    it('adds the import and the dependencies, and nothing on a second run', () => {
        const root = project({
            [ENTRY]: OLD,
            'model/plain.sysml': 'package plain {\n    private import memo::*; // MethodologyDefinition\n    part user : User;\n}\n',
            'package.json': JSON.stringify({ name: 'device', dependencies: { '@memoarchitect/ontology': '^1.1.0', other: '2.0.0' } }),
        });
        applyPackageMigration(planPackageMigration(root, at('1.2.0')));
        expect(readFileSync(join(root, ENTRY), 'utf8')).toBe(OLD.replace('memo::*;\n', 'memo::*;\n    private import memo_methodology::*;\n'));
        expect(readFileSync(join(root, 'model/plain.sysml'), 'utf8')).not.toContain('memo_methodology');
        expect(JSON.parse(readFileSync(join(root, 'package.json'), 'utf8')).dependencies)
            .toEqual({ '@memoarchitect/methodology-default': '^1.2.0', '@memoarchitect/ontology': '^1.2.0', other: '2.0.0' });
        expect(planPackageMigration(root, at('1.2.0')).changes).toEqual([]);
    });

    it('lists the packages in a Sysand project\'s .project.json', () => {
        const root = project({
            [ENTRY]: OLD.replace('memo::*;', 'memo::*;\n    public import memo_extension_anatomy::*;'),
            '.project.json': JSON.stringify({ name: 'device', version: '0.1.0', usage: [{ resource: 'pkg:sysand/memoarchitect/memo-ontology', versionConstraint: '^1.1.0' }] }),
        });
        const plan = planPackageMigration(root, at('1.2.0'));
        applyPackageMigration(plan);
        expect(plan.install).toBe('sysand sync');
        expect(JSON.parse(readFileSync(join(root, '.project.json'), 'utf8')).usage).toEqual([
            { resource: 'pkg:sysand/memoarchitect/memo-ontology', versionConstraint: '^1.2.0' },
            { resource: 'pkg:sysand/memoarchitect/memo-methodology-default', versionConstraint: '^1.2.0' },
            { resource: 'pkg:sysand/memoarchitect/memo-extension-anatomy', versionConstraint: '^1.2.0' },
        ]);
        expect(existsSync(join(root, 'package.json'))).toBe(false);
    });

    const GENERATED = '// GENERATED by `memo anatomy generate`. Do not edit.\n';
    it('replaces generated anatomy with the package, and deletes only what MEMO generated', () => {
        const files = {
            [ENTRY]: OLD.replace('memo::*;', 'memo::*;\n    public import device_anatomy_fma::*;'),
            'memo_packages/device-anatomy-fma/memo.package.yaml': 'name: device-anatomy-fma\nsysmlDir: .\n',
            'memo_packages/device-anatomy-fma/device_anatomy_fma.sysml': `${GENERATED}package device_anatomy_fma { }\n`,
        };
        const root = project(files);
        applyPackageMigration(planPackageMigration(root, at('1.2.0')));
        expect(readFileSync(join(root, ENTRY), 'utf8')).toContain('public import memo_extension_anatomy_fma::*;');
        expect(Object.keys(JSON.parse(readFileSync(join(root, 'package.json'), 'utf8')).dependencies)).toContain('@memoarchitect/extension-anatomy');
        expect(existsSync(join(root, 'memo_packages'))).toBe(false);
        rmSync(base, { recursive: true, force: true });

        // A model that names organs gets the body systems they are in. A word in a comment is no use of one.
        const organs = project({ ...files, 'model/patient.sysml': 'package patient {\n    private import device_anatomy_fma::*;\n    // Head and hand.\n    part target : Heart;\n    part other : device_anatomy_fma::Stomach;\n}\n' });
        applyPackageMigration(planPackageMigration(organs, at('1.2.0')));
        const model = readFileSync(join(organs, 'model/patient.sysml'), 'utf8');
        expect(model).toContain('    private import memo_extension_anatomy_cardiovascular::*;\n    private import memo_extension_anatomy_digestive::*;\n    // Head');
        expect(model).toContain('part other : memo_extension_anatomy_digestive::Stomach;');
        expect(readFileSync(join(organs, ENTRY), 'utf8')).toContain('public import memo_extension_anatomy_cardiovascular::*;\n    public import memo_extension_anatomy_digestive::*;');
        const listed = Object.keys(JSON.parse(readFileSync(join(organs, 'package.json'), 'utf8')).dependencies).filter(name => name.includes('anatomy'));
        expect(listed).toEqual(['@memoarchitect/extension-anatomy-cardiovascular', '@memoarchitect/extension-anatomy-digestive']);
        rmSync(base, { recursive: true, force: true });

        // One file somebody wrote, and the whole folder stays, imported as before.
        const edited = project({ ...files, 'memo_packages/device-anatomy-fma/own.sysml': 'package own { }\n' });
        const plan = planPackageMigration(edited, at('1.2.0'));
        expect(plan.folders).toEqual([]);
        applyPackageMigration(plan);
        expect(readFileSync(join(edited, ENTRY), 'utf8')).toContain('device_anatomy_fma::*');
    });

    it('names a copy of a MEMO package and leaves it, and says nothing of the project\'s own package', () => {
        const root = project({
            [ENTRY]: OLD,
            'memo_packages/clinical/memo.package.yaml': "name: '@memoarchitect/example-extension-clinical'\nsysmlDir: .\n",
            'memo_packages/robot-platform/memo.package.yaml': 'name: robot-platform\nsysmlDir: .\n',
        });
        const plan = planPackageMigration(root, at('1.2.0'));
        applyPackageMigration(plan);
        expect(plan.copies).toEqual([join(root, 'memo_packages/clinical')]);
        expect(plan.changes.join('\n')).not.toContain('robot-platform');
        expect(existsSync(join(root, 'memo_packages/clinical'))).toBe(true);
    });
});

describe('memo migrate-packages on a project of MEMO 1.2', () => {
    const versions: Record<string, string> = { '@memoarchitect/methodology-default': '2.1.0', '@memoarchitect/extension-anatomy': '2.0.2' };
    const versionOf = (name: string) => versions[name] ?? '2.0.0';
    const npm = (dependencies: Record<string, string>) => ({ 'package.json': JSON.stringify({ name: 'device', dependencies }) });
    const listed = (root: string) => JSON.parse(readFileSync(join(root, 'package.json'), 'utf8')).dependencies;

    /** A project with one model file beside its entrypoint, brought to 2.0: the file, and what the command says. */
    const upgraded = (model: string, dependencies: Record<string, string> = { '@memoarchitect/ontology': '1.2.1' }): { text: string; changes: string[]; root: string } => {
        const root = project({ [ENTRY]: 'package device { private import memo::*; }\n', 'model/m.sysml': model, ...npm(dependencies) });
        const plan = planPackageMigration(root, versionOf);
        applyPackageMigration(plan);
        expect(planPackageMigration(root, versionOf).changes).toEqual([]);
        return { root, text: readFileSync(join(root, 'model/m.sysml'), 'utf8'), changes: plan.changes };
    };

    it('leaves a model alone that uses no name that changed', () => {
        const model = 'package m {\n    private import memo::*;\n    // An Interface, #mitigates and a ModelKind in a comment are no use of one.\n    part pump : System;\n    connection c : Mitigates connect a to b;\n}\n';
        const { text, changes } = upgraded(model, { '@memoarchitect/ontology': '2.0.0' });
        expect(text).toBe(model);
        expect(changes).toEqual([]);
    });

    it('renames packages and types, and leaves a type of the project that has such a name', () => {
        const { text } = upgraded(`package m {
    private import memo_core_common::*;
    private import memo_assurance_safety_risk_analysis::*;
    private import memo_methodology_patterns::*;
    part link : Interface;
    part step : MethodologyWorkflowStep { attribute :>> outputKinds = ("Interface", "System"); }
    part organs : AnatomySelector {
        @MemoIdentity { :>> label = "Organs"; }
        attribute :>> depth = 2;
    }
    part lead : ProjectLead;
}
`);
        expect(text).toBe(`package m {
    private import memo_core_elements::*;
    private import memo_assurance_risk_analysis::*;
    part link : MemoInterface;
    part step : ModelingStep { attribute :>> outputKinds = ("MemoInterface", "System"); }
    part lead : MemoStakeholder;
}
`);
        rmSync(base, { recursive: true, force: true });
        expect(upgraded('package m {\n    part def Interface;\n    part link : Interface;\n}\n').text).toContain('part link : Interface;');
    });

    it('imports the package a definition moved to, beside the one it was in', () => {
        const { text } = upgraded('package m {\n    private import memo_architecture_operational_activities::*;\n    action cut : ClinicalStep;\n}\n');
        expect(text).toContain('    private import memo_architecture_operational_activities::*;\n    private import memo_extension_clinical_levels::*;\n');
        rmSync(base, { recursive: true, force: true });
        expect(upgraded('package m {\n    private import memo::*;\n    action cut : ClinicalStep;\n}\n').changes.join('\n')).not.toContain('imports');
    });

    it('writes a relation keyword as the type it stands for, and keeps a keyword MEMO still has', () => {
        const { text } = upgraded(`package m {
    private import memo::*;
    #mitigates connection a connect x to y;
    #DerivesFromMetadata connect x to y;
    #derivesFrom connection b : DerivesFrom connect x to y;
    #CallsVersion connection c connect x to y;
}
`);
        expect(text).toContain('    connection a : Mitigates connect x to y;');
        expect(text).toContain('    connection : DerivesFrom connect x to y;');
        expect(text).toContain('    connection b : DerivesFrom connect x to y;');
        expect(text).toContain('    #CallsVersion connection c connect x to y;');
    });

    it('keeps the value of an attribute MEMO no longer gives a type, as the element\'s own', () => {
        const { text, changes } = upgraded(`package m {
    private import memo::*;
    part pump : LogicalComponent { attribute :>> partNumber = "P-1"; attribute :>> realizationStage = RealizationStageKind::conceptual; }
    part note : Risk { attribute :>> partNumber = "R-1"; }
    action cut : ScenarioStep { attribute :>> potentialHarm = "bleeding"; }
    action critical : CriticalTask { attribute :>> potentialHarm = "bleeding"; }
}
`);
        expect(text).toContain('part pump : LogicalComponent { attribute :>> partNumber = "P-1"; attribute realizationStage = "conceptual"; }');
        expect(text).toContain('part note : Risk { attribute partNumber = "R-1"; }');
        expect(text).toContain('action cut : ScenarioStep { attribute potentialHarm = "bleeding"; }');
        expect(text).toContain('action critical : CriticalTask { attribute :>> potentialHarm = "bleeding"; }');
        expect(changes.join('\n')).toContain('add the type CriticalTask');
    });

    it('drops the risk analysis extension, which the ontology holds now, from npm and Sysand', () => {
        const model = 'package m {\n    private import memo::*;\n    public import memo_extension_risk_analysis::*;\n}\n';
        const { root, text, changes } = upgraded(model, { '@memoarchitect/ontology': '^1.2.1', '@memoarchitect/extension-risk-analysis': '^1.2.1' });
        expect(text).toContain('public import memo_assurance_risk_extended::*;');
        expect(listed(root)).toEqual({ '@memoarchitect/ontology': '^2.0.0' });
        expect(changes.join('\n')).toContain('no longer lists @memoarchitect/extension-risk-analysis');
        rmSync(base, { recursive: true, force: true });
        const usage = (...entries: [string, string][]) => entries.map(([name, versionConstraint]) => ({ resource: `pkg:sysand/memoarchitect/memo-${name}`, versionConstraint }));
        const sysand = project({ [ENTRY]: model, '.project.json': JSON.stringify({ name: 'device', version: '0.1.0', usage: usage(['ontology', '^1.2.1'], ['extension-risk-analysis', '^1.2.1']) }) });
        applyPackageMigration(planPackageMigration(sysand, versionOf));
        expect(JSON.parse(readFileSync(join(sysand, '.project.json'), 'utf8')).usage).toEqual(usage(['ontology', '^2.0.0']));
    });

    it('lists the anatomy a model got through the clinical package, and moves the listed packages with it', () => {
        const root = project({
            [ENTRY]: 'package device {\n    private import memo::*;\n    public import memo_extension_clinical::*;\n    private import memo_extension_anatomy_fma::*;\n}\n',
            ...npm({ '@memoarchitect/ontology': '1.2.1', '@memoarchitect/extension-clinical': '^1.2.1', other: '1.0.0' }),
        });
        applyPackageMigration(planPackageMigration(root, versionOf));
        expect(listed(root)).toEqual({ '@memoarchitect/ontology': '2.0.0', '@memoarchitect/extension-clinical': '^2.0.0', '@memoarchitect/extension-anatomy': '2.0.2', other: '1.0.0' });
        expect(planPackageMigration(root, versionOf).changes).toEqual([]);
    });

    it('names the folders of the installed packages in syside.toml, once', () => {
        const editor = 'include = [\n    "model",\n    "node_modules/@memoarchitect/ontology/src"\n]\n';
        const files = { [ENTRY]: 'package device { private import memo::*; }\n', 'syside.toml': editor, ...npm({ '@memoarchitect/ontology': '2.0.0' }) };
        const before = project(files);
        expect(planPackageMigration(before, versionOf).changes).toEqual([]);
        rmSync(base, { recursive: true, force: true });
        const anatomy = '@memoarchitect/extension-anatomy-cardiovascular';
        const root = project({
            ...files, ...npm({ '@memoarchitect/ontology': '2.0.0', [anatomy]: '2.0.0' }), ...npmPackage(anatomy, '2.0.0'),
            ...npmPackage('@memoarchitect/core', '2.0.0'), ...npmPackage('@memoarchitect/risk', '2.0.0'),
        });
        applyPackageMigration(planPackageMigration(root, versionOf));
        const text = readFileSync(join(root, 'syside.toml'), 'utf8');
        for (const name of ['ontology', 'core', 'risk', 'extension-anatomy-cardiovascular']) expect(text).toContain(`    "node_modules/@memoarchitect/${name}/src",\n`);
        expect(text).not.toContain('memoarchitect/logical');
        expect(planPackageMigration(root, versionOf).changes).toEqual([]);
    });

    it('names in syside.toml the packages an added one brings in, when they are installed already', () => {
        const editor = 'include = [\n    "node_modules/@memoarchitect/ontology/src"\n]\n';
        const root = project({
            [ENTRY]: 'package device { private import memo::*; private import memo_extension_anatomy::*; }\n', 'syside.toml': editor, ...npm({ '@memoarchitect/ontology': '2.0.0' }),
            ...npmPackage('@memoarchitect/extension-anatomy', '2.0.0', { '@memoarchitect/extension-anatomy-urinary': '2.0.0' }),
            ...npmPackage('@memoarchitect/extension-anatomy-urinary', '2.0.0'),
        });
        applyPackageMigration(planPackageMigration(root, versionOf));
        expect(readFileSync(join(root, 'syside.toml'), 'utf8')).toContain('    "node_modules/@memoarchitect/extension-anatomy-urinary/src",\n');
        expect(planPackageMigration(root, versionOf).changes).toEqual([]);
    });

    it('names in syside.toml the packages it adds, before they are installed', () => {
        const editor = 'include = [\n    "model",\n    "node_modules/@memoarchitect/ontology/src"\n]\n';
        const root = project({
            [ENTRY]: 'package device { private import memo::*; private import memo_extension_anatomy::*; }\n', 'syside.toml': editor, ...npm({ '@memoarchitect/ontology': '2.0.0' }),
        });
        const plan = planPackageMigration(root, versionOf);
        expect(plan.added).toContain('@memoarchitect/extension-anatomy');
        applyPackageMigration(plan);
        const text = readFileSync(join(root, 'syside.toml'), 'utf8');
        for (const name of ['extension-anatomy', 'extension-anatomy-cardiovascular']) expect(text).toContain(`    "node_modules/@memoarchitect/${name}/src",\n`);
        expect(planPackageMigration(root, versionOf).changes).toEqual([]);
    });

    it('names AADL on a logical port that sets one of its attributes, once', () => {
        const file = 'model/ports.sysml';
        const model = [
            'package ports {',
            '    port def Video :> LogicalPort { attribute :>> Latency = 3; }',
            '    port def Image :> Video;',
            '    part camera : LogicalComponent {',
            '        out port hl7 : LogicalPort { attribute :>> Source_Name = "hl7"; }',
            '        in port feed : ~LogicalPort { attribute redefines Data_Rate; }',
            '        out port image : Image { attribute :>> Data_Rate; }',
            '        port plain : LogicalPort { out item reading; } // :>> Latency',
            '        port software : SoftwarePort { attribute :>> Latency; }',
            '    }',
            '}',
            '',
        ].join('\n');
        const root = project({
            [ENTRY]: 'package device { private import memo::*; private import ports::*; }\n', [file]: model,
            ...npm({ '@memoarchitect/ontology': '2.0.0' }),
        });
        const plan = planPackageMigration(root, versionOf);
        expect(plan.changes).toHaveLength(3);
        applyPackageMigration(plan);
        expect(readFileSync(join(root, file), 'utf8')).toBe(model
            .replace('Video :> LogicalPort {', 'Video :> LogicalPort, AADL::Feature {')
            .replace('hl7 : LogicalPort {', 'hl7 : LogicalPort, AADL::Feature {')
            .replace('feed : ~LogicalPort {', 'feed : ~LogicalPort, ~AADL::Feature {'));
        expect(planPackageMigration(root, versionOf).changes).toEqual([]);
    });

    it('leaves a project alone that lists the ontology and uses what it brings in', () => {
        const root = project({
            [ENTRY]: 'package device {\n    private import memo::*;\n    private import memo_extension_clinical::*;\n    private import memo_extension_anatomy::*;\n}\n',
            ...npm({ '@memoarchitect/ontology': '2.0.0', '@memoarchitect/extension-anatomy': '2.0.2' }),
        });
        expect(planPackageMigration(root, versionOf).changes).toEqual([]);
        // The warning of `memo validate` says the same of the packages a model reaches.
        const roots = discoverLibraryRoots(root);
        const reached = roots.map(r => r.packageName).filter(name => /-(clinical|anatomy|anatomy-base)$/.test(name));
        expect(reached).toHaveLength(3);
        expect(unlistedPackages(root, reached, roots)).toEqual([]);
        writeFileSync(join(root, 'package.json'), JSON.stringify({ name: 'device', dependencies: { '@memoarchitect/ontology': '2.0.0' } }));
        expect(unlistedPackages(root, reached, roots)).toEqual(['@memoarchitect/extension-anatomy']);
    });

    it('does not add the ontology to a project that uses some of its packages alone', () => {
        const root = project({
            [ENTRY]: 'package device {\n    private import memo_assurance_risk::*;\n}\n',
            ...npm({ '@memoarchitect/risk': '2.0.0' }),
        });
        expect(planPackageMigration(root, versionOf).added).toEqual([]);
    });
});

describe('the methodology\'s files, wherever it is installed', () => {
    it.each(['methodologies/default', 'node_modules/@memoarchitect/methodology-default', '.sysand/lib/memoarchitect-memo-methodology-default_1.2.0'])('are one layer in %s', folder => {
        const file = `/work/${folder}/src/core/memo_core.sysml`;
        expect(resolveLayerFromPath(file)).toBe('methodology');
        expect(resolveNamespaceFromPath(file)).toEqual(['methodology', 'core']);
    });
    it('and so are they in the repository', () => {
        const file = '/work/memo/src/methodology/definitions/memo_methodology_definitions.sysml';
        expect(resolveLayerFromPath(file)).toBe('methodology');
        expect(resolveNamespaceFromPath(file)).toEqual(['methodology', 'definitions']);
    });
    it('and the ontology\'s own core is not', () => expect(resolveLayerFromPath('/work/memo/src/foundation/core/elements/memo_elements.sysml')).toBe('core'));
});

// `src/` groups the files by package from 2.0, and a kind keeps the layer and the namespace it had.
describe('a file of the ontology, in the folder of its package', () => {
    it.each([
        ['src/architecture/logical/structure/memo_logical_structure.sysml', 'logical', ['architecture', 'logical', 'structure']],
        ['src/architecture/logical/viewpoints/catalog/memo_viewpoint_catalog_logical.sysml', 'viewpoints', ['viewpoints', 'catalog']],
        ['src/architecture/common/decisions/memo_decisions.sysml', 'decisions', ['architecture', 'decisions']],
        ['src/architecture/realization/middleware/ros/memo_ros.sysml', 'unknown', ['middleware', 'ros']],
        ['src/assurance/risk/memo_risk.sysml', 'safety_risk', ['assurance', 'risk']],
        ['src/assurance/traceability/quality_gates/memo_quality_gates.sysml', 'quality_gates', ['assurance', 'quality_gates']],
        ['src/architecture/logical/modeling_steps/memo_modeling_steps_logical.sysml', 'methodology', ['methodology', 'modeling_steps']],
        ['src/foundation/core/elements/memo_elements.sysml', 'core', ['core', 'elements']],
        ['src/foundation/standards/clauses/iso_14971.sysml', 'artifacts', ['artifacts', 'standards']],
        ['src/clinical/procedures/memo_clinical_procedures.sysml', 'unknown', ['procedures']],
        ['src/anatomy/digestive/fma/memo_extension_anatomy_digestive.sysml', 'unknown', ['fma']],
    ])('%s', (file, layer, namespace) => {
        for (const root of ['/work/memo', '/work/node_modules/@memoarchitect/x', '.sysand/lib/memoarchitect-memo-x_2.0.0']) {
            expect(resolveLayerFromPath(`${root}/${file}`)).toBe(layer);
            expect(resolveNamespaceFromPath(`${root}/${file}`)).toEqual(namespace);
        }
    });
    it('and a project\'s own folders are what they say', () => {
        expect(resolveNamespaceFromPath('/work/pump/src/clinical/pump.sysml')).toEqual(['clinical']);
        expect(resolveNamespaceFromPath('/work/pump/src/anatomy/heart/model.sysml')).toEqual(['anatomy', 'heart']);
    });
});

describe('a reference library', () => {
    const HEADER = '// memo:reference-library\n';
    const library = {
        'lib/fma.sysml': `${HEADER}package fma {\n    public import fma_organs::*;\n    public import fma_cells::*;\n}\n`,
        'lib/fma_organs.sysml': `${HEADER}package fma_organs {\n    private import fma::*;\n    part def <fma1> Organ;\n    part def <fma2> Stomach :> Organ {\n        part wall : Wall;\n        ref part near : Liver;\n    }\n    part def <fma3> Wall :> Organ;\n    part def <fma4> Liver :> Organ {\n        part lobe : Lobe;\n    }\n    part def <fma5> Lobe :> Organ;\n}\n`,
        'lib/fma_cells.sysml': `${HEADER}package fma_cells {\n    private import fma::*;\n    part def <fma6> Cell;\n}\n`,
    };
    it('loads what a model reaches, on the same lines, and leaves out the rest', () => {
        const root = project(library);
        const files = Object.keys(library).map(file => join(root, file));
        const { files: loaded, texts } = loadLibrary(files, [`package m { import fma::*; part s : Stomach; part 'a // b' : Stomach; // not the Lobe\n /* nor the fma_cells */ attribute t = "Lobe"; }`]);
        const organs = texts.get(files[1])!.split('\n');
        expect(organs[4]).toContain('Stomach');
        expect(organs[8]).toContain('Wall');
        // The liver is only near the stomach: it is named, and its lobe is not loaded.
        expect(organs[9].trim()).toBe('part def <fma4> Liver :> Organ;');
        expect(organs.join('\n')).not.toContain('Lobe');
        expect(loaded).not.toContain(files[2]);
        expect(texts.get(files[0])).not.toContain('fma_cells');
    });
    it('is a stand-in directory for a compiler that takes directories, named as the original in what it reports', () => {
        const root = project({ ...library, 'm.sysml': 'package m { import fma::*; part s : Stomach; }' });
        const { dirs, originals } = libraryDirectories([join(root, 'lib')], [join(root, 'm.sysml')], join(base, 'work'));
        expect(dirs[0]).not.toBe(join(root, 'lib'));
        expect(existsSync(join(dirs[0], 'fma_cells.sysml'))).toBe(false);
        expect(originalPath(join(dirs[0], 'fma_organs.sysml'), originals)).toBe(join(root, 'lib', 'fma_organs.sysml'));
    });
});
