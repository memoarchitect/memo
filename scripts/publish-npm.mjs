// Publish every released package (releases/) whose version npm does not have, each after the ones it depends on.
//
//     node scripts/publish-npm.mjs            publish (what the Publish workflow runs)
//     node scripts/publish-npm.mjs --check    print `new=true` if npm is missing any of them, publish nothing
//     node scripts/publish-npm.mjs --pack DIR write the archives to DIR, publish nothing
//
// `pnpm pack` writes the archives, so `workspace:` in a package.json becomes the version it stands for, and npm
// publishes them, because npm is what takes the workflow's identity in place of a token.
import { mkdirSync, mkdtempSync, readdirSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { setTimeout as sleep } from 'node:timers/promises';
import { REPO_ROOT, publishedPackages, run } from './lib.mjs';
import { releasedVersions } from './lib/versions.mjs';

const released = releasedVersions(REPO_ROOT);
const all = publishedPackages();
const packages = all.filter(({ name, manifest }) => released.get(name) === manifest.version);
const onNpm = ({ name, manifest }) => run('npm', ['view', `${name}@${manifest.version}`, 'version', '--prefer-online']).output.trim() === manifest.version;
const fail = (message) => { console.error(message); process.exit(1); };

function pack({ folder, name }, parent) {
    const directory = mkdtempSync(join(parent, 'pack-'));
    const packed = run('pnpm', ['pack', '--pack-destination', directory], { cwd: join(REPO_ROOT, folder) });
    const archive = readdirSync(directory).find(file => file.endsWith('.tgz'));
    if (packed.status !== 0 || !archive) fail(`${name} could not be packed:\n${packed.output}`);
    return join(directory, archive);
}

if (process.argv.includes('--check')) {
    const missing = packages.filter(item => !onNpm(item));
    for (const { name, manifest } of missing) console.error(`${name}@${manifest.version} is new to npm`);
    console.log(`new=${missing.length > 0}`);
} else if (process.argv.includes('--pack')) {
    const target = resolve(process.argv[process.argv.indexOf('--pack') + 1]);
    mkdirSync(target, { recursive: true });
    for (const item of all) console.log(pack(item, target));
} else {
    // A version can't be taken back, so nothing is published until every package can be.
    const absent = packages.filter(({ name }) => run('npm', ['view', name, 'name', '--prefer-online']).output.includes('E404')).map(({ name }) => name);
    if (absent.length > 0) fail(`npm has no package yet for ${absent.join(', ')}. An owner of @memoarchitect runs \`npm login\` and \`node scripts/npm-new-packages.mjs\`; then run the workflow again. Nothing was published.`);
    for (const item of packages) {
        const { name, manifest } = item;
        if (onNpm(item)) { console.log(`${name}@${manifest.version} is already published; skipping.`); continue; }
        const tag = manifest.version.includes('-') ? ['--tag', 'next'] : [];
        const published = run('npm', ['publish', pack(item, tmpdir()), '--access', 'public', ...tag]);
        console.log(published.output);
        if (published.status !== 0) fail(`${name}@${manifest.version} was not published. Run the workflow again: it continues here.`);
        // The next package depends on this one, and npm takes a moment to serve a new version.
        for (let i = 0; i < 60 && !onNpm(item); i++) await sleep(5000);
    }
}
