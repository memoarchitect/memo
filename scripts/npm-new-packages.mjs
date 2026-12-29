// Create the packages npm does not have yet, so that the Publish workflow can publish them.
//
//     npm login
//     node scripts/npm-new-packages.mjs            (add --dry-run to see what it would do)
//
// npm lets a workflow publish a package without a token only once the package exists and names that workflow as
// its trusted publisher, and only an owner of @memoarchitect can do both. For each new package this publishes an
// empty version 0.0.0 and names publish.yml. The workflow publishes the real version when the release is merged:
// npm drops a trusted publisher that has published nothing within two days, so run it shortly before the merge.
import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { publishedPackages, run } from './lib.mjs';

const dryRun = process.argv.includes('--dry-run');
// `npm trust` came with npm 11.15, whatever npm this machine has.
const npm = (...args) => {
    console.log(`$ npm ${args.join(' ')}`);
    if (dryRun) return;
    const { status } = spawnSync('npx', ['--yes', 'npm@^11.15.0', ...args], { stdio: 'inherit', shell: process.platform === 'win32' });
    if (status !== 0) { console.error('✖ npm refused this step. Fix what it says and run the script again: it goes on from here.'); process.exit(1); }
};

if (!dryRun && run('npm', ['whoami']).status !== 0) { console.error('✖ Not signed in to npm. Run `npm login` first.'); process.exit(1); }
for (const { name, manifest } of publishedPackages()) {
    const version = run('npm', ['view', name, 'version', '--prefer-online']);
    if (version.status === 0 && !version.output.trim().startsWith('0.0.0')) { console.log(`${name}: on npm already.`); continue; }
    if (version.status !== 0 && !version.output.includes('E404')) { console.error(`✖ npm did not answer for ${name}:\n${version.output}`); process.exit(1); }
    if (version.status !== 0) {
        const folder = mkdtempSync(join(tmpdir(), 'memo-new-package-'));
        const { description, homepage, license, repository } = manifest;
        writeFileSync(join(folder, 'package.json'), `${JSON.stringify({ name, version: '0.0.0', description, homepage, license, repository }, null, 2)}\n`);
        writeFileSync(join(folder, 'README.md'), `# ${name}\n\nThis version is empty. The package is published with MEMO ${manifest.version}: ${homepage}\n`);
        npm('publish', folder, '--access', 'public');
    }
    npm('trust', 'github', name, '--file', 'publish.yml', '--repo', 'memoarchitect/memo', '--allow-publish', '--yes');
}
