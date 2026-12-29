// ─── Moving a project to separate packages ───────────────────────────────────
//
// Up to MEMO 1.1 the ontology's npm package held the default methodology and the
// extensions too, `import memo::*` brought the methodology's names in, and a
// project's anatomy was generated into `memo_packages/`. From 1.2 each is a package
// of its own that depends on the ontology, and anatomy is one of them.
//
// This works out what a project has to change, and changes it:
//
//   - a file that imports `memo::*` and uses a name of the methodology's imports
//     `memo_methodology::*` beside it; `memo::methodology::x` is `memo_methodology::x`;
//   - an import of generated anatomy is an import of `memo_extension_anatomy_fma`,
//     and the generated folder, which nothing imports then, is deleted;
//   - a copy of a MEMO package in `memo_packages/` is not read any more once the package is installed, so it
//     is named as one the person can delete: it may hold changes of theirs. A package the project wrote itself
//     is left as it is and keeps working;
//   - every MEMO package the model imports is listed as a dependency, in the
//     package.json or in Sysand's .project.json, whichever the project has.
//
// In 2.0 each layer and discipline is a package of its own, and the ontology brings them in. For a project from 1.x this also:
//
//   - names the package a type is in now, where a file imports the one it was in (MOVED);
//   - gives a step or a scenario that sets a field of one discipline the type that has the field (FIELDS), and names the
//     fields that are on another element now, which a person has to move;
//   - imports the anatomy vocabulary where the model used it through the clinical package;
//   - drops `extension-risk-analysis`, whose content is in the risk package;
//   - moves every MEMO package the project lists to the current first number.
//
// Nothing else in a file changes, and a project that needs nothing gets nothing.
// ─────────────────────────────────────────────────────────────────────────────

import { existsSync, readFileSync, readdirSync, rmSync, rmdirSync, statSync, writeFileSync } from 'node:fs';
import { basename, join, relative } from 'node:path';
import { MEMO_PACKAGES, declaredPackages, memoPackageOf, ontologyPackages, sysandResourceOf } from './installed-packages.js';
import { discoverProjectSources, type LibraryRoot } from './native-project.js';
import { readPackageManifest } from './package-manifest.js';
import { codeOf } from './sysml-code.js';
import { findSysmlFiles } from './sysml-files.js';

const ONTOLOGY = '@memoarchitect/ontology';
const TOOLS = '@memoarchitect/tools';
const METHODOLOGY = '@memoarchitect/methodology-default';
const ANATOMY_FACADE = 'memo_extension_anatomy_fma';
/** The packages `import memo::*` used to bring in besides the ontology's own. */
const FORMERLY_IMPORTED = ['core', 'rules', 'patterns', 'workflow', 'gates', 'profiles'].map(name => `memo_methodology_${name}`);
const CLINICAL = 'memo_extension_clinical';
const RISK_ANALYSIS = 'memo_extension_risk_analysis';
const RISK_EXTENDED = 'memo_assurance_safety_risk_extended';

/** A relation's definition, its keyword and what comes with them, each in `sysmlPackage`. */
const relation = (name: string, sysmlPackage: string): Record<string, string> => {
    const keyword = name[0].toLowerCase() + name.slice(1);
    return Object.fromEntries([name, keyword, `${keyword}Links`, `${name}Metadata`].map(declared => [declared, sysmlPackage]));
};

/** Types that are in another SysML package since 2.0: the package each was in, and by name the one it is in. */
const MOVED: Record<string, Record<string, string>> = {
    memo_core_relationships: { ...relation('DerivesCyberRequirement', 'memo_assurance_cybersecurity'), ...relation('CrossesTrustBoundary', 'memo_assurance_cybersecurity') },
    memo_architecture_implementation_ui: { ...relation('ControlImplementedBy', 'memo_assurance_safety_risk'), ...relation('ErrorAtElement', 'memo_assurance_human_factors') },
    memo_architecture_operational_activities: { ClinicalStep: 'memo_architecture_operational_activities_clinical' },
    memo_architecture_operational_scenarios: { ClinicalScenario: 'memo_architecture_operational_scenarios_clinical' },
    memo_architecture_operational_use_cases: { ...relation('Motivates', 'memo_assurance_requirements_needs'), ClinicalUseCase: 'memo_architecture_operational_use_cases_clinical' },
    memo_architecture_operational_workflows: { ClinicalWorkflow: 'memo_architecture_operational_workflows_clinical' },
    memo_artifacts_core: { ADRArtifact: 'memo_architecture_decisions' },
    memo_assurance_requirements: { RiskDriver: 'memo_assurance_safety_risk' },
};

/** Fields of one discipline that every step or operative scenario had before 2.0, and the type that has them now. */
const FIELDS: { names: string[]; type: string; from: string; replaces?: string }[] = [
    { names: ['potentialHarm', 'severityIfFailed'], type: 'CriticalTask', from: 'memo_assurance_human_factors' },
    { names: ['selectionRationale'], type: 'HazardRelatedUseScenario', from: 'memo_assurance_human_factors', replaces: 'OperativeScenario' },
    { names: ['securityObjective', 'abuseCase', 'defaultCategory'], type: 'AttackPath', from: 'memo_assurance_cybersecurity', replaces: 'OperativeScenario' },
];
/** Fields an operative scenario had that are on an element of another kind now. */
const REMOVED_FIELDS: Record<string, string> = {
    verificationEnvironment: 'TestScenario', stimulusSummary: 'TestScenario',
    actorDescription: 'Requirement', assumptionSummary: 'Requirement', guaranteeSummary: 'Requirement',
};
const GENERATED_ANATOMY = '// GENERATED by `memo anatomy generate`';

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
    /** What a person has to change, with the file and the line. */
    manual: string[];
}

/** The same text with comments and strings blanked, so that a place in it is the same place in the text. */
const maskOf = (text: string): string => text.replace(/\/\*[\s\S]*?\*\/|\/\/[^\n]*|"(?:[^"\\]|\\.)*"/g, part => part.replace(/[^\n]/g, ' '));

/** The names a library declares at the top of its packages, and the package of each; `owners` limits it to some. */
function declaredNames(root: LibraryRoot | undefined, owners?: readonly string[]): Map<string, string> {
    const names = new Map<string, string>();
    for (const file of root ? findSysmlFiles(root.sysmlDir) : []) {
        const text = codeOf(readFileSync(file, 'utf8'));
        const owner = /^package (\w+)/m.exec(text)?.[1];
        if (!owner || (owners && !owners.includes(owner))) continue;
        for (const [, name] of text.matchAll(/^ {4}(?:abstract )?(?:part|attribute|item|action|enum|metadata|requirement|constraint|connection|calc)(?: def)? (?:<\w+> )?([A-Za-z_]\w*)/gm)) names.set(name, owner);
    }
    return names;
}

/** The names a file uses that are not a member of something it names. */
const usedNames = (text: string): Set<string> => new Set(codeOf(text).match(/(?<![\w:.])[A-Za-z_]\w*/g) ?? []);

const imports = (text: string, sysmlPackage: string): boolean => new RegExp(`\\bimport (?:all )?${sysmlPackage}::\\*`).test(codeOf(text));

/** The text with one more import after its first one, unless `memo::*` or an import it has brings the package in. */
function withImport(text: string, sysmlPackage: string): string {
    if (imports(text, 'memo') || imports(text, sysmlPackage)) return text;
    return text.replace(/^([ \t]*)(?:public |private )?import [^;]*;[^\n]*$/m, (line, indent: string) => `${line}\n${indent}private import ${sysmlPackage}::*;`);
}

/** Names moved types by the package they are in now. */
function followMovedTypes(before: string): string {
    let text = before;
    for (const [from, names] of Object.entries(MOVED)) {
        for (const [name, to] of Object.entries(names)) {
            text = text.replace(new RegExp(`\\b${from}::${name}\\b`, 'g'), `${to}::${name}`);
        }
        if (!imports(text, from)) continue;
        const used = usedNames(text);
        for (const to of new Set(Object.entries(names).filter(([name]) => used.has(name)).map(([, target]) => target))) text = withImport(text, to);
    }
    return text;
}

/** The declaration whose body holds a place in masked text: where its text starts, and where its `{` is. */
function enclosingDeclaration(mask: string, at: number): { start: number; brace: number } | undefined {
    let depth = 0;
    for (let i = at - 1; i >= 0; i--) {
        if (mask[i] === '}') depth++;
        else if (mask[i] === '{' && depth-- === 0) {
            let start = i;
            while (start > 0 && !/[;{}]/.test(mask[start - 1])) start--;
            return { start, brace: i };
        }
    }
    return undefined;
}

/** Gives each step or scenario that sets a field of one discipline the type that has the field now. */
function typeByFields(before: string): string {
    let text = before;
    for (const { names, type, from, replaces } of FIELDS) {
        const field = new RegExp(`(?::>>|\\bredefines)\\s*(?:${names.join('|')})\\b`, 'g');
        // From the last to the first, so that a change leaves the places before it as they are.
        for (const { index } of [...maskOf(text).matchAll(field)].reverse()) {
            const mask = maskOf(text);
            const found = enclosingDeclaration(mask, index);
            if (!found) continue;
            const header = mask.slice(found.start, found.brace);
            if (!/\baction\b/.test(header) || new RegExp(`\\b${type}\\b`).test(header)) continue;
            let changed: string | undefined;
            if (replaces) {
                // A scenario of another type, a project's own for example, may have the field already.
                const old = new RegExp(`\\b${replaces}\\b`).exec(header);
                if (old) changed = text.slice(0, found.start + old.index) + type + text.slice(found.start + old.index + replaces.length);
            } else {
                const typing = /(?::>(?!>)|:(?![:>])|\bspecializes\b|\bdefined by\b)\s*[\w:]+(?:\s*,\s*[\w:]+)*/.exec(header);
                if (typing) {
                    const end = found.start + typing.index + typing[0].length;
                    changed = `${text.slice(0, end)}, ${type}${text.slice(end)}`;
                }
            }
            if (changed) text = changed;
        }
        if (text !== before && usedNames(text).has(type)) text = withImport(text, from);
    }
    return text;
}

/** The folders under `memo_packages/` that `memo anatomy generate` wrote, by the SysML package each declares. */
function generatedAnatomy(projectRoot: string): Map<string, string> {
    const found = new Map<string, string>();
    const container = join(projectRoot, 'memo_packages');
    if (!existsSync(container)) return found;
    for (const name of readdirSync(container)) {
        const folder = join(container, name);
        if (!statSync(folder).isDirectory()) continue;
        const entries = readdirSync(folder);
        const sources = entries.filter(entry => entry.endsWith('.sysml'));
        const onlyGenerated = entries.every(entry => entry.endsWith('.sysml') || entry === 'memo.package.yaml' || entry === 'NOTICE.md')
            && sources.length > 0 && sources.every(entry => readFileSync(join(folder, entry), 'utf8').startsWith(GENERATED_ANATOMY));
        if (onlyGenerated) found.set(name.replaceAll('-', '_'), folder);
    }
    return found;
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
 * What a project has to change to use the current packages. `versionOf` gives the version of each: they share the first
 * number, and the others count for each package on its own.
 */
export function planPackageMigration(projectDir: string, versionOf: (name: string) => string): PackageMigration {
    const { projectRoot, projectFiles, libraryRoots } = discoverProjectSources(projectDir);
    const plan: PackageMigration = { projectRoot, files: new Map(), folders: [], copies: [], added: [], changes: [], manual: [] };
    const say = (file: string, what: string) => plan.changes.push(`${relative(projectRoot, file)}: ${what}`);

    const names = declaredNames(libraryRoots.find(root => root.packageName === METHODOLOGY), FORMERLY_IMPORTED);
    const texts = new Map(projectFiles.map(file => [file, readFileSync(file, 'utf8')]));
    /** The methodology's names a file uses and does not itself import or declare. */
    const missing = (text: string): boolean => {
        const code = codeOf(text);
        const imported = new Set([...code.matchAll(/\bimport (?:all )?(\w+)(?:::(\w+))?/g)].flatMap(([, pkg, name]) => name ? [pkg, `${pkg}::${name}`] : [pkg]));
        if (imported.has('memo_methodology')) return false;
        const declared = new Set([...code.matchAll(/\b(?:def|part|package|alias|enum|item|attribute|requirement|action) (?:<\w+> )?([A-Za-z_]\w*)/g)].map(([, name]) => name));
        return [...new Set(code.match(/(?<![\w:.])[A-Za-z_]\w*/g) ?? [])].some(name =>
            names.has(name) && !imported.has(names.get(name)!) && !declared.has(name));
    };
    const anyMissing = [...texts.values()].some(missing);
    const anatomy = generatedAnatomy(projectRoot);
    // The anatomy a model used through the clinical package: the vocabulary and the selectors, never the structures.
    const used = new Set([...texts.values()].flatMap(text => [...usedNames(text)]));
    const anatomyUsed = ['extension-anatomy', 'extension-anatomy-base'].map(name => `@memoarchitect/${name}`).find(name =>
        [...declaredNames(libraryRoots.find(root => root.packageName === name)).keys()].some(declared => used.has(declared)));
    const anatomyImport = anatomyUsed && (anatomyUsed.endsWith('-base') ? 'memo_extension_anatomy_vocabulary' : 'memo_extension_anatomy');
    const anatomyImported = [...texts.values()].some(text => imports(text, 'memo_extension_anatomy') || (anatomyImport && imports(text, anatomyImport)));

    for (const [file, before] of texts) {
        let text = before;
        if (/\bmemo::methodology\b/.test(text)) {
            text = text.replace(/\bmemo::methodology\b/g, 'memo_methodology');
            say(file, '`memo::methodology` is now `memo_methodology`');
        }
        // A public import passes the names on, so it is completed wherever the project uses one of them.
        text = text.replace(/^([ \t]*)((?:public |private )?)import memo::\*(?:\*)?;[^\n]*$/gm, (line, indent: string, visibility: string) => {
            if (/import memo_methodology::\*/.test(text) || !(visibility === 'public ' ? anyMissing : missing(text))) return line;
            say(file, 'imports `memo_methodology::*`, which `memo::*` no longer brings in');
            return `${line}\n${indent}${visibility}import memo_methodology::*;`;
        });
        for (const name of anatomy.keys()) {
            if (!new RegExp(`\\b${name}\\b`).test(text)) continue;
            text = text.replace(new RegExp(`\\b${name}\\b`, 'g'), ANATOMY_FACADE);
            say(file, `uses the anatomy package (\`${ANATOMY_FACADE}\`) in place of the generated \`${name}\``);
        }
        if (anatomyImport && !anatomyImported) {
            text = text.replace(new RegExp(`^([ \\t]*)((?:public |private )?)import ${CLINICAL}::\\*;[^\\n]*$`, 'm'), (line, indent: string, visibility: string) => {
                say(file, `imports \`${anatomyImport}::*\`, which the clinical package no longer brings in`);
                return `${line}\n${indent}${visibility}import ${anatomyImport}::*;`;
            });
        }
        if (codeOf(text).includes(RISK_ANALYSIS)) {
            text = text.replace(new RegExp(`\\b${RISK_ANALYSIS}(?=::)`, 'g'), RISK_EXTENDED);
            say(file, `imports \`${RISK_EXTENDED}\`, the risk package's own, in place of the risk analysis extension`);
        }
        const typed = typeByFields(text);
        if (typed !== text) say(file, 'steps and scenarios with fields of one discipline have the type of that discipline (`CriticalTask`, `HazardRelatedUseScenario`, `AttackPath`)');
        const followed = followMovedTypes(typed);
        if (followed !== typed) say(file, 'imports the packages that its types are in now');
        text = followed;
        const mask = maskOf(text);
        for (const { 1: field, index } of mask.matchAll(new RegExp(`(?::>>|\\bredefines)\\s*(${Object.keys(REMOVED_FIELDS).join('|')})\\b`, 'g'))) {
            const found = enclosingDeclaration(mask, index);
            if (!found || !/\bOperativeScenario\b/.test(mask.slice(found.start, found.brace))) continue;
            plan.manual.push(`${relative(projectRoot, file)}:${text.slice(0, index).split('\n').length}: \`${field}\` is not on a scenario any more. \`${REMOVED_FIELDS[field]}\` has it`);
        }
        if (text !== before) plan.files.set(file, text);
    }
    for (const folder of anatomy.values()) {
        plan.folders.push(folder);
        plan.changes.push(`${relative(projectRoot, folder)}/: deleted, it was generated and the anatomy package has all of it`);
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
        const code = codeOf(plan.files.get(file) ?? texts.get(file)!);
        any ||= /\bimport (?:all )?memo(?:::|_)/.test(code);
        whole ||= /\bmemo::/.test(code);
        for (const [, name] of code.matchAll(/\b(memo_\w+)::/g)) {
            const owner = memoPackageOf(name);
            if (owner) reached.add(owner);
        }
    }
    if (!any && reached.size === 0) return plan;
    const listed = declaredPackages(projectRoot) ?? new Set<string>();
    const parts = ontologyPackages();
    const alone = !whole && !listed.has(ONTOLOGY) && [...listed].some(name => parts.has(name));
    plan.added = [ONTOLOGY, ...MEMO_PACKAGES.map(({ name }) => name)].filter(name => !listed.has(name)
        && (name === ONTOLOGY ? !alone : reached.has(name) && (alone || !parts.has(name))));
    const dropped = '@memoarchitect/extension-risk-analysis';
    const ours = (name: string): boolean => [ONTOLOGY, TOOLS].includes(name) || parts.has(name) || MEMO_PACKAGES.some(memo => memo.name === name);
    /** The version a listed package moves to. The ontology goes with a package that is added. */
    const next = (name: string, written: string | undefined): string | undefined =>
        ours(name) ? raised(written, versionOf(name), name === ONTOLOGY && plan.added.length > 0) : undefined;
    const moved: string[] = [];

    const sysand = join(projectRoot, '.project.json');
    const npm = join(projectRoot, 'package.json');
    const report = (file: string, text: unknown, removed: boolean): void => {
        if (plan.added.length === 0 && moved.length === 0 && !removed) return;
        plan.files.set(file, `${JSON.stringify(text, null, 2)}\n`);
        plan.install = file === sysand ? 'sysand sync' : 'npm install';
        if (plan.added.length > 0) say(file, `lists ${plan.added.join(', ')}`);
        if (moved.length > 0) say(file, `moves ${moved.join(', ')}`);
        if (removed) say(file, `no longer lists ${dropped}, which is part of the risk package`);
    };

    if (existsSync(sysand)) {
        const project = JSON.parse(readFileSync(sysand, 'utf8')) as { usage?: { resource: string; versionConstraint?: string }[] };
        const names = new Map([...listed].map(name => [sysandResourceOf(name), name]));
        const before = project.usage ?? [];
        const usage = before.filter(({ resource }) => resource !== sysandResourceOf(dropped));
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
            report(sysand, project, usage.length < before.length);
            return plan;
        }
        if (moved.length > 0 || usage.length < before.length) {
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
    let removed = false;
    for (const list of [dependencies, project.devDependencies ?? {}]) {
        removed ||= dropped in list;
        delete list[dropped];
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
    report(npm, project, removed);
    return plan;
}

export function applyPackageMigration(plan: PackageMigration): void {
    for (const [file, text] of plan.files) writeFileSync(file, text);
    for (const folder of plan.folders) rmSync(folder, { recursive: true });
    const container = join(plan.projectRoot, 'memo_packages');
    if (plan.folders.length > 0 && readdirSync(container).length === 0) rmdirSync(container);
}
