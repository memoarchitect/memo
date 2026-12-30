// ─── Moving a project to the current MEMO version ────────────────────────────
//
// Every MEMO version that needs a change in a project brings a script for it: `migrations/<version>.ts`. This runs
// all of them, oldest first, on the project's text. Each one finds what it has to change by what is in the project,
// not by a recorded version, so a project that skipped versions gets the changes of all of them, and one that
// needs nothing gets nothing. Then the MEMO packages the model imports are listed as dependencies, in the
// package.json or in Sysand's .project.json, whichever the project has.
//
// A copy of a MEMO package in `memo_packages/` is not read any more once the package is installed, so it is named as
// one the person can delete: it may hold changes of theirs. A package the project wrote itself is left as it is.
//
// Nothing else in a file changes.
// ─────────────────────────────────────────────────────────────────────────────

import { existsSync, readFileSync, readdirSync, rmSync, rmdirSync, statSync, writeFileSync } from 'node:fs';
import { basename, join, relative } from 'node:path';
import { MEMO_PACKAGES, declaredPackages, memoPackageOf, npmPackageFolders, ontologyPackages, resolveNpmPackage, sysandResourceOf, withDependencies } from './installed-packages.js';
import { MIGRATIONS } from '../migrations/index.js';
import { codeOf } from './sysml-code.js';
import { discoverProjectSources } from './native-project.js';
import { readPackageManifest } from './package-manifest.js';

const ONTOLOGY = '@memoarchitect/ontology';
const TOOLS = '@memoarchitect/tools';
const ANATOMY = '@memoarchitect/extension-anatomy';
/** Packages MEMO no longer publishes: what they held is in a package of the ontology. */
const RETIRED = ['@memoarchitect/extension-risk-analysis'];

export interface PackageMigration {
    projectRoot: string;
    /** Changed files with their new text, by absolute path. */
    files: Map<string, string>;
    /** Generated anatomy the project no longer needs. */
    folders: string[];
    /** Copies of MEMO's packages in the project that its dependencies replace: named, never deleted. */
    copies: string[];
    /** The MEMO packages added to the project's dependencies. */
    added: string[];
    /** What to run for the package manager to install them. */
    install?: string;
    /** One line per change, for the person. */
    changes: string[];
    /** The MEMO versions whose scripts changed something. */
    versions: string[];
}

/** Copies of the packages MEMO publishes, by the name each descriptor gives; `example-` is the clinical extension's name in 1.1. */
function copiesOfMemoPackages(projectRoot: string): { folder: string; name: string }[] {
    const container = join(projectRoot, 'memo_packages');
    if (!existsSync(container)) return [];
    const published = new Set([ONTOLOGY, ...MEMO_PACKAGES.map(({ name }) => name)]);
    return readdirSync(container).map(entry => join(container, entry)).filter(folder => statSync(folder).isDirectory()).flatMap(folder => {
        const name = readPackageManifest(folder).manifest.name?.replace('/example-extension-', '/extension-');
        return name && published.has(name) ? [{ folder, name }] : [];
    });
}

/** A dependency's version raised to the current one, in the way it was written; nothing when it needs no change. */
function raised(written: string | undefined, current: string, always: boolean): string | undefined {
    const parts = /^([\^~]?)(\d+)\.\d+\.\d+\S*$/.exec(written ?? '');
    if (!parts) return undefined;
    const next = parts[1] + current;
    return next !== written && (always || Number(parts[2]) < Number(current.split('.')[0])) ? next : undefined;
}

/**
 * A `syside.toml` that names the ontology's folder, with the folders of the other packages the project uses. A package
 * that is `added` now is installed after this, with the ones it brings in.
 */
function withPackageFolders(projectRoot: string, text: string, added: readonly string[]): string {
    return text.replace(/^([ \t]*)(["'])((?:\.\/)?node_modules\/)@memoarchitect\/ontology\/src\/?\2,?[^\n]*$/m, (line, indent: string, quote: string, modules: string) => {
        const brought = added.flatMap(name => { const folder = resolveNpmPackage(name, projectRoot); return folder ? withDependencies(folder) : []; });
        const installed = [...npmPackageFolders(projectRoot), ...brought].flatMap(folder => /@memoarchitect[\\/][^\\/]+$/.exec(folder)?.[0].replace('\\', '/') ?? []);
        const coming = added.filter(name => !resolveNpmPackage(name, projectRoot))
            .flatMap(name => [name, ...(name === ANATOMY ? MEMO_PACKAGES.map(memo => memo.name).filter(part => part.startsWith(`${ANATOMY}-`)) : [])]);
        const missing = [...new Set([...ontologyPackages(), ...installed, ...added, ...coming])].flatMap(name => ['src', 'externals'].map(folder => ({ name, folder })))
            .filter(({ name, folder }) => (existsSync(join(projectRoot, 'node_modules', name, folder)) || (folder === 'src' && coming.includes(name)))
                && !text.includes(`node_modules/${name}/${folder}`));
        if (missing.length === 0) return line;
        const first = /["'],/.test(line) ? line : line.replace(/(["'])(\s*(?:#.*)?)$/, '$1,$2');
        return [first, ...missing.map(({ name, folder }) => `${indent}${quote}${modules}${name}/${folder}${quote},`)].join('\n');
    });
}

/**
 * What a project has to change to use the current packages. `versionOf` gives the version of each: they share the first
 * number, and the others count for each package on its own.
 */
export function planPackageMigration(projectDir: string, versionOf: (name: string) => string): PackageMigration {
    const { projectRoot, projectFiles, libraryRoots } = discoverProjectSources(projectDir);
    const plan: PackageMigration = { projectRoot, files: new Map(), folders: [], copies: [], added: [], changes: [], versions: [] };
    const say = (file: string, what: string) => plan.changes.push(`${relative(projectRoot, file)}: ${what}`);
    const texts = new Map(projectFiles.map(file => [file, readFileSync(file, 'utf8')]));

    for (const { version, change } of MIGRATIONS) {
        const before = plan.changes.length;
        change({
            projectRoot, libraryRoots, texts,
            edit: (file, text, what) => {
                if (texts.has(file)) texts.set(file, text);
                plan.files.set(file, text);
                for (const line of what) say(file, line);
            },
            remove: (folder, what) => { plan.folders.push(folder); plan.changes.push(`${relative(projectRoot, folder)}/: ${what}`); },
        });
        if (plan.changes.length > before) plan.versions.push(version);
    }

    for (const { folder, name } of copiesOfMemoPackages(projectRoot)) {
        plan.copies.push(folder);
        plan.changes.push(`${relative(projectRoot, folder)}/: a copy of ${name}, which is installed as a dependency now. Delete the folder if you made no changes in it`);
    }

    // The dependencies: every MEMO package an import reaches, and the ontology, which brings most of them in. A project
    // that lists some packages of the ontology and never imports `memo` uses those alone.
    const reached = new Set<string>();
    let whole = false;
    let any = false;
    for (const file of projectFiles) {
        const code = codeOf(texts.get(file)!);
        any ||= /\bimport (?:all )?memo(?:::|_)/.test(code);
        whole ||= /\bmemo::/.test(code);
        for (const [, name] of code.matchAll(/\b(memo_\w+)::/g)) {
            const owner = memoPackageOf(name);
            if (owner) reached.add(owner);
        }
    }
    const listed = declaredPackages(projectRoot) ?? new Set<string>();
    if (!any && reached.size === 0 && !RETIRED.some(name => listed.has(name))) return plan;
    const parts = ontologyPackages();
    const alone = !whole && !listed.has(ONTOLOGY) && [...listed].some(name => parts.has(name));
    plan.added = [ONTOLOGY, ...MEMO_PACKAGES.map(({ name }) => name)].filter(name => !listed.has(name)
        && (name === ONTOLOGY ? !alone : reached.has(name) && (alone || !parts.has(name))));
    const editor = join(projectRoot, 'syside.toml');
    if (existsSync(editor)) {
        const before = readFileSync(editor, 'utf8');
        const text = withPackageFolders(projectRoot, before, plan.added);
        if (text !== before) { plan.files.set(editor, text); say(editor, 'names the folders of the packages the project uses'); }
    }
    const ours = (name: string): boolean => [ONTOLOGY, TOOLS].includes(name) || parts.has(name) || MEMO_PACKAGES.some(memo => memo.name === name);
    /** The version a listed package moves to. The packages of one release go together, so all move with one that is added. */
    const next = (name: string, written: string | undefined): string | undefined =>
        ours(name) ? raised(written, versionOf(name), plan.added.length > 0) : undefined;
    const moved: string[] = [];
    const dropped = RETIRED.filter(name => listed.has(name));

    const sysand = join(projectRoot, '.project.json');
    const npm = join(projectRoot, 'package.json');
    const report = (file: string, text: unknown): void => {
        if (plan.added.length === 0 && moved.length === 0 && dropped.length === 0) return;
        plan.files.set(file, `${JSON.stringify(text, null, 2)}\n`);
        plan.install = file === sysand ? 'sysand sync' : 'npm install';
        if (plan.added.length > 0) say(file, `lists ${plan.added.join(', ')}`);
        if (moved.length > 0) say(file, `moves ${moved.join(', ')}`);
        for (const name of dropped) say(file, `no longer lists ${name}, which the ontology holds now`);
    };

    if (existsSync(sysand)) {
        const project = JSON.parse(readFileSync(sysand, 'utf8')) as { usage?: { resource: string; versionConstraint?: string }[] };
        const names = new Map([...listed].map(name => [sysandResourceOf(name), name]));
        const usage = (project.usage ?? []).filter(entry => !dropped.includes(names.get(entry.resource) ?? ''));
        const before = project.usage?.length ?? 0;
        for (const entry of usage) {
            const name = names.get(entry.resource);
            const version = name && next(name, entry.versionConstraint);
            if (!version) continue;
            entry.versionConstraint = version;
            moved.push(`${name} to ${version}`);
        }
        const alsoNpm = existsSync(npm);
        project.usage = [...usage, ...(alsoNpm ? [] : plan.added).map(name => ({ resource: sysandResourceOf(name)!, versionConstraint: `^${versionOf(name)}` }))];
        if (!alsoNpm) {
            report(sysand, project);
            return plan;
        }
        if (moved.length > 0 || usage.length < before) {
            plan.files.set(sysand, `${JSON.stringify(project, null, 2)}\n`);
            say(sysand, 'lists the current versions of the MEMO packages');
        }
        moved.length = 0;
    }
    const name = (readPackageManifest(projectRoot).manifest.name ?? basename(projectRoot))
        .toLowerCase().replace(/[^a-z0-9._-]+/g, '-').replace(/^[._-]+|[._-]+$/g, '') || 'memo-project';
    const project: { dependencies?: Record<string, string>; devDependencies?: Record<string, string>; [field: string]: unknown } = existsSync(npm)
        ? JSON.parse(readFileSync(npm, 'utf8'))
        : { name, version: '0.1.0', private: true };
    const dependencies: Record<string, string> = { ...project.dependencies };
    // A package that is added is written as a range or exactly, as the project wrote the ontology.
    const range = /^[\^~]/.exec(dependencies[ONTOLOGY] ?? '')?.[0] ?? '';
    for (const list of [dependencies, project.devDependencies ?? {}]) {
        for (const name of dropped) delete list[name];
        for (const [dependency, written] of Object.entries(list)) {
            const version = next(dependency, written);
            if (!version) continue;
            list[dependency] = version;
            moved.push(`${dependency} to ${version}`);
        }
    }
    for (const dependency of plan.added) dependencies[dependency] = range + versionOf(dependency);
    if (plan.added.length > 0) project.dependencies = Object.fromEntries(Object.entries(dependencies).sort(([a], [b]) => (a < b ? -1 : 1)));
    else if (project.dependencies) project.dependencies = dependencies;
    report(npm, project);
    return plan;
}

export function applyPackageMigration(plan: PackageMigration): void {
    for (const [file, text] of plan.files) writeFileSync(file, text);
    for (const folder of plan.folders) rmSync(folder, { recursive: true });
    const container = join(plan.projectRoot, 'memo_packages');
    if (plan.folders.length > 0 && readdirSync(container).length === 0) rmdirSync(container);
}
