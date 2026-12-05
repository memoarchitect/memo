import { readFileSync, writeFileSync } from 'node:fs';

const checkOnly = process.argv.includes('--check');
const version = readFileSync('VERSION', 'utf8').trim();
if (!/^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?$/.test(version)) {
  throw new Error(`VERSION must contain a semantic version, received ${JSON.stringify(version)}`);
}

const packageName = JSON.parse(readFileSync('package.json', 'utf8')).name;
const changes = [];
const replace = (path, pattern, replacement) => {
  const before = changes.findLast((change) => change.path === path)?.after ?? readFileSync(path, 'utf8');
  const after = before.replace(pattern, replacement);
  if (after === before && !pattern.test(before)) throw new Error(`${path}: version marker not found`);
  if (after !== before) changes.push({ path, after });
};

replace('package.json', /^(  "version": ")[^"]+(",)$/m, `$1${version}$2`);
replace('pyproject.toml', /^(version = ")[^"]+("$)/m, `$1${version}$2`);

if (packageName === '@memoarchitect/ontology') {
  for (const path of [
    'ontology/memo.package.yaml',
    'profile/memo.package.yaml',
    'methodologies/default/memo.package.yaml',
    'methodologies/gpca/memo.package.yaml',
    // The five technology extensions were added after this list was written and
    // drifted a whole minor version behind the product before anyone noticed.
    // They ship from this repo and carry the product's version, so they belong
    // under the same check rather than under the next person's memory.
    'extensions/aadl/memo.package.yaml',
    'extensions/anatomy/memo.package.yaml',
    'extensions/clinical/memo.package.yaml',
    'extensions/cloud/memo.package.yaml',
    'extensions/container/memo.package.yaml',
    'extensions/messaging/memo.package.yaml',
    'extensions/ros/memo.package.yaml',
    // These files are emitted by a YAML dumper that quotes only what YAML
    // requires, so a semantic version is always bare. Matching that one form
    // keeps the check honest: if a file ever drifts to another shape, syncing
    // fails loudly instead of quietly matching nothing, which is how the
    // package versions came to be hand-edited in the first place.
  ]) replace(path, /^(version: )[^\s"']+$/m, `$1${version}`);
  // A methodology's `version` is the product's version too: it ships from this
  // repo and is released with it. They sat at 0.6.5 and 0.7.0 beside a 0.13
  // product, which made `version` say nothing a reader could use.
  for (const path of [
    'src/methodology/profiles/memo_profiles.sysml',
  ]) replace(path, /^(\s+attribute :>> version = ")[^"]+(";)$/gm, `$1${version}$2`);
  replace('README.md', /@memoarchitect\/ontology@\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?/g, `@memoarchitect/ontology@${version}`);
  const { publishedVersion } = JSON.parse(readFileSync('docs/release-status.json', 'utf8'));
  const status = version === publishedVersion ? 'published' : 'development';
  replace('docs/index.md', /^\*\*(?:Current release|Documentation version): [^\n]+$/m,
    `**Documentation version: ${version} (${status})** · [Version notes](release-notes/${version}.md)`);
  replace('docs/index.md', /^\*\*Published npm release: [^\n]+$/m,
    `**Published npm release: ${publishedVersion}** · [Install this release](how-to/install/npm.md) · [npm package](https://www.npmjs.com/package/@memoarchitect/ontology/v/${publishedVersion})`);
  replace('docs/how-to/install/npm.md', /^npm install --save-exact @memoarchitect\/ontology@[^\n]+$/m,
    `npm install --save-exact @memoarchitect/ontology@${publishedVersion}`);
  replace('docs/release-notes/index.md', /^\*\*(?:Current release|Documentation version): [^\n]+$/m,
    `**Documentation version: [${version}](${version}.md) (${status})**`);
} else if (packageName === '@memoarchitect/tools') {
  replace('README.md', /memo-tools \d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?/g, `memo-tools ${version}`);
} else if (packageName === '@memoarchitect/architect') {
  replace('README.md', /memo-architect \d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?/g, `memo-architect ${version}`);
} else {
  throw new Error(`Unsupported product package ${packageName}`);
}

if (checkOnly && changes.length) {
  console.error(`VERSION ${version} is not synchronized to: ${changes.map(({ path }) => path).join(', ')}`);
  process.exit(1);
}
for (const { path, after } of changes) writeFileSync(path, after);
console.log(checkOnly ? `VERSION ${version} is synchronized.` : `Synchronized product files to VERSION ${version}.`);
