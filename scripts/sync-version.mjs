// Copy the versions of versions.yaml into the packages, the examples and the documentation.
//     node scripts/sync-version.mjs [--check]
import { existsSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { publishedPackages } from './lib.mjs';
import { ONTOLOGY, SCOPE, readVersions, releasedVersions } from './lib/versions.mjs';

const checkOnly = process.argv.includes('--check');
const versions = readVersions();
const memo = versions.get(ONTOLOGY);
const packages = publishedPackages('.');

const unlisted = packages.filter(({ name }) => !versions.has(name)).map(({ name }) => name);
const unknown = [...versions.keys()].filter(name => !packages.some(item => item.name === name));
if (unlisted.length || unknown.length) {
  throw new Error([
    unlisted.length && `versions.yaml does not list ${unlisted.join(', ')}`,
    unknown.length && `versions.yaml lists ${unknown.join(', ')}, which this repository does not have`,
  ].filter(Boolean).join('; '));
}

const changes = new Map();
const replace = (path, pattern, replacement) => {
  const before = changes.get(path) ?? readFileSync(path, 'utf8');
  if (before.search(pattern) === -1) throw new Error(`${path}: version marker not found`);
  const after = before.replace(pattern, replacement);
  if (after !== before) changes.set(path, after);
};

for (const { folder, name } of packages) {
  const version = versions.get(name);
  replace(join(folder, 'package.json'), /^(  "version": ")[^"]+(",)$/m, `$1${version}$2`);
  // The ontology is the repository's root, and its descriptor is with the others. A descriptor's version is always
  // bare, so matching that one form makes a file that drifts to another shape fail here.
  const descriptor = join(name === ONTOLOGY ? 'packages/ontology' : folder, 'memo.package.yaml');
  if (existsSync(descriptor)) replace(descriptor, /^(version: )[^\s"']+$/m, `$1${version}`);
}
// A methodology states its version in the model too.
replace('src/methodology/profiles/memo_profiles.sysml', /^(\s+attribute :>> version = ")[^"]+(";)$/gm, `$1${versions.get('@memoarchitect/methodology-default')}$2`);
// An example is a project like any other: it depends on the packages it uses, at the versions it ships with.
for (const name of existsSync('examples') ? readdirSync('examples') : []) {
  const manifest = join('examples', name, 'package.json');
  if (!existsSync(manifest)) continue;
  replace(manifest, /^(    "(@memoarchitect\/[\w-]+)": ")([^"]+)(",?)$/gm, (_line, start, dependency, version, end) => start + (versions.get(dependency) ?? version) + end);
}
replace('pyproject.toml', /^(version = ")[^"]+("$)/m, `$1${memo}$2`);

/** The table of docs/reference/versions.md: every package and its version. */
const released = releasedVersions();
const versionTable = [
  `MEMO ${memo} is this set of packages. Each is \`@memoarchitect/<package>\` on npm and \`memoarchitect/memo-<package>\` on Sysand.`,
  '', '| Package | Version |', '| --- | --- |',
  ...[ONTOLOGY, ...[...versions.keys()].filter(name => name !== ONTOLOGY).sort()].map(name =>
    `| \`${name.slice(SCOPE.length)}\` | ${released.get(name) ?? 'New, comes with the next release'} |`), '',
].join('\n');

const { publishedVersion } = JSON.parse(readFileSync('docs/release-status.json', 'utf8'));
// npm shows the README of the package it ships in, so it names that version. The site names the published one.
replace('README.md', /@memoarchitect\/ontology@\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?/g, `@memoarchitect/ontology@${memo}`);
replace('packages/tools/README.md', /@memoarchitect\/tools([@ ])\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?/g, `@memoarchitect/tools$1${versions.get('@memoarchitect/tools')}`);
const status = memo === publishedVersion ? 'published' : 'development';
replace('docs/index.md', /^\*\*(?:Current release|Documentation version): [^\n]+$/m,
  `**Documentation version: ${memo} (${status})** · [Version notes](release-notes/${memo}.md)`);
replace('docs/index.md', /^\*\*Published npm release: [^\n]+$/m,
  `**Published npm release: ${publishedVersion}** · [Install this release](how-to/install/npm.md) · [npm package](https://www.npmjs.com/package/@memoarchitect/ontology/v/${publishedVersion})`);
replace('docs/how-to/install/npm.md', /^npm install --save-exact @memoarchitect\/ontology@[^\n]+$/m,
  `npm install --save-exact @memoarchitect/ontology@${publishedVersion}`);
replace('docs/release-notes/index.md', /^\*\*(?:Current release|Documentation version): [^\n]+$/m,
  `**Documentation version: [${memo}](${memo}.md) (${status})**`);
replace('docs/reference/versions.md', /(<!-- versions:start -->\n)[\s\S]*?(<!-- versions:end -->)/, (_all, start, end) => `${start}\n${versionTable}\n${end}`);

if (checkOnly && changes.size) {
  console.error(`versions.yaml is not synchronized to: ${[...changes.keys()].join(', ')}. Run \`pnpm version:sync\`.`);
  process.exit(1);
}
for (const [path, after] of changes) writeFileSync(path, after);
console.log(checkOnly ? 'Every version matches versions.yaml.' : `Synchronized ${changes.size} files to versions.yaml.`);
