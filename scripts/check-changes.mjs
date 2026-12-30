// Does every package that differs from its published version have a change note, at a high enough level?
//
//     node scripts/check-changes.mjs
//
// Each package is packed as npm would get it and compared with the version npm has. A package whose version npm
// does not have yet is a release waiting to be published, and is left out.
import { mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { REPO_ROOT, publishedPackages, run, walk } from './lib.mjs';
import { LEVELS, SCOPE, highest, dividedPackages, missingMigration, readNotes, readVersions, releasedVersions } from './lib/versions.mjs';
import { compareSysml } from './lib/sysml-diff.mjs';

const versions = readVersions(REPO_ROOT);
const notes = readNotes(REPO_ROOT, versions);
const released = releasedVersions(REPO_ROOT);
const packages = publishedPackages();
const work = mkdtempSync(join(tmpdir(), 'memo-changes-'));
const fail = (message) => { console.error(`✖ ${message}`); process.exit(1); };

function unpack(directory) {
    const archive = readdirSync(directory).find(file => file.endsWith('.tgz'));
    const target = join(directory, 'content');
    mkdirSync(target);
    if (!archive || run('tar', ['-xzf', join(directory, archive), '-C', target]).status !== 0) return undefined;
    return join(target, 'package');
}
const contents = (folder) => new Map(walk(folder, { skipDirs: [] }).map(file => [file, readFileSync(join(folder, file), 'utf8')]));
/** A package's text without what every release changes: the versions of MEMO's packages. */
const settle = (file, text) => {
    if (file === 'package.json') {
        const { version, devDependencies, scripts, packageManager, ...manifest } = JSON.parse(text);
        for (const kind of ['dependencies', 'peerDependencies']) if (manifest[kind]) manifest[kind] = Object.entries(manifest[kind]).map(([name, range]) => name.startsWith(SCOPE) ? `${name}${/^[\^~]?/.exec(range)[0]}` : `${name}${range}`).sort();
        return JSON.stringify(manifest);
    }
    if (/^examples\/[^/]+\/package\.json$/.test(file)) return text.replace(/("@memoarchitect\/[\w-]+": ")[^"]+/g, '$1');
    if (file.endsWith('memo.package.yaml')) return text.replace(/^version: .*$/m, '');
    if (file.endsWith('memo_profiles.sysml')) return text.replace(/(:>> version = ")[^"]+/g, '$1');
    return text;
};
const TEXT_ONLY = /^(?:README|NOTICE|CHANGELOG|LICENSE|LICENSES\/)|\/README\.md$/;

const sysmlOf = (files) => [...files].filter(([file]) => file.endsWith('.sysml') && !file.startsWith('examples/')).map(([, text]) => text);
const now = new Map();
const packed = (item) => {
    if (!now.has(item.name)) {
        const directory = mkdtempSync(join(work, 'now-'));
        const result = run('pnpm', ['pack', '--pack-destination', directory], { cwd: join(REPO_ROOT, item.folder) });
        const folder = result.status === 0 ? unpack(directory) : undefined;
        if (!folder) fail(`${item.name} could not be packed:\n${result.output}`);
        now.set(item.name, contents(folder));
    }
    return now.get(item.name);
};
const broughtIn = (item, seen = new Set()) => {
    for (const name of item.dependencies) if (!seen.has(name)) { seen.add(name); broughtIn(packages.find(each => each.name === name), seen); }
    return [...seen].map(name => packages.find(each => each.name === name));
};

let wrong = 0;
let breaking = notes.some(note => [...note.levels.values()].includes('major'));
try {
    for (const item of packages) {
        const version = versions.get(item.name);
        const named = notes.filter(note => note.levels.has(item.name));
        const level = highest(named.map(note => note.levels.get(item.name)));
        if (released.size > 0 && !released.has(item.name) && level !== 'minor' && level !== 'major') {
            wrong += 1;
            console.error(`✖ ${item.name}: a new package needs a note that says minor, because a patch release holds corrections only`);
            continue;
        }
        const directory = mkdtempSync(join(work, 'before-'));
        const got = run('npm', ['pack', `${item.name}@${version}`, '--pack-destination', directory, '--prefer-online']);
        if (got.status !== 0) {
            if (/E404|ETARGET|notarget/.test(got.output)) { console.log(`- ${item.name}@${version} is not on npm yet`); continue; }
            fail(`npm did not answer for ${item.name}@${version}:\n${got.output}`);
        }
        const before = contents(unpack(directory));
        const after = packed(item);
        const files = [...new Set([...before.keys(), ...after.keys()])].filter(file => !TEXT_ONLY.test(file)
            && settle(file, before.get(file) ?? '') !== settle(file, after.get(file) ?? '')
            || before.has(file) !== after.has(file) && !TEXT_ONLY.test(file));
        const reasons = { major: [], minor: [], patch: [] };
        if (files.some(file => file.endsWith('.sysml') && !file.startsWith('examples/'))) {
            const available = broughtIn(item).flatMap(each => sysmlOf(packed(each)));
            const settled = (contents) => sysmlOf(new Map([...contents].map(([file, text]) => [file, file.endsWith('.sysml') ? settle(file, text) : text])));
            const found = compareSysml(settled(before), settled(after), available);
            for (const level of LEVELS) reasons[level].push(...found[level]);
        }
        for (const file of files.filter(file => !file.endsWith('.sysml') || file.startsWith('examples/'))) {
            if (/^src\/artifacts\/templates\//.test(file)) {
                const now = after.get(file) ?? broughtIn(item).map(each => packed(each).get(file)).find(text => text !== undefined);
                if (now !== before.get(file)) reasons[now === undefined ? 'major' : 'minor'].push(`${file} ${now === undefined ? 'is gone' : 'changed'}`);
            }
            else reasons.patch.push(`${file} changed`);
        }
        reasons.minor.push(...dividedPackages(before.get('package.json'), after.get('package.json')));
        const needed = highest(LEVELS.filter(level => reasons[level].length > 0));
        if (!needed) continue;
        if (needed === 'major' && !named.some(note => note.lower)) breaking = true;
        const why = reasons[needed].slice(0, 8).join('; ') + (reasons[needed].length > 8 ? `; and ${reasons[needed].length - 8} more` : '');
        const accepted = named.find(note => note.lower);
        if (level && LEVELS.indexOf(level) >= LEVELS.indexOf(needed)) console.log(`✔ ${item.name}: ${level}`);
        else if (level && accepted) console.log(`✔ ${item.name}: ${level}, below ${needed} because ${accepted.lower} (${accepted.file})`);
        else {
            wrong += 1;
            console.error(`✖ ${item.name}: ${level ? `the notes say ${level}, and this needs ${needed}` : `no change note, and this needs ${needed}`}: ${why}`);
        }
    }
} finally { rmSync(work, { recursive: true, force: true }); }
const script = missingMigration(REPO_ROOT, versions, breaking);
if (script) fail(`A breaking change comes with a script that changes a project to fit: add ${script} (changes/README.md says how).`);
if (wrong) fail('Add or correct a note in changes/ (changes/README.md says how).');
console.log('Every changed package has a change note.');
