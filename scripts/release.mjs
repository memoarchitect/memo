// Turn the change notes into a release: new versions, release notes. Publishes nothing.
//
//     node scripts/release.mjs           change the files (the Release pull request workflow does this)
//     node scripts/release.mjs --plan    only say what the release would be
import { existsSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { REPO_ROOT, publishedPackages, run } from './lib.mjs';
import { LEVELS, ONTOLOGY, SCOPE, nextVersions, parseVersions, readNotes, releaseNew, releasedVersions, writeVersions } from './lib/versions.mjs';

const at = (...parts) => join(REPO_ROOT, ...parts);
const text = readFileSync(at('versions.yaml'), 'utf8');
const versions = parseVersions(text);
const notes = readNotes(REPO_ROOT, versions);
if (notes.length === 0) { console.log('No change notes, so there is nothing to release.'); process.exit(0); }

const dependencies = new Map(publishedPackages().map(item => [item.name, item.dependencies]));
const next = nextVersions(versions, notes, dependencies);
const memo = next.get(ONTOLOGY) ?? versions.get(ONTOLOGY);
const released = releasedVersions(REPO_ROOT);
/** The version before, or that the package is new, so that whoever approves the release sees it. */
const before = (name) => !released.has(name) ? 'New package' : versions.get(name);
for (const [name, version] of next) console.log(`${name} ${before(name)} → ${version}`);
if (process.argv.includes('--plan')) process.exit(0);

writeFileSync(at('versions.yaml'), releaseNew(writeVersions(text, next), next));

// The notes, the largest change first, each with the packages it is about.
const strongest = (note) => Math.max(...[...note.levels.values()].map(level => LEVELS.indexOf(level)));
const list = (named) => named.size === versions.size ? 'All packages' : [...named.keys()].map(name => name.slice(SCOPE.length)).join(', ');
const headings = ['Corrections', 'Findings or documents can change', 'Breaking changes'];
const sections = [2, 1, 0].flatMap(level => {
    const listed = notes.filter(note => strongest(note) === level);
    return listed.length ? [`## ${headings[level]}`, ...listed.map(note => `**${list(note.levels)}.** ${note.text}`)] : [];
});
const table = ['## Packages', ['| Package | Before | Now |', '| --- | --- | --- |', ...[...next].map(([name, version]) => `| \`${name.slice(SCOPE.length)}\` | ${before(name)} | ${version} |`)].join('\n'),
    'The other packages keep their version. [Versions and releases](../reference/versions.md) lists the whole set.'];
const page = at('docs', 'release-notes', `${memo}.md`);
if (next.has(ONTOLOGY)) {
    writeFileSync(page, `# ${memo}\n\n${[...sections, ...table].join('\n\n')}\n`);
    const index = at('docs', 'release-notes', 'index.md');
    writeFileSync(index, readFileSync(index, 'utf8').replace('| Release | Notes |\n| --- | --- |\n', all => `${all}| [${memo}](${memo}.md) | ${list(next)} |\n`));
    const nav = at('mkdocs.yml');
    writeFileSync(nav, readFileSync(nav, 'utf8').replace(/^( +)- release-notes\/index\.md\n/m, (all, indent) => `${all}${indent}- "${memo}": release-notes/${memo}.md\n`));
} else if (existsSync(page)) {
    // Only packages outside the MEMO set changed, so the MEMO version stays and its page gets the news.
    writeFileSync(page, `${readFileSync(page, 'utf8').trimEnd()}\n\n${[...sections, ...table].join('\n\n').replace('## Packages', '## Packages released later')}\n`);
}
for (const note of notes) rmSync(at(note.file));

// The API reference shows the version in the methodology's source, so it is written again after the versions.
for (const script of ['sync-version.mjs', 'generate-sysml-api.mjs']) {
    const { output, status } = run(process.execPath, [at('scripts', script)], { cwd: REPO_ROOT });
    process.stdout.write(output);
    if (status !== 0) process.exit(status);
}
