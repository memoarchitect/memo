import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { ONTOLOGY, SCOPE, parseVersions } from './versions.mjs';

const order = (a, b) => {
  const [x, y] = [a, b].map(version => version.split(/[.-]/).map(part => Number.parseInt(part, 10) || 0));
  return x[0] - y[0] || x[1] - y[1] || x[2] - y[2];
};

/** The versions of the release before this one, from releases/<version>.yaml. */
export function previousRelease(memo, folder = 'releases') {
  const found = existsSync(folder) ? readdirSync(folder).filter(file => file.endsWith('.yaml')).map(file => file.slice(0, -5)) : [];
  const before = found.filter(version => order(version, memo) < 0).sort(order).pop();
  return before && { version: before, versions: parseVersions(readFileSync(`${folder}/${before}.yaml`, 'utf8')) };
}

/** The table of docs/reference/versions.md: every package, its version, and whether this release changed it. */
export function versionTable(packages, versions) {
  const memo = versions.get(ONTOLOGY);
  const previous = previousRelease(memo);
  const rows = [...packages].sort((a, b) => (a.name === ONTOLOGY ? -1 : b.name === ONTOLOGY ? 1 : a.name < b.name ? -1 : 1)).map(({ name }) => {
    const version = versions.get(name);
    const before = previous?.versions.get(name);
    return `| \`${name.slice(SCOPE.length)}\` | ${version} | ${!previous ? '' : !before ? 'New' : before === version ? 'No' : `Yes, was ${before}`} |`;
  });
  return [
    `MEMO ${memo} is this set of packages. Each is \`@memoarchitect/<package>\` on npm and \`memoarchitect/memo-<package>\` on Sysand.`,
    '', `| Package | Version | Changed since ${previous?.version ?? 'the release before'} |`, '| --- | --- | --- |', ...rows, '',
  ].join('\n');
}
