// The versions of the packages (versions.yaml), the change notes (changes/*.md), and what a release makes of them.
// Node only: these scripts run before anything is installed.
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

export const SCOPE = '@memoarchitect/';
export const ONTOLOGY = `${SCOPE}ontology`;
export const LEVELS = ['patch', 'minor', 'major'];
const VERSION = /^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?$/;

/** The entries of versions.yaml: npm name to version, and whether it is under `new`. `memo` is the ontology's. */
function parseEntries(text) {
    const entries = new Map();
    let section;
    for (const [index, raw] of text.split('\n').entries()) {
        const line = raw.replace(/\s*#.*$/, '');
        if (!line.trim()) continue;
        const entry = /^(\s*)([\w-]+):\s*(\S*)$/.exec(line);
        const fail = (why) => { throw new Error(`versions.yaml:${index + 1}: ${why}`); };
        if (!entry) fail(`cannot read \`${line.trim()}\``);
        const [, indent, key, version] = entry;
        if (!indent && !version && (key === 'packages' || key === 'new')) { section = key; continue; }
        if (!indent ? key !== 'memo' : !section) fail(`\`${key}\` is not a known key`);
        if (!VERSION.test(version)) fail(`\`${version}\` is not a semantic version`);
        const name = indent ? SCOPE + key : ONTOLOGY;
        if (entries.has(name)) fail(`${name} is listed twice`);
        entries.set(name, { version, isNew: Boolean(indent) && section === 'new' });
    }
    if (!entries.has(ONTOLOGY)) throw new Error('versions.yaml: `memo` is missing');
    return [...entries];
}

/** versions.yaml as a map from npm name to version, new packages included. */
export const parseVersions = (text) => new Map(parseEntries(text).map(([name, { version }]) => [name, version]));

const read = (root) => readFileSync(join(root, 'versions.yaml'), 'utf8');
export const readVersions = (root = '.') => parseVersions(read(root));

/** The packages of the current release, so without the ones under `new`: a merge that adds a package publishes nothing. */
export const releasedVersions = (root = '.') =>
    new Map(parseEntries(read(root)).filter(([, { isNew }]) => !isNew).map(([name, { version }]) => [name, version]));

/** versions.yaml with new numbers, its comments and order kept. */
export function writeVersions(text, versions) {
    let result = text;
    for (const [name, version] of versions) {
        const key = name === ONTOLOGY ? 'memo' : `  ${name.slice(SCOPE.length)}`;
        const line = new RegExp(`^(${key}: *)\\S+`, 'm');
        if (!line.test(result)) throw new Error(`versions.yaml does not list ${name}`);
        result = result.replace(line, `$1${version}`);
    }
    return result;
}

/** versions.yaml after a release: the packages under `new` that it publishes move up to `packages`. */
export function releaseNew(text, published) {
    const parts = /^([\s\S]*?^packages:\n)((?:  .*\n)*)([\s\S]*?)^new:\n((?:  .*(?:\n|$))*)$/m.exec(text);
    if (!parts) return text;
    const [, start, listed, comment, added] = parts;
    const lines = (part) => part.split('\n').filter(Boolean);
    const isPublished = (line) => published.has(SCOPE + line.trim().split(':')[0]);
    const waiting = lines(added).filter(line => !isPublished(line));
    const packages = [...lines(listed), ...lines(added).filter(isPublished)].sort((a, b) => a.split(':')[0] < b.split(':')[0] ? -1 : 1);
    return `${start}${packages.join('\n')}\n${waiting.length ? `${comment}new:\n${waiting.join('\n')}\n` : ''}`;
}

/**
 * A change note: which packages change and how much, then what a project notices.
 *
 *     ---
 *     ontology: minor
 *     ---
 *     A port without a type now gets a warning.
 *
 * `lower: <reason>` accepts a level below the one the check asks for.
 */
export function parseNote(text, file, known) {
    const parts = /^---\r?\n([\s\S]*?)\r?\n---\r?\n([\s\S]*)$/.exec(text);
    if (!parts) throw new Error(`${file}: starts with the packages between two \`---\` lines`);
    const levels = new Map();
    let lower;
    for (const line of parts[1].split(/\r?\n/).filter(line => line.trim())) {
        const entry = /^([\w-]+):\s*(.+?)\s*$/.exec(line);
        if (!entry) throw new Error(`${file}: cannot read \`${line}\``);
        const [, key, value] = entry;
        if (key === 'lower') { lower = value; continue; }
        if (!known.has(SCOPE + key)) throw new Error(`${file}: there is no package ${SCOPE}${key}`);
        if (!LEVELS.includes(value)) throw new Error(`${file}: ${key} is ${LEVELS.join(', ')}, not \`${value}\``);
        levels.set(SCOPE + key, value);
    }
    if (levels.size === 0) throw new Error(`${file}: names no package`);
    if (!parts[2].trim()) throw new Error(`${file}: says nothing about what a project notices`);
    return { file, levels, lower, text: parts[2].trim() };
}

export function readNotes(root, known) {
    const folder = join(root, 'changes');
    if (!existsSync(folder)) return [];
    return readdirSync(folder).filter(file => file.endsWith('.md') && file !== 'README.md').sort()
        .map(file => parseNote(readFileSync(join(folder, file), 'utf8'), `changes/${file}`, known));
}

export const highest = (levels) => LEVELS[Math.max(-1, ...levels.map(level => LEVELS.indexOf(level)))];

export function raise(version, level) {
    const [major, minor, patch] = version.split('-')[0].split('.').map(Number);
    if (level === 'major') return `${major + 1}.0.0`;
    return level === 'minor' ? `${major}.${minor + 1}.0` : `${major}.${minor}.${patch + 1}`;
}

/**
 * The script a breaking change needs: `packages/tools/src/migrations/<the next major>.ts`, which changes a project to
 * fit. The path when it is missing, or undefined.
 */
export function missingMigration(root, versions, breaking) {
    if (!breaking) return undefined;
    const file = `packages/tools/src/migrations/${raise(versions.get(ONTOLOGY), 'major')}.ts`;
    return existsSync(join(root, file)) ? undefined : file;
}

/**
 * What a package.json says about how MEMO is divided: the MEMO packages it brings in now and did not before, and the
 * other way round. A patch release holds corrections only, so such a change is at least minor.
 */
export function dividedPackages(before, after) {
    const broughtIn = (text) => {
        const { dependencies = {}, peerDependencies = {} } = JSON.parse(text);
        return new Set(Object.keys({ ...dependencies, ...peerDependencies }).filter(name => name.startsWith(SCOPE)));
    };
    const [old, now] = [broughtIn(before), broughtIn(after)];
    return [
        ...[...now].filter(name => !old.has(name)).map(name => `it now brings in ${name}`),
        ...[...old].filter(name => !now.has(name)).map(name => `it no longer brings in ${name}`),
    ];
}

/**
 * The versions after a release of these notes; a package that stays is left out.
 *
 *   - a major change moves every package to the next major together;
 *   - otherwise a package moves by the largest change named for it;
 *   - the ontology moves at least as much as the largest change in the packages it brings in.
 */
export function nextVersions(versions, notes, dependencies = new Map()) {
    const levels = new Map();
    for (const note of notes) for (const [name, level] of note.levels) levels.set(name, highest([levels.get(name), level].filter(Boolean)));
    if ([...levels.values()].includes('major')) {
        const major = Math.max(...[...versions.values()].map(version => Number(version.split('.')[0]))) + 1;
        return new Map([...versions.keys()].map(name => [name, `${major}.0.0`]));
    }
    const set = new Set();
    const collect = (name) => { for (const next of dependencies.get(name) ?? []) if (!set.has(next)) { set.add(next); collect(next); } };
    collect(ONTOLOGY);
    const inside = highest([ONTOLOGY, ...set].map(name => levels.get(name)).filter(Boolean));
    if (inside) levels.set(ONTOLOGY, inside);
    return new Map([...versions].filter(([name]) => levels.has(name)).map(([name, version]) => [name, raise(version, levels.get(name))]));
}
