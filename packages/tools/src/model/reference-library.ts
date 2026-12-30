// ─── Reference libraries ─────────────────────────────────────────────────────
//
// A reference library is a published SysML library far larger than what any one
// model uses: the anatomy extension declares all 103,836 classes of the FMA. It
// is an ordinary dependency, installed from npm or Sysand and imported by name;
// loading all of it would make every compile half a minute and put a hundred
// thousand kinds in front of the engineer.
//
// So a file whose first line is `// memo:reference-library` is loaded in part:
// the declarations the model reaches, and what those need to mean the same as in
// the whole library. A declaration is reached when a model names it, by its name
// or its short name. From each one reached:
//
//   its ancestors     whole, since it inherits their features;
//   its parts         whole, all the way down, so `stomach.wall` still resolves;
//   what else it names  declared without its features, unless the model writes
//                       that feature's name and so may navigate through it.
//
// Everything left out is replaced by empty lines, so an element is at the line it
// has in the library. A package with nothing left is dropped, with its import in
// the facade. A model that names nothing of the library loads nothing of it.
//
// The layout this reads is the one extensions/anatomy/scripts/generate-fma.mjs
// writes: one `part def <id> Name :> Parent` at four spaces, ending at `;` or at a
// line that is `    }`, and one feature per line at eight.
// ─────────────────────────────────────────────────────────────────────────────

import { createHash } from 'node:crypto';
import { copyFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, renameSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve, sep } from 'node:path';
import { codeOf } from './sysml-code.js';
import { findSysmlFiles } from './sysml-files.js';

const MARK = '// memo:reference-library';

interface Feature { name: string; target: string; composite: boolean }
interface Declaration { name: string; id?: string; parent?: string; file: string; from: number; to: number; features: Feature[] }
interface ReferenceFile { lines: string[]; packageName?: string; declarations: Declaration[] }

const PACKAGE = /^package (\w+) \{$/;
const DECLARATION = /^ {4}(?:abstract )?part def (?:<(\w+)> )?(\w+)(?: :> (\w+))?(;| \{)$/;
const FEATURE = /^ {8}(ref )?part (?::>> )?(\w+) : (\w+)\b/;
const FACADE_IMPORT = /^ {4}public import (\w+)::\*;$/;

/** Parsed files, by path: they are installed packages, so one is read once per change. */
const parsed = new Map<string, { stamp: string; file: ReferenceFile | null }>();

/** The file as a reference library's, or null when it is not one. */
function referenceFile(path: string): ReferenceFile | null {
    const stat = statSync(path);
    const stamp = `${stat.mtimeMs}:${stat.size}`;
    const held = parsed.get(path);
    if (held?.stamp === stamp) return held.file;
    const text = readFileSync(path, 'utf8');
    const file = text.startsWith(MARK) ? parse(path, text) : null;
    parsed.set(path, { stamp, file });
    return file;
}

function parse(path: string, text: string): ReferenceFile {
    const lines = text.split(/\r?\n/);
    const file: ReferenceFile = { lines, declarations: [] };
    let open: Declaration | undefined;
    lines.forEach((line, at) => {
        if (open) {
            const feature = FEATURE.exec(line);
            if (feature) open.features.push({ name: feature[2], target: feature[3], composite: !feature[1] });
            else if (line === '    }') { open.to = at; open = undefined; }
            return;
        }
        file.packageName ??= PACKAGE.exec(line)?.[1];
        const found = DECLARATION.exec(line);
        if (!found) return;
        const declaration: Declaration = { id: found[1], name: found[2], parent: found[3], file: path, from: at, to: at, features: [] };
        file.declarations.push(declaration);
        if (found[4] !== ';') open = declaration;
    });
    return file;
}

/** The library files a compile reads, and the text of each one that is not read whole. */
export interface LoadedLibrary {
    files: string[];
    texts: Map<string, string>;
}

/**
 * The library files to compile a model over: each as it is, except the files of
 * a reference library, which hold what `modelTexts` or another library reaches.
 */
export function loadLibrary(libraryFiles: readonly string[], modelTexts: Iterable<string>): LoadedLibrary {
    const references = new Map<string, ReferenceFile>();
    for (const path of libraryFiles) {
        const file = existsSync(path) ? referenceFile(path) : null;
        if (file) references.set(path, file);
    }
    const texts = new Map<string, string>();
    if (references.size === 0) return { files: [...libraryFiles], texts };

    // The words the model writes, outside comments and strings: a comment's `Head`
    // would load everything the head is made of. Another library counts where it
    // can name the reference library: it names one of its packages, or a package
    // that imports one.
    const words = new Set<string>();
    const read = (text: string) => { for (const [word] of codeOf(text).matchAll(/[A-Za-z_]\w*/g)) words.add(word); };
    for (const text of modelTexts) read(text);
    const reaching = new Set([...references.values()].flatMap(file => file.packageName ?? []));
    let others = libraryFiles.filter(path => !references.has(path) && existsSync(path)).map(path => codeOf(readFileSync(path, 'utf8')));
    for (let grew = true; grew;) {
        grew = false;
        others = others.filter(text => {
            const names = text.match(/[A-Za-z_]\w*/g) ?? [];
            if (!names.some(name => reaching.has(name))) return true;
            names.forEach(name => words.add(name));
            for (const [, name] of text.matchAll(/^package (\w+)/gm)) reaching.add(name);
            grew = true;
            return false;
        });
    }
    const used = [...reaching].some(name => words.has(name));

    const byName = new Map<string, Declaration>();
    for (const file of references.values()) for (const declaration of file.declarations) byName.set(declaration.name, declaration);
    const whole = new Set<Declaration>();
    const named = new Set<Declaration>();
    const queue: Declaration[] = [];
    if (used) for (const d of byName.values()) if (words.has(d.name) || (d.id && words.has(d.id))) queue.push(d);
    while (queue.length) {
        const declaration = queue.pop()!;
        if (whole.has(declaration)) continue;
        whole.add(declaration);
        const parent = declaration.parent && byName.get(declaration.parent);
        if (parent) queue.push(parent);
        for (const feature of declaration.features) {
            const target = byName.get(feature.target);
            if (!target) continue;
            if (feature.composite || words.has(feature.name)) queue.push(target);
            else for (let at: Declaration | undefined = target; at && !named.has(at); at = at.parent ? byName.get(at.parent) : undefined) named.add(at);
        }
    }

    const dropped = new Set<string>();
    const kept = new Map<string, Declaration[]>();
    for (const [path, file] of references) {
        const mine = file.declarations.filter(d => whole.has(d) || named.has(d));
        if (mine.length) kept.set(path, mine);
        else if (file.declarations.length && file.packageName) dropped.add(file.packageName);
    }
    for (const [path, file] of references) {
        if (file.packageName && dropped.has(file.packageName)) continue;
        const lines = file.lines.map(line => dropped.has(FACADE_IMPORT.exec(line)?.[1] ?? '') ? '' : line);
        const mine = new Set(kept.get(path));
        for (const declaration of file.declarations) {
            if (whole.has(declaration)) continue;
            for (let at = declaration.from; at <= declaration.to; at++) lines[at] = '';
            if (mine.has(declaration)) lines[declaration.from] = file.lines[declaration.from].replace(/ \{$/, ';');
        }
        texts.set(path, lines.join('\n'));
    }
    return { files: libraryFiles.filter(path => !references.has(path) || texts.has(path)), texts };
}

/** Library directories for a compiler that reads them from disk, and the directory each stands for. */
export interface LibraryDirectories {
    dirs: string[];
    /** Stand-in directory → the library directory it replaces. */
    originals: Map<string, string>;
}

/**
 * The same as directories, for a compiler that takes directories: one holding a
 * reference library is replaced by a copy under `workDir` with the loaded text.
 */
export function libraryDirectories(libraryDirs: readonly string[], modelFiles: readonly string[], workDir: string): LibraryDirectories {
    const originals = new Map<string, string>();
    const filesOf = new Map(libraryDirs.map(dir => [dir, findSysmlFiles(dir).map(file => resolve(file))]));
    const all = [...new Set([...filesOf.values()].flat())];
    const { files, texts } = loadLibrary(all, modelFiles.filter(file => existsSync(file)).map(file => readFileSync(file, 'utf8')));
    if (texts.size === 0 && files.length === all.length) return { dirs: [...libraryDirs], originals };
    const loaded = new Set(files);
    const dirs = libraryDirs.map(dir => {
        const own = filesOf.get(dir)!;
        if (own.every(file => loaded.has(file) && !texts.has(file))) return dir;
        const hash = createHash('sha256').update(resolve(dir));
        for (const file of own) if (loaded.has(file)) hash.update(`\0${file}\0`).update(texts.get(file) ?? readFileSync(file));
        const name = hash.digest('hex').slice(0, 24);
        const parent = join(workDir, 'reference');
        const target = join(parent, name);
        if (!existsSync(target)) {
            mkdirSync(parent, { recursive: true });
            const partial = mkdtempSync(join(parent, 'partial-'));
            for (const file of own) {
                if (!loaded.has(file)) continue;
                const copy = join(partial, relative(resolve(dir), file));
                mkdirSync(dirname(copy), { recursive: true });
                const text = texts.get(file);
                if (text === undefined) copyFileSync(file, copy);
                else writeFileSync(copy, text);
            }
            try { renameSync(partial, target); }
            catch (error) { rmSync(partial, { recursive: true, force: true }); if (!existsSync(target)) throw error; }
        }
        const real = realpathSync(target);
        originals.set(real, resolve(dir));
        return real;
    });
    return { dirs, originals };
}

/** A path under a stand-in directory as the library's own path; any other path as it is. */
export function originalPath(path: string, originals: ReadonlyMap<string, string>): string {
    for (const [copy, original] of originals) {
        if (path === copy) return original;
        if (path.startsWith(copy + sep)) return original + path.slice(copy.length);
    }
    return path;
}
