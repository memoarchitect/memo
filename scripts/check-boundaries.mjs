// ─── Package boundaries ──────────────────────────────────────────────────────
//
// Compiles each package with only the packages its package.json depends on. A layer that names a discipline, or
// a package that uses one it does not list, fails here and not at the user who installed it alone.
//
//   node scripts/check-boundaries.mjs                 all packages
//   node scripts/check-boundaries.mjs risk core       the ones named
//
// The Sysand build (scripts/build-kpar.mjs) checks the same on the finished archives. This needs no Sysand.
// ─────────────────────────────────────────────────────────────────────────────

import { spawn } from 'node:child_process';
import { existsSync, mkdtempSync, rmSync } from 'node:fs';
import { availableParallelism, tmpdir } from 'node:os';
import { join } from 'node:path';
import { MEMO_VALIDATOR, REPO_ROOT, publishedPackages, resolveMemoCli } from './lib.mjs';

const wanted = new Set(process.argv.slice(2));
const packages = new Map(publishedPackages().filter(({ folder }) => existsSync(join(REPO_ROOT, folder, 'src')) && folder !== 'packages/tools')
    .map(item => [item.name, item]));
const cli = resolveMemoCli(REPO_ROOT);
if (!cli) process.exit(127);

const sources = ({ folder }) => ['src', 'externals'].map(name => join(REPO_ROOT, folder, name)).filter(existsSync);
const needs = (name, found = new Set()) => {
    for (const dependency of packages.get(name).dependencies) if (!found.has(dependency)) { found.add(dependency); needs(dependency, found); }
    return found;
};
// Without a library, MEMO Tools would add the ontology beside the package: an empty folder says there is none.
const none = mkdtempSync(join(tmpdir(), 'memo-no-library-'));

const check = (item) => new Promise(done => {
    const own = join(REPO_ROOT, item.folder, 'externals');
    const libraries = [...existsSync(own) ? [own] : [], ...[...needs(item.name)].flatMap(name => sources(packages.get(name)))];
    const child = spawn(cli.command, [...cli.args, 'toolchain', 'check', '--project', join(REPO_ROOT, item.folder, 'src'),
        `--toolchain.validator=${MEMO_VALIDATOR}`, '.', '--library', ...libraries.length ? libraries : [none]]);
    let output = '';
    child.stdout.on('data', data => { output += data; });
    child.stderr.on('data', data => { output += data; });
    child.on('close', status => done({ item, ok: status === 0, output }));
});

const queue = [...packages.values()].filter(({ name }) => !wanted.size || wanted.has(name.split('/')[1]));
if (!queue.length) { console.error(`✖ no such package: ${[...wanted].join(', ')}`); process.exit(1); }
let failed = 0;
const worker = async () => {
    for (let item = queue.shift(); item; item = queue.shift()) {
        const { ok, output } = await check(item);
        console.log(`${ok ? '✔' : '✖'} ${item.name}`);
        if (!ok) { failed += 1; console.log(output.trim().split('\n').slice(0, 40).join('\n')); }
    }
};
await Promise.all(Array.from({ length: Math.max(1, Math.min(4, availableParallelism())) }, worker));
rmSync(none, { recursive: true, force: true });
if (failed) { console.error(`✖ ${failed} package${failed === 1 ? '' : 's'} do not compile with only what they depend on.`); process.exit(1); }
console.log('✔ every package compiles with only what it depends on.');
