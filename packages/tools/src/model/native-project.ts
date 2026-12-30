// ─── Native Project Resolution ────────────────────────────────────────────────
//
// What a project selects, decided entirely from SysML.
//
// Before the flip, `memo.config.yaml: methodology/extends/ontologies` and
// `memo.package.yaml: type/extends/usage` chose the model's content. They no
// longer do — nothing here reads them, and `settings-boundary.ts` rejects them
// if a project still carries them. Selection now comes from two native facts:
//
//   1. the project's own `.sysml` import graph, rooted at the entrypoint
//      `model/methodology/project.sysml`, and
//   2. the `ModelMethodBinding` that entrypoint declares, whose
//      `selectedMethodology` is a typed SysML reference.
//
// Application settings still say *where* a package's source sits on disk. That
// is a locator, not a selection: a package a settings file can point at but
// that no import reaches contributes nothing. If the two disagree — a manifest
// resolves a package the import graph never names, or an import names a package
// no locator can find — this module reports a resolution diagnostic rather than
// quietly preferring one.
//
// Design reference: sections 5.1, 5.3, 6.2, 9.
// ─────────────────────────────────────────────────────────────────────────────

import { existsSync, readFileSync, readdirSync, realpathSync, statSync } from 'node:fs';
import { dirname, extname, join, relative, resolve, sep } from 'node:path';
import { readPackageManifest } from './package-manifest.js';
import { satisfiesRange } from './version-range.js';
import { discoverMemoManifests, findMemoManifests, resolveManifestPath, type LoadedMemoManifest } from './manifest.js';
import { importKpar } from './kpar.js';
import {
    MEMO_PACKAGES, SCOPE, archiveFolders, bundledPackageFolders, bundledPackagesFirst, declaredPackages, foldersUpFrom, npmNameOf, npmPackageFolders, ontologyPackages,
    sysandPackages,
    type InstalledPackage,
} from './installed-packages.js';
import type { SemanticOrigin } from './source-provenance.js';

/**
 * Whether an import names a package MEMO is answerable for. The selected compiler resolves the SysML
 * standard library, the Domain Libraries and every other package it knows, and rejects one it does not, so
 * no list of them is kept here (one went stale each time the specification added a package). What this
 * resolution reports is a MEMO package (the ontology's and a project's are named `memo_…`) that the import
 * graph names and no source on disk declares.
 */
const isMemoPackage = (name: string): boolean => name.startsWith('memo_');

/** Conventional template value for the required project root descriptor. */
export const PROJECT_ENTRYPOINT = join('model', 'methodology', 'project.sysml');

/**
 * Resolve the project's required native entrypoint. `entrypoint` is a project locator:
 * it names the SysML file from which project identity and import scope start;
 * it does not contribute any model semantics itself.
 *
 * There is NO conventional fallback. A project without an `entrypoint` in its
 * `memo.package.yaml` is not a project, even if a file happens to sit at
 * `model/methodology/project.sysml` — that path is a scaffolding default, not a
 * location the resolver assumes. Callers must report the missing locator
 * rather than a missing file, because the file is usually there.
 */
export function projectEntrypoint(projectRoot: string): string | undefined {
    const root = resolve(projectRoot);
    const configured = readPackageManifest(root).manifest.entrypoint;
    if (!configured) return undefined;
    // A manifest may only point inside its own project. Keep a malformed path
    // visible to the caller as a missing entrypoint instead of escaping root.
    const candidate = resolve(root, configured);
    if (candidate !== root && !candidate.startsWith(root + sep)) return configured;
    return relative(root, candidate);
}

/** Where a resolvable SysML package's source lives. */
export interface LibraryRoot {
    /** Absolute package directory (the one carrying the descriptor). */
    dir: string;
    /** Absolute directory holding the package's .sysml sources. */
    sysmlDir: string;
    packageName: string;
    packageVersion?: string;
}

/** One SysML package the resolver found, and where it came from. */
export interface ResolvedPackage {
    /** Declared SysML package name, e.g. "memo_methodology_definitions". */
    qualifiedName: string;
    /** Files declaring it. A package may be split across files. */
    files: string[];
    /** The library root that supplied it, or undefined for project-owned source. */
    root?: LibraryRoot;
    origin: SemanticOrigin;
    /** Shortest import distance from the project entrypoint; project source is 0. */
    importDepth: number;
    /** Packages that import this one. */
    importedBy: string[];
}

/** The project's method binding, read from SysML. */
/**
 * The definitions a model's method binding is typed by. `ModelMethodBinding`
 * is the name; `ProjectMethodBinding` is its deprecated former spelling (a
 * specialization of it in the ontology), still read so an existing model binds,
 * and reported by `deprecated-binding-spelling`. Every place that recognizes a
 * binding asks this list, so the old spelling is named in one place.
 * Delete `ProjectMethodBinding` in 0.15.0.
 */
export const METHOD_BINDING_KINDS = ['ModelMethodBinding', 'ProjectMethodBinding'] as const;
/** The spellings of a binding that are deprecated: its old type and its old name attribute. */
export const DEPRECATED_BINDING_SPELLINGS = { kind: 'ProjectMethodBinding', name: 'projectName' } as const;

export function isMethodBindingKind(kind: string | undefined): boolean {
    return (METHOD_BINDING_KINDS as readonly string[]).includes(kind ?? '');
}

export interface NativeMethodBinding {
    /** Usage name, e.g. "uiScreenRegionsBinding". */
    usageName: string;
    /** `id` attribute, when authored. */
    bindingId?: string;
    /** `modelName`, or the deprecated `projectName` when that is what was written. */
    modelName?: string;
    /** The deprecated spellings this binding was written with (`ProjectMethodBinding`, `projectName`). */
    deprecatedSpellings?: string[];
    /** Name the `selectedMethodology` reference resolves to. */
    selectedMethodologyName?: string;
    scopeMode?: ScopeMode;
    rulePolicies: NativeRulePolicy[];
    sourceFile: string;
    /** The package declaring the binding: what it publicly imports adds to the selection. */
    packageQualifiedName?: string;
}

export type ScopeMode = 'allAvailable' | 'explicit';

/** A `RulePolicy` usage, read from SysML. */
export interface NativeRulePolicy {
    usageName: string;
    /** Type name of the referenced `constraint def`, from `ref :>> targetRule : X`. */
    targetRuleType?: string;
    /** The standard whose rules the policy selects: its name as written, qualified or not. */
    targetStandard?: string;
    /** A layer namespace: selects the rules whose subject kind sits in it. */
    targetCategory?: string;
    /** Optional layer name (e.g. `implementation`, `realization`): scopes `severityOverride` to findings in that layer. */
    targetLayer?: string;
    replacementRuleType?: string;
    disposition?: 'enabled' | 'disabled' | 'replaced';
    severityOverride?: 'error' | 'warning' | 'info';
    rationaleText?: string;
    authority?: string;
    approvalReference?: string;
    approvedBy?: string;
    approvedOn?: string;
    sourceFile: string;
}

/** A `MethodologyDefinition` usage, read from SysML. */
export interface NativeMethodology {
    usageName: string;
    methodologyId?: string;
    displayName?: string;
    version?: string;
    /** Name the `baseMethodology` reference resolves to, when there is one. */
    baseMethodologyName?: string;
    scopeMode?: ScopeMode;
    includedStandards: string[];
    includedArtifactKinds: string[];
    includedViewpoints: string[];
    rulePolicies: NativeRulePolicy[];
    sourceFile: string;
    /** The package declaring the methodology: what it publicly imports is the selection. */
    packageQualifiedName?: string;
}

export interface NativeDiagnostic {
    code:
        | 'no-entrypoint'
        | 'no-binding'
        | 'multiple-bindings'
        | 'unresolved-methodology'
        | 'unresolved-import'
        | 'unresolved-module'
        | 'entrypoint-not-compiled'
        | 'scope-mode-conflict'
        | 'settings-graph-mismatch'
        | 'invalid-kpar'
        | 'dependency-missing'
        | 'dependency-version'
        | 'deprecated-binding-spelling'
        | 'package-not-listed'
        | 'library-root-shadowed'
        | 'package-ontology-mismatch'
        | 'project-lists-other-versions';
    message: string;
    file?: string;
    /** `warning` for one that does not stop the model resolving (a deprecated spelling); absent means it may. */
    severity?: 'warning';
}

export interface NativeProjectResolution {
    projectRoot: string;
    entrypoint?: string;
    binding?: NativeMethodBinding;
    /** Methodologies visible anywhere in the resolved closure, by usage name. */
    methodologies: Map<string, NativeMethodology>;
    /** Packages reachable from the project entrypoint, by qualified name. */
    closure: Map<string, ResolvedPackage>;
    /** Library roots that actually contributed a package to the closure. */
    selectedRoots: LibraryRoot[];
    /** Roots a locator offered that no import reached. */
    unusedRoots: LibraryRoot[];
    /** The packages the project's manifest lists under `dependencies`. */
    dependencies: ResolvedDependency[];
    /**
     * File → the SysML package it declares, for every parsed file.
     *
     * Wider than `closure`, deliberately: a caller asking "which package owns
     * this rule?" needs an answer for every file that was loaded, and whether
     * that package is in scope is a separate question with its own answer.
     */
    filePackages: Map<string, string>;
    /**
     * Package → the packages it imports publicly, for every parsed package.
     * The selection a methodology makes is the public imports of the package
     * that declares it, followed transitively; see `publicImportClosure`.
     */
    publicImports: Map<string, ReadonlySet<string>>;
    diagnostics: NativeDiagnostic[];
}

// ─── Project root ─────────────────────────────────────────────────────────────

/**
 * Find the project root by walking up for a root descriptor whose explicit
 * `entrypoint` names an existing SysML root file.
 */
export function findProjectRoot(startDir: string): string | undefined {
    // A real path, so every caller that names files from the root names them as
    // a compiler does (see `canonicalPath`).
    let dir = canonicalPath(startDir);
    while (true) {
        const entrypoint = projectEntrypoint(dir);
        if (entrypoint && existsSync(join(dir, entrypoint))) return dir;
        const parent = dirname(dir);
        if (parent === dir) return undefined;
        dir = parent;
    }
}

/**
 * The real path of a directory, symbolic links resolved. A compiler names the
 * files it read by their real paths; a project reached through a symlink (macOS
 * `/tmp` and `/var`, a linked home) would otherwise never match them, and
 * resolve to nothing.
 */
export function canonicalPath(path: string): string {
    try {
        return realpathSync.native(resolve(path));
    } catch {
        return resolve(path);
    }
}

// ─── Library roots (locators only) ────────────────────────────────────────────

/**
 * Collect the library roots a project could resolve packages from.
 *
 * This is deliberately generous: it lists what is *available*, and the import
 * closure decides what is *selected*. A root listed here and never imported
 * contributes nothing to the model.
 */
export function discoverLibraryRoots(
    projectRoot: string,
    onShadowed?: (kept: LibraryRoot, ignored: LibraryRoot) => void,
    onUnusable?: (ontology: LibraryRoot, ignored: LibraryRoot) => void,
): LibraryRoot[] {
    const roots = new Map<string, LibraryRoot>();
    const sameFolder = (a: LibraryRoot, b: LibraryRoot) => canonicalPath(a.dir) === canonicalPath(b.dir);
    const place = (dir: string, root: LibraryRoot): void => {
        // A package name resolves to one root. Two copies of one package declare every package in it twice,
        // so the first found keeps the name. The ones passed over are reported, never merged. One folder
        // reached by two paths, as when an installation links to a checkout, is one copy, so there is
        // nothing to report.
        const kept = [...roots.values()].find(candidate => candidate.packageName === root.packageName);
        if (kept) { if (!sameFolder(kept, root)) onShadowed?.(kept, root); return; }
        roots.set(dir, root);
    };
    /** A package a package manager unpacked: its own name and version say what it is. */
    const addArchive = ({ dir, sysmlDir, packageName, packageVersion }: InstalledPackage): void => {
        const abs = canonicalPath(dir);
        if (!roots.has(abs)) place(abs, { dir: abs, sysmlDir: canonicalPath(sysmlDir ?? dir), packageName, packageVersion });
    };

    const add = (dir: string) => {
        // The real path: a package reached through a link, on its own folder or on one
        // above it, is reported by the compiler at the directory the link points to, and
        // the root must be known by that name for its files to be matched to it.
        const abs = canonicalPath(dir);
        if (roots.has(abs)) return;
        const { path, manifest } = readPackageManifest(abs);
        if (!path) return;
        const sysmlDir = manifest.sysmlDir ? resolve(abs, manifest.sysmlDir) : abs;
        if (!existsSync(sysmlDir)) return;
        const root: LibraryRoot = {
            dir: abs,
            sysmlDir,
            packageName: manifest.name ?? abs.split(sep).pop() ?? abs,
            packageVersion: manifest.version,
        };
        place(abs, root);
        // An upstream library the package carries, such as AADL, is a library of its own.
        for (const folder of archiveFolders(abs, root.packageName).slice(1)) addArchive(folder);
    };

    // Distribution manifests map a package name to a directory. They are an
    // application/distribution setting: they make a package available, they do
    // not select it.
    const addManifest = (found: LoadedMemoManifest): void => {
        for (const subpath of Object.values(found.manifest.packages ?? {})) {
            add(resolveManifestPath(found, subpath));
        }
        // Extensions are reusable ontology packages, so they are library roots
        // on the same terms as any other package: available, not selected.
        // They were reachable only as example directories before, which meant
        // a project could import an extension, resolve it under an external compiler, and
        // still have every extension type come back unregistered — no layer,
        // no supertype, no legality. Listing them here is what makes an
        // extension mean something to the tools and not just to the compiler.
        for (const subpath of Object.values(found.manifest.extensions ?? {})) {
            add(resolveManifestPath(found, subpath));
        }
        // External upstream libraries (e.g. sysmlv2-aadl) keep their upstream layout with no
        // MEMO package descriptor, so register their resolved source folder directly.
        for (const [name, subpath] of Object.entries(found.manifest.externals ?? {})) {
            const abs = canonicalPath(resolveManifestPath(found, subpath));
            if (!existsSync(abs) || roots.has(abs)) continue;
            place(abs, { dir: abs, sysmlDir: abs, packageName: name });
        }
    };

    // In MEMO Architect, MEMO's own packages all come from the installation, so they are found first and are one set.
    // The project's other packages, such as an extension of its own, follow as always.
    if (bundledPackagesFirst(projectRoot)) {
        const folders = bundledPackageFolders();
        for (const found of discoverMemoManifests(folders)) addManifest(found);
        for (const folder of folders) add(folder);
    }

    // What the project asked Sysand for comes first: it was added to this project by name, and a MEMO
    // installation carries the same packages for every project. Only an explicit override is nearer.
    const fromSysand = () => { for (const installed of sysandPackages(projectRoot)) addArchive(installed); };
    if (!process.env.MEMO_ONTOLOGY_PATH) fromSysand();

    for (const found of [...findMemoManifests(projectRoot), ...discoverMemoManifests([projectRoot])]) addManifest(found);

    if (process.env.MEMO_ONTOLOGY_PATH) fromSysand();

    // Imported KPARs are immutable, restart-scoped library roots.  Their cache
    // is intentionally not part of the project source walk; only an explicit
    // SysML import can select content from one of these roots.
    const kparCache = join(resolve(projectRoot), '.memo', 'libraries', 'kpar', 'cache');
    if (existsSync(kparCache)) {
        try {
            for (const entry of readdirSync(kparCache, { withFileTypes: true })) {
                if (!entry.isDirectory()) continue;
                const dir = join(kparCache, entry.name);
                // KPARs that use a SysAnd descriptor instead of a MEMO package
                // descriptor are still searchable at their extraction root.
                const { path, manifest } = readPackageManifest(dir);
                if (path && manifest.sysmlDir) {
                    const sysmlDir = resolve(dir, manifest.sysmlDir);
                    if (existsSync(sysmlDir)) place(dir, { dir, sysmlDir, packageName: manifest.name ?? entry.name, packageVersion: manifest.version });
                    continue;
                }
                let described: { name?: string; publisher?: string; version?: string } = {};
                try { described = JSON.parse(readFileSync(join(dir, '.project.json'), 'utf8')); } catch { /* named by its folder */ }
                const name = described.name ? npmNameOf(described.publisher, described.name) : manifest.name ?? entry.name;
                for (const folder of archiveFolders(dir, name, described.version ?? manifest.version)) addArchive(folder);
            }
        } catch { /* unavailable cache is simply an empty library source */ }
    }

    for (const folder of npmPackageFolders(projectRoot)) add(folder);
    for (const dir of foldersUpFrom(projectRoot)) {
        for (const container of ['node_modules/@memoarchitect', 'packages', 'memo_packages']) {
            const base = join(dir, container);
            if (!existsSync(base)) continue;
            try {
                for (const entry of readdirSync(base, { withFileTypes: true })) {
                    if (entry.isDirectory() || entry.isSymbolicLink()) add(join(base, entry.name));
                }
            } catch { /* unreadable container */ }
        }
    }
    // Last, the copies MEMO Tools carries: a project that installed none of its own still compiles, and
    // `finishResolution` says which packages it uses and does not list.
    for (const folder of bundledPackageFolders()) add(folder);

    // Before 1.3 the ontology was one package. A project that keeps such a version has its layers and disciplines in
    // it, so the ones that came with MEMO Tools would declare them again: they are one set, and the project's is
    // used. What is built on them, as clinical 1.3 is, does not go with that ontology either.
    const ontology = [...roots.values()].find(root => root.packageName === `${SCOPE}ontology`);
    // Sysand has its package file beside its sources. npm has it above its descriptor: `packages/ontology/`, or `ontology/` before 1.3.
    const needs = ontology && [ontology.dir, dirname(ontology.dir), dirname(dirname(ontology.dir))].map(dir => declaredPackages(dir, { development: false })).find(Boolean);
    if (!ontology || !needs) return [...roots.values()];
    const parts = new Set([...ontologyPackages()].filter(name => !name.startsWith(`${SCOPE}extension-`)));
    if (needs.has(`${SCOPE}core`)) {
        // The other way round, clinical 1.2 has none of the rules that the ontology passed on to it.
        for (const root of roots.values()) {
            if (root.packageName !== `${SCOPE}extension-clinical`) continue;
            const built = declaredPackages(root.dir, { development: false });
            if (built && ![...built].some(name => parts.has(name))) onUnusable?.(ontology, root);
        }
        return [...roots.values()];
    }
    return [...roots.values()].filter(root => {
        if (parts.has(root.packageName)) return false;
        // The anatomy reads only names of `core` that the ontology always had, so it goes with both.
        const builtOnParts = root.packageName.startsWith(`${SCOPE}extension-`)
            && [...declaredPackages(root.dir, { development: false }) ?? []].some(name => parts.has(name) && name !== `${SCOPE}core`);
        if (builtOnParts) onUnusable?.(ontology, root);
        return !builtOnParts;
    });
}

const MEMO_PACKAGE_NAMES: ReadonlySet<string> = new Set(MEMO_PACKAGES.map(({ name }) => name));

/** Whether a package depends on another, by what its npm or Sysand descriptor says, directly or through a third. */
function dependsOn(root: LibraryRoot, name: string, roots: readonly LibraryRoot[], seen = new Set<string>()): boolean {
    if (seen.has(root.packageName)) return false;
    seen.add(root.packageName);
    // What a package needs only for its own development is not installed with it.
    const direct = declaredPackages(root.dir, { development: false });
    if (!direct) return false;
    return direct.has(name) || roots.some(r => direct.has(r.packageName) && dependsOn(r, name, roots, seen));
}

/** The MEMO packages among `used` that the project neither lists nor gets with one it lists. */
export function unlistedPackages(projectRoot: string, used: readonly string[], roots: readonly LibraryRoot[]): string[] {
    const declared = declaredPackages(projectRoot);
    if (!declared) return [];
    const broughtIn = declared.has('@memoarchitect/ontology') ? ontologyPackages() : new Set<string>();
    return used.filter(name => MEMO_PACKAGE_NAMES.has(name) && !declared.has(name) && !broughtIn.has(name)
        && !roots.some(r => declared.has(r.packageName) && dependsOn(r, name, roots)));
}

// ─── Import closure ───────────────────────────────────────────────────────────

export interface PackageIndexEntry {
    qualifiedName: string;
    files: Set<string>;
    /** Every package it imports from, at any visibility: what the closure walks. */
    imports: Set<string>;
    /**
     * The packages it imports PUBLICLY, a subset of `imports`. An `Import`
     * carries a visibility (SysML-textual-bnf.kebnf:149-153, `visibility =
     * VisibilityIndicator`), and only a public one makes the imported members
     * visible to whoever imports this package in turn (KerML
     * `Namespace::visibleMemberships`). It is therefore what a package passes
     * on: the selection a methodology's or a project's package states.
     */
    publicImports: Set<string>;
    root?: LibraryRoot;
}

function collectSysmlFiles(dir: string, out: string[] = []): string[] {
    if (dir.endsWith('.sysml') && statSync(dir, { throwIfNoEntry: false })?.isFile()) return [dir];
    let entries: string[] = [];
    try { entries = readdirSync(dir); } catch { return out; }
    for (const name of entries) {
        if (name === 'node_modules' || name === '.git' || name === '.venv' || name === 'output' || name === '.sysand') continue;
        const full = join(dir, name);
        let st;
        try { st = statSync(full); } catch { continue; }
        if (st.isDirectory()) collectSysmlFiles(full, out);
        else if (name.endsWith('.sysml')) out.push(full);
    }
    return out;
}

/**
 * Classify a resolved package's authority.
 *
 * Origin comes from the resolved root a file sits under, never from what the
 * file declares — `action def LocalCalibration` is project content in the
 * workspace and methodology content inside a resolved methodology package.
 * Before the flip this read `type:` out of the package manifest; that field is
 * gone, so a reusable root is classified by whether it supplies a methodology.
 */
function originFor(
    root: LibraryRoot | undefined, suppliesMethodology: boolean, dependencyDirs: ReadonlySet<string> = new Set(),
): SemanticOrigin {
    if (!root) return 'project';
    if (suppliesMethodology) return 'methodology';
    // A root the project's `dependencies` name is a model it builds on, not the
    // ontology: the consumer says which packages are models, and the import
    // closure still decides which of their packages are used.
    if (dependencyDirs.has(root.dir)) return 'dependency';
    return 'ontology';
}

/** A package the project's manifest lists under `dependencies`, and what it was found as. */
export interface ResolvedDependency {
    name: string;
    /** The range the project accepts. */
    range: string;
    /** The root it was found at; absent when nothing offered it. */
    root?: LibraryRoot;
}

/**
 * Match each `dependencies` entry to a library root by name (a scoped name also
 * matches its bare form, the way `memo install` stores a directory), and say
 * which are missing or at a version the range does not accept.
 */
export function resolveDependencies(
    projectRoot: string, libraryRoots: readonly LibraryRoot[], diagnostics: NativeDiagnostic[],
): ResolvedDependency[] {
    const declared = readPackageManifest(projectRoot).manifest.dependencies ?? {};
    const bare = (name: string) => name.replace(/^@[^/]+\//, '');
    const out: ResolvedDependency[] = [];
    for (const [name, range] of Object.entries(declared)) {
        const root = libraryRoots.find(r => r.packageName === name)
            ?? libraryRoots.find(r => bare(r.packageName) === bare(name));
        out.push({ name, range, root });
        if (!root) {
            diagnostics.push({
                code: 'dependency-missing',
                message: `The dependency "${name}" (${range}) is listed in memo.package.yaml but no package of that name was found. `
                    + 'Install it with npm or Sysand, or with the `install` command.',
            });
        } else if (!satisfiesRange(root.packageVersion, range)) {
            diagnostics.push({
                code: 'dependency-version',
                message: `The dependency "${name}" asks for ${range} and ${root.dir} is ${root.packageVersion ?? 'unversioned'}.`,
            });
        }
    }
    return out;
}

// ─── Resolution ───────────────────────────────────────────────────────────────

/**
 * Resolve a project from its native SysML alone.
 *
 * The closure walk starts at the entrypoint's package and follows imports.
 * Anything it does not reach is not part of the model, however many manifests
 * point at it.
 */
/**
 * What resolution finds on disk before reading any SysML: the entrypoint, the
 * project's source files and every library root a locator offers, each file
 * with the root it sits under.
 */
export interface ProjectSources {
    projectRoot: string;
    entrypointPath?: string;
    entrypoint?: string;
    libraryRoots: LibraryRoot[];
    projectFiles: string[];
    libraryFiles: string[];
    fileToRoot: Map<string, LibraryRoot | undefined>;
    diagnostics: NativeDiagnostic[];
}

/** Find a project's sources: no SysML is read. */
export function discoverProjectSources(projectRoot: string): ProjectSources {
    const diagnostics: NativeDiagnostic[] = [];
    const root = canonicalPath(projectRoot);
    const entrypointPath = projectEntrypoint(root);
    const entrypoint = entrypointPath ? resolve(root, entrypointPath) : undefined;
    const includes = readPackageManifest(root).manifest.include ?? [];

    // `include` accepts SysML source roots and interoperable KPAR archives.
    // Archive import is intentionally local and content-addressed: it copies
    // the archive into .memo, validates its ZIP boundaries, and extracts it
    // once. The import graph below still decides whether any package in it is
    // selected.
    for (const include of includes) {
        const path = resolve(root, include);
        if (extname(path).toLowerCase() !== '.kpar') continue;
        try {
            importKpar(root, path);
        } catch (error) {
            diagnostics.push({
                code: 'invalid-kpar',
                message: `Could not import KPAR ${include}: ${error instanceof Error ? error.message : String(error)}`,
                file: path,
            });
        }
    }

    const ours = new Set([`${SCOPE}ontology`, ...MEMO_PACKAGE_NAMES, ...ontologyPackages()]);
    const shadowed: { kept: LibraryRoot; ignored: LibraryRoot }[] = [];
    // Two copies at one version are the same package, so which is read makes no difference.
    const libraryRoots = discoverLibraryRoots(root, (kept, ignored) => {
        // The template of a new project has no name yet, and the AADL library goes with its ontology, which is compared.
        if (kept.packageName.includes('{{') || kept.packageName === 'sysmlv2-aadl') return;
        if (!kept.packageVersion || kept.packageVersion !== ignored.packageVersion) shadowed.push({ kept, ignored });
    }, (ontology, ignored) => {
        // One the project does not list came with MEMO Tools, and the project does without it.
        if (!declaredPackages(root)?.has(ignored.packageName)) return;
        diagnostics.push({
            code: 'package-ontology-mismatch',
            message: `${ignored.packageName} ${ignored.packageVersion ?? ''} cannot be used with ${ontology.packageName} ${ontology.packageVersion ?? ''}: `
                + 'from 1.3 the ontology is made of several packages, so both must be from before that or both from after it. Run `memo upgrade`, or give both the same version in the project\'s dependencies.',
        });
    });
    // A package left out is not used from any place, so it is not reported as found in two.
    for (let i = shadowed.length - 1; i >= 0; i--) if (!libraryRoots.includes(shadowed[i].kept)) shadowed.splice(i, 1);
    if (bundledPackagesFirst(root)) {
        const listed = declaredPackages(root);
        const others = shadowed.filter(({ kept }) => listed?.has(kept.packageName) && ours.has(kept.packageName));
        if (others.length > 0) {
            const bare = (name: string): string => name.replace(SCOPE, '');
            const versions = new Set(others.map(({ kept, ignored }) => `${bare(kept.packageName)} ${ignored.packageVersion ?? 'without a version'}`));
            const own = libraryRoots.find(({ packageName }) => packageName === `${SCOPE}ontology`);
            diagnostics.push({
                code: 'project-lists-other-versions',
                severity: 'warning',
                message: `MEMO Architect reads this project with the MEMO packages it comes with${own ? `, ontology ${own.packageVersion}` : ''}. The project lists other versions: ${[...versions].join(', ')}. Run \`memo upgrade --sync-only\` to move the project to the versions in use.`,
            });
        }
        // The others came with a package of the project, and none of them is read.
        for (let i = shadowed.length - 1; i >= 0; i--) if (ours.has(shadowed[i].kept.packageName)) shadowed.splice(i, 1);
    }
    if (shadowed.length > 0) {
        const version = (r: LibraryRoot) => r.packageVersion ?? 'no version';
        const names = shadowed.map(s => `${s.kept.packageName} (${version(s.kept)}, not ${version(s.ignored)})`);
        diagnostics.push({
            code: 'library-root-shadowed',
            severity: 'warning',
            message: `${names.length} package(s) were found in two places and the first is used: ${names.slice(0, 3).join(', ')}${names.length > 3 ? ', …' : ''}. `
                + `Using ${dirname(shadowed[0].kept.dir)}, not ${dirname(shadowed[0].ignored.dir)}. The order is MEMO_ONTOLOGY_PATH, then what Sysand installed for the project, then the nearest repository, then the installation; `
                + 'two copies would declare every package twice.',
        });
    }
    const fileToRoot = new Map<string, LibraryRoot | undefined>();

    // Match the `include` source-root contract exactly: only explicitly included
    // directories are project model source. Includes may name a sibling OTS
    // repository; imports, rather than physical location, decide scope.
    const projectFiles = [...new Set(includes.filter(include => extname(include).toLowerCase() !== '.kpar').flatMap(include => {
        const sourceRoot = resolve(root, include);
        return collectSysmlFiles(sourceRoot);
    }))].filter(f => !libraryRoots.some(r => f === r.sysmlDir || f.startsWith(r.sysmlDir + sep)));
    for (const f of projectFiles) fileToRoot.set(f, undefined);

    const libraryFiles: string[] = [];
    for (const lib of libraryRoots) {
        for (const f of collectSysmlFiles(lib.sysmlDir)) {
            if (fileToRoot.has(f)) continue;
            fileToRoot.set(f, lib);
            libraryFiles.push(f);
        }
    }

    return { projectRoot: root, entrypointPath, entrypoint, libraryRoots, projectFiles, libraryFiles, fileToRoot, diagnostics };
}

/**
 * Every file the project itself authors: its `include` sources and the library
 * roots that sit inside it (its own methodology, say), never a file under the
 * project directory that `include` leaves out, nor an installed library.
 */
export function ownProjectFiles(projectRoot: string): string[] {
    const sources = discoverProjectSources(projectRoot);
    const inside = sources.projectRoot + sep;
    return [...sources.projectFiles, ...sources.libraryFiles.filter(file => file.startsWith(inside))];
}

/**
 * Close a project's resolution over its package index and native usages,
 * however they were read: the import closure from the entrypoint, the library
 * roots it selects, and the method binding.
 */
export function finishResolution(
    sources: ProjectSources,
    index: Map<string, PackageIndexEntry>,
    bindings: NativeMethodBinding[],
    methodologyList: NativeMethodology[],
): NativeProjectResolution {
    const { projectRoot: root, entrypointPath, entrypoint, libraryRoots } = sources;
    const diagnostics = [...sources.diagnostics];

    if (!entrypoint || !existsSync(entrypoint)) {
        diagnostics.push({
            code: 'no-entrypoint',
            message:
                `No native entrypoint configured in memo.package.yaml${entrypointPath ? ` at ${entrypointPath}` : ''}. `
                + 'A MEMO project declares its identity and method binding in its configured SysML root file.',
            file: entrypoint,
        });
    }

    const filePackages = new Map<string, string>();
    const publicImports = new Map<string, ReadonlySet<string>>();
    for (const entry of index.values()) {
        for (const file of entry.files) filePackages.set(file, entry.qualifiedName);
        publicImports.set(entry.qualifiedName, entry.publicImports);
    }

    // The entrypoint, not every source file on disk, starts the closure. This
    // keeps an unimported source area out of explicit scope and makes the same
    // SysML file authoritative for Architect and the command-line tools.
    const closure = new Map<string, ResolvedPackage>();
    const queue: Array<{ name: string; depth: number; via?: string }> = [];
    for (const entry of index.values()) {
        if (entrypoint && entry.files.has(entrypoint)) queue.push({ name: entry.qualifiedName, depth: 0 });
    }
    if (entrypoint && existsSync(entrypoint) && queue.length === 0) {
        // The entrypoint is on disk and nothing that was compiled declares it, so
        // the project resolves to nothing. Said, not left as an empty model.
        diagnostics.push({
            code: 'entrypoint-not-compiled',
            message:
                `No compiled document declares the entrypoint ${entrypoint}, so nothing of the project could be resolved. `
                + 'A project reached through a symbolic link is the usual cause: open it by its real path.',
            file: entrypoint,
        });
    }

    const dependencies = resolveDependencies(root, libraryRoots, diagnostics);
    const dependencyDirs = new Set(dependencies.flatMap(d => d.root ? [d.root.dir] : []));

    const methodologyPackages = new Set<string>();
    const methodologies = new Map<string, NativeMethodology>();
    for (const meth of methodologyList) {
        methodologies.set(meth.usageName, meth);
        if (meth.packageQualifiedName) methodologyPackages.add(meth.packageQualifiedName);
    }

    while (queue.length > 0) {
        const { name, depth, via } = queue.shift()!;
        const entry = index.get(name);
        if (!entry) {
            if (via && isMemoPackage(name)) {
                diagnostics.push({
                    code: 'unresolved-import',
                    message:
                        `Package "${name}" is imported by "${via}" but no resolved source declares it. `
                        + `A locator can only say where a package lives; it cannot supply one the import graph names and disk does not have.`,
                });
            }
            continue;
        }
        const existing = closure.get(name);
        if (existing) {
            existing.importDepth = Math.min(existing.importDepth, depth);
            if (via && !existing.importedBy.includes(via)) existing.importedBy.push(via);
            continue;
        }
        closure.set(name, {
            qualifiedName: name,
            files: [...entry.files],
            root: entry.root,
            origin: originFor(entry.root, methodologyPackages.has(name), dependencyDirs),
            importDepth: depth,
            importedBy: via ? [via] : [],
        });
        for (const imported of entry.imports) {
            queue.push({ name: imported, depth: depth + 1, via: name });
        }
    }

    const usedRootDirs = new Set(
        [...closure.values()].map(p => p.root?.dir).filter((d): d is string => Boolean(d)),
    );
    const selectedRoots = libraryRoots.filter(r => usedRootDirs.has(r.dir));
    const unusedRoots = libraryRoots.filter(r => !usedRootDirs.has(r.dir));

    // A MEMO package the model imports and the project does not list is found only because this installation
    // carries a copy, so its version is whatever is installed, and another tool does not find it at all.
    const missing = unlistedPackages(root, selectedRoots.map(r => r.packageName), libraryRoots);
    if (missing.length > 0) {
        diagnostics.push({
            code: 'package-not-listed',
            severity: 'warning',
            message: `The model imports from ${missing.join(' and ')}, which the project does not list as a dependency. `
                + 'Run `memo migrate-packages` to add it.',
        });
    }

    // ── The binding ──────────────────────────────────────────────────────────
    const projectBindings = bindings.filter(b => b.sourceFile === entrypoint);
    let binding: NativeMethodBinding | undefined;
    if (projectBindings.length === 0) {
        if (entrypoint && existsSync(entrypoint)) {
            diagnostics.push({
                code: 'no-binding',
                message:
                    `No ModelMethodBinding found in ${entrypointPath}. It must declare one; `
                    + `it is what selects the model's methodology.`,
                file: entrypoint,
            });
        }
    } else if (projectBindings.length > 1) {
        diagnostics.push({
            code: 'multiple-bindings',
            message:
                `${projectBindings.length} ModelMethodBinding usages found (`
                + projectBindings.map(b => `${b.usageName} in ${relative(root, b.sourceFile)}`).join(', ')
                + `). A model binds exactly one methodology; which one applied would otherwise depend on load order.`,
        });
        binding = projectBindings[0];
    } else {
        binding = projectBindings[0];
    }

    if (binding?.deprecatedSpellings?.length) {
        diagnostics.push({
            code: 'deprecated-binding-spelling',
            severity: 'warning',
            message:
                `${binding.usageName} is written with ${binding.deprecatedSpellings.map(s => `\`${s}\``).join(' and ')}, `
                + 'which still work and are deleted in 0.15.0. Write `ModelMethodBinding` and `modelName` instead.',
            file: binding.sourceFile,
        });
    }

    if (binding) {
        if (!binding.selectedMethodologyName) {
            diagnostics.push({
                code: 'unresolved-methodology',
                message: `${binding.usageName} declares no selectedMethodology reference.`,
                file: binding.sourceFile,
            });
        } else if (!methodologies.has(binding.selectedMethodologyName)) {
            diagnostics.push({
                code: 'unresolved-methodology',
                message:
                    `${binding.usageName} selects methodology "${binding.selectedMethodologyName}", which no `
                    + `resolved package declares. Import the package that defines it.`,
                file: binding.sourceFile,
            });
        }
        const imported = binding.packageQualifiedName
            ? [...(publicImports.get(binding.packageQualifiedName) ?? [])] : [];
        if (binding.scopeMode === 'allAvailable' && imported.length > 0) {
            diagnostics.push({
                code: 'scope-mode-conflict',
                message:
                    `${binding.usageName} sets scopeMode = allAvailable, and its package also publicly imports `
                    + `${imported.join(', ')} to add to the selection. `
                    + `Under allAvailable everything resolved is selected, so the binding states its scope twice.`,
                file: binding.sourceFile,
            });
        }
    }

    return {
        projectRoot: root,
        entrypoint: entrypoint && existsSync(entrypoint) ? entrypoint : undefined,
        binding,
        methodologies,
        closure,
        selectedRoots,
        unusedRoots,
        dependencies,
        filePackages,
        publicImports,
        diagnostics,
    };
}
