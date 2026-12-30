// ─── Installed packages ──────────────────────────────────────────────────────
//
// Where the SysML packages a project depends on are, for the two package managers
// a project can use. Each is read the way it installs, and nothing is copied:
//
//   Sysand   `.sysand/env.toml`, written by `sysand sync`, lists every package
//            installed for the project, dependencies of dependencies included,
//            with the folder it is in (`.sysand/lib/<publisher>-<name>_<version>`).
//   npm      `node_modules`: the packages the project's package.json names, and
//            what those depend on, found from the package that needs them, as Node
//            finds them (pnpm keeps them out of the project's own node_modules).
//
// MEMO publishes the same packages in both, under each one's naming rule:
// `memoarchitect/memo-extension-anatomy` is `@memoarchitect/extension-anatomy`.
// The npm name is the one used here, so one package is one package.
// ─────────────────────────────────────────────────────────────────────────────

import { existsSync, readFileSync, readdirSync, realpathSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, join, resolve, sep } from 'node:path';
import { findSysmlFiles } from './sysml-files.js';

export const SCOPE = '@memoarchitect/';
const SYSAND_PUBLISHER = 'memoarchitect';

/**
 * The MEMO packages a project depends on beside the ontology, by the prefix of the SysML packages each one declares;
 * a longer prefix is before the one it starts with. The packages of the layers and disciplines are not here: a project
 * that lists the ontology has them (`ontologyPackages`).
 */
export const MEMO_PACKAGES: readonly { name: string; prefix: string }[] = [
    { name: `${SCOPE}methodology-default`, prefix: 'memo_methodology' },
    { name: `${SCOPE}extension-anatomy-base`, prefix: 'memo_extension_anatomy_vocabulary' },
    { name: `${SCOPE}extension-anatomy-base`, prefix: 'memo_extension_anatomy_presets' },
    { name: `${SCOPE}extension-anatomy-base`, prefix: 'memo_extension_anatomy_selector' },
    { name: `${SCOPE}extension-anatomy-body-regions`, prefix: 'memo_extension_anatomy_body_regions' },
    { name: `${SCOPE}extension-anatomy-cardiovascular`, prefix: 'memo_extension_anatomy_cardiovascular' },
    { name: `${SCOPE}extension-anatomy-digestive`, prefix: 'memo_extension_anatomy_digestive' },
    { name: `${SCOPE}extension-anatomy-endocrine`, prefix: 'memo_extension_anatomy_endocrine' },
    { name: `${SCOPE}extension-anatomy-general`, prefix: 'memo_extension_anatomy_general' },
    { name: `${SCOPE}extension-anatomy-integumentary`, prefix: 'memo_extension_anatomy_integumentary' },
    { name: `${SCOPE}extension-anatomy-musculoskeletal`, prefix: 'memo_extension_anatomy_musculoskeletal' },
    { name: `${SCOPE}extension-anatomy-nervous`, prefix: 'memo_extension_anatomy_nervous' },
    { name: `${SCOPE}extension-anatomy-reproductive`, prefix: 'memo_extension_anatomy_reproductive' },
    { name: `${SCOPE}extension-anatomy-respiratory`, prefix: 'memo_extension_anatomy_respiratory' },
    { name: `${SCOPE}extension-anatomy-urinary`, prefix: 'memo_extension_anatomy_urinary' },
    { name: `${SCOPE}extension-anatomy`, prefix: 'memo_extension_anatomy' },
    { name: `${SCOPE}extension-clinical`, prefix: 'memo_extension_clinical' },
    { name: `${SCOPE}extension-risk-analysis`, prefix: 'memo_extension_risk_analysis' },
];

/** The MEMO npm name of a Sysand package, and any other publisher's as `publisher/name`. */
export function npmNameOf(publisher: string | undefined, name: string): string {
    if (publisher === SYSAND_PUBLISHER && name.startsWith('memo-')) return SCOPE + name.slice('memo-'.length);
    return publisher ? `${publisher}/${name}` : name;
}

/** The `pkg:sysand` identifier of a MEMO package's npm name; nothing for a package MEMO does not publish. */
export function sysandResourceOf(npmName: string): string | undefined {
    return npmName.startsWith(SCOPE) ? `pkg:sysand/${SYSAND_PUBLISHER}/memo-${npmName.slice(SCOPE.length)}` : undefined;
}

export interface InstalledPackage {
    dir: string;
    /** Where its sources are, when that is not its descriptor's to say. */
    sysmlDir?: string;
    packageName: string;
    packageVersion?: string;
}

/** The project's folder and those above it, up to the repository's root. */
export function foldersUpFrom(projectRoot: string): string[] {
    const folders: string[] = [];
    for (let dir = resolve(projectRoot); ; dir = dirname(dir)) {
        folders.push(dir);
        if (existsSync(join(dir, '.git')) || dirname(dir) === dir) return folders;
    }
}

/**
 * An archive's sources as library folders. An archive may carry an upstream
 * library under `externals/<name>/` (the ontology's does, for AADL): that is a
 * library of its own, named as MEMO's manifest names it, so it is not read twice.
 */
export function archiveFolders(dir: string, packageName: string, packageVersion?: string): InstalledPackage[] {
    const externals = join(dir, 'externals');
    const src = join(dir, 'src');
    const files = findSysmlFiles(dir);
    const own = files.filter(file => !file.startsWith(externals));
    const inSrc = own.length > 0 && own.every(file => file.startsWith(src));
    if (files.length > own.length && !inSrc) return [{ dir, sysmlDir: dir, packageName, packageVersion }];
    return [
        { dir, sysmlDir: inSrc ? src : dir, packageName, packageVersion },
        ...(files.length > own.length ? readdirSync(externals) : []).map(name => ({
            dir: join(externals, name), sysmlDir: join(externals, name), packageName: name,
        })),
    ];
}

/** The packages Sysand installed for the project (`sysand sync`), from the nearest folder that has an environment. */
export function sysandPackages(projectRoot: string): InstalledPackage[] {
    for (const folder of foldersUpFrom(projectRoot)) {
        const environment = join(folder, '.sysand');
        const list = join(environment, 'env.toml');
        if (!existsSync(list)) continue;
        const packages: InstalledPackage[] = [];
        for (const block of readFileSync(list, 'utf8').split(/^\[\[project\]\]\s*$/m).slice(1)) {
            const text = (key: string) => {
                const quoted = new RegExp(`^${key}\\s*=\\s*("(?:[^"\\\\]|\\\\.)*"|'[^']*')\\s*$`, 'm').exec(block)?.[1];
                return quoted?.startsWith('"') ? JSON.parse(quoted) as string : quoted?.slice(1, -1);
            };
            const name = text('name');
            const path = text('path');
            if (!name || !path) continue;
            // An installed package's path is in the environment; an editable one's is in the workspace.
            const dir = [resolve(environment, path), resolve(folder, path)].find(candidate => existsSync(candidate));
            if (!dir || resolve(dir) === resolve(projectRoot)) continue;
            packages.push(...archiveFolders(realpathSync(dir), npmNameOf(text('publisher'), name), text('version')));
        }
        return packages;
    }
    return [];
}

function readPackageJson(dir: string): { name?: string; version?: string; dependencies?: Record<string, string>; devDependencies?: Record<string, string> } | undefined {
    try { return JSON.parse(readFileSync(join(dir, 'package.json'), 'utf8')); } catch { return undefined; }
}

/** The folder of an npm package as the package at `from` sees it. */
export function resolveNpmPackage(name: string, from: string): string | undefined {
    for (let dir = resolve(from); ; dir = dirname(dir)) {
        const candidate = join(dir, 'node_modules', ...name.split('/'));
        if (existsSync(join(candidate, 'package.json'))) return realpathSync(candidate);
        if (dirname(dir) === dir) return undefined;
    }
}

const isSysmlPackage = (dir: string): boolean =>
    ['memo.package.yaml', 'memo.package.yml', 'memo.manifest.yaml'].some(file => existsSync(join(dir, file)));

/**
 * The folders of the npm packages holding SysML that the project depends on: the
 * ones its package.json names, and theirs in turn. Only a package that holds
 * SysML is followed.
 */
export function npmPackageFolders(projectRoot: string): string[] {
    const found = new Set<string>();
    const follow = (dir: string, names: readonly string[]): void => {
        for (const name of names) {
            const folder = resolveNpmPackage(name, dir);
            if (!folder || found.has(folder) || !isSysmlPackage(folder)) continue;
            found.add(folder);
            follow(folder, Object.keys(readPackageJson(folder)?.dependencies ?? {}));
        }
    };
    const own = readPackageJson(projectRoot);
    if (own) follow(resolve(projectRoot), Object.keys({ ...own.dependencies, ...own.devDependencies }));
    return [...found];
}

/** An npm package's folder and those of the SysML packages it depends on, directly or through another; its own is first. */
export function withDependencies(dir: string): string[] {
    const found = new Set([dir]);
    for (const folder of found) {
        for (const name of Object.keys(readPackageJson(folder)?.dependencies ?? {})) {
            const dependency = resolveNpmPackage(name, folder);
            if (dependency && isSysmlPackage(dependency)) found.add(dependency);
        }
    }
    return [...found];
}

/** Found once: an installation does not change while it runs. */
let bundled: string[] | undefined;

/** The MEMO packages this installation of MEMO Tools carries, used for a project that installed none itself. */
export function bundledPackageFolders(): string[] {
    const require = createRequire(import.meta.url);
    return bundled ??= [...new Set([`${SCOPE}ontology`, ...MEMO_PACKAGES.map(({ name }) => name)].flatMap(name => {
        try { return withDependencies(dirname(realpathSync(require.resolve(`${name}/package.json`)))); } catch { return []; }
    }))];
}

/**
 * Read MEMO's packages from this installation, also in a project that lists other versions. MEMO Architect calls this:
 * its pages and documents build on the ontology it comes with. An environment variable, so the processes it starts do the same.
 */
export function useBundledPackages(): void {
    process.env.MEMO_BUNDLED_PACKAGES = '1';
}

/**
 * Whether a project's MEMO packages come from this installation. MEMO_ONTOLOGY_PATH is an explicit choice and wins. A
 * pinned worktree holds a release as it was, with the packages its lock file names.
 */
export function bundledPackagesFirst(projectRoot: string): boolean {
    return process.env.MEMO_BUNDLED_PACKAGES === '1' && !process.env.MEMO_ONTOLOGY_PATH
        && !resolve(projectRoot).split(sep).join('/').includes('/.memo/pinned/');
}

/** The packages the ontology brings in, by npm name: a project that lists the ontology has them. */
export function ontologyPackages(): Set<string> {
    try {
        const dir = dirname(realpathSync(createRequire(import.meta.url).resolve(`${SCOPE}ontology/package.json`)));
        return new Set(withDependencies(dir).slice(1).flatMap(folder => readPackageJson(folder)?.name ?? []));
    } catch { return new Set(); }
}

/** The version of each MEMO package this installation of MEMO Tools carries. */
export function bundledVersions(): Map<string, string> {
    return new Map(bundledPackageFolders().flatMap(folder => {
        const { name, version } = readPackageJson(folder) ?? {};
        return name && version ? [[name, version] as const] : [];
    }));
}

/** The MEMO package that declares a SysML package of this name. */
export function memoPackageOf(sysmlPackage: string): string | undefined {
    return MEMO_PACKAGES.find(({ prefix }) => sysmlPackage === prefix || sysmlPackage.startsWith(`${prefix}_`))?.name;
}

/** The names of the packages a project says it depends on, in either manager; undefined when it has no such file. */
export function declaredPackages(projectRoot: string, { development = true } = {}): Set<string> | undefined {
    const names = new Set<string>();
    let any = false;
    const npm = readPackageJson(projectRoot);
    if (npm) {
        any = true;
        for (const name of Object.keys({ ...npm.dependencies, ...development ? npm.devDependencies : {} })) names.add(name);
    }
    const sysand = join(projectRoot, '.project.json');
    if (existsSync(sysand)) {
        try {
            const { usage } = JSON.parse(readFileSync(sysand, 'utf8')) as { usage?: { resource?: string }[] };
            any = true;
            for (const { resource } of usage ?? []) {
                const found = /^pkg:sysand\/([^/]+)\/([^/@?#]+)/.exec(resource ?? '');
                if (found) names.add(npmNameOf(found[1], found[2]));
            }
        } catch { /* Sysand reports a file it cannot read */ }
    }
    return any ? names : undefined;
}
