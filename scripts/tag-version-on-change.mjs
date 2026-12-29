// Tag every version that changed in versions.yaml between `before` (a commit) and now: v<version> for MEMO,
// and <package>@<version> for each package. Run by CI after a push.
// Usage: node scripts/tag-version-on-change.mjs [before-sha]
import { spawnSync } from 'node:child_process';
import { ONTOLOGY, SCOPE, parseVersions, readVersions, releasedVersions } from './lib/versions.mjs';

const git = (...args) => spawnSync('git', args, { encoding: 'utf8' });
const before = process.argv[2] ?? '';
const shown = before && !/^0+$/.test(before) ? git('show', `${before}:versions.yaml`) : { status: 1 };
// Without a versions.yaml before, the versions were released under the one VERSION file and have their tag.
if (shown.status !== 0) { console.log('No earlier versions.yaml to compare with; nothing to tag.'); process.exit(0); }
const previous = parseVersions(shown.stdout);
// A package that is new and not released yet gets its tag with the release.
const released = releasedVersions();
const changed = [...readVersions()].filter(([name, version]) => previous.get(name) !== version && released.get(name) === version);
if (changed.length === 0) process.exit(0);

const tags = changed.flatMap(([name, version]) => name === ONTOLOGY ? [`v${version}`] : [`${name.slice(SCOPE.length)}@${version}`]);
const reused = tags.filter(tag => git('rev-parse', '--verify', '--quiet', `refs/tags/${tag}`).status === 0);
if (reused.length) { console.error(`Refusing to reuse ${reused.join(', ')}; a published version is never replaced.`); process.exit(1); }

for (const step of [
    ['config', 'user.name', 'github-actions[bot]'],
    ['config', 'user.email', '41898282+github-actions[bot]@users.noreply.github.com'],
    ...tags.map(tag => ['tag', '-a', tag, '-m', `Release ${tag}`]),
    ['push', 'origin', ...tags],
]) {
    const result = git(...step);
    if (result.status !== 0) { console.error(result.stderr); process.exit(result.status ?? 1); }
}
console.log(`Tagged ${tags.join(', ')}.`);
