// Create the projects sysand.com does not have yet, so that the Publish workflow can publish to them.
//
//     node scripts/sysand-new-projects.mjs            (add --dry-run to see what it would do)
//
// Sysand creates a project with its first upload, and takes that only with an account token. For each new package this
// uploads an empty version 0.0.0. At the end it lists the pages on which the workflow is added as trusted publisher;
// the workflow then publishes the real version without a token. It asks for the token, or reads SYSAND_TOKEN.
// It can run again after a stop: a project that exists is left alone.
import { cpSync, existsSync, mkdirSync, mkdtempSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { homedir, tmpdir } from 'node:os';
import { join } from 'node:path';
import { setTimeout as sleep } from 'node:timers/promises';
import { REPO_ROOT, findBinary, publishedPackages, run } from './lib.mjs';

const INDEX = process.env.SYSAND_INDEX || 'https://sysand.com';
const PUBLISHER = 'memoarchitect';
const PLACEHOLDER = '0.0.0';
const dryRun = process.argv.includes('--dry-run');
const fail = (message) => { console.error(`✖ ${message}`); process.exit(1); };

async function getJson(url) {
    const response = await fetch(url).catch(error => fail(`${url} did not answer: ${error.cause?.message ?? error.message}`));
    if (response.status === 404) return undefined;
    if (!response.ok) fail(`${url} answered ${response.status}.`);
    return response.json();
}

/** Ask for the token without showing it. */
function askToken() {
    const { stdin, stdout } = process;
    if (!stdin.isTTY) fail('No token: run this in a terminal, or set SYSAND_TOKEN.');
    stdout.write(`Account token of ${INDEX} (Settings → Tokens; it stays hidden): `);
    return new Promise(resolve => {
        let token = '';
        stdin.setRawMode(true).setEncoding('utf8').resume();
        stdin.on('data', data => {
            for (const key of data.replace(/\x1b\[20[01]~/g, '')) {
                if (key === '\x03') { stdout.write('\n'); process.exit(130); }
                if (key === '\r' || key === '\n') {
                    if (!token) continue;
                    stdin.setRawMode(false).pause().removeAllListeners('data');
                    stdout.write('\n');
                    return resolve(token);
                }
                token = key === '\x7f' ? token.slice(0, -1) : token + key.trim();
            }
        });
    });
}

/** The archive of an empty version: a README, the licence, and a SysML package without content. */
function placeholder(sysand, { project, description, website }) {
    const folder = mkdtempSync(join(tmpdir(), 'memo-new-project-'));
    const source = `${project.replaceAll('-', '_')}_placeholder.sysml`;
    mkdirSync(join(folder, 'LICENSES'));
    cpSync(join(REPO_ROOT, 'LICENSES', 'MIT.txt'), join(folder, 'LICENSES', 'MIT.txt'));
    writeFileSync(join(folder, '.project.json'), `${JSON.stringify({ publisher: PUBLISHER, name: project, version: PLACEHOLDER, description, license: 'MIT', website, usage: [] }, null, 2)}\n`);
    writeFileSync(join(folder, 'README.md'), `# ${project}\n\nThis version is empty. The next version has the content: ${website}\n`);
    writeFileSync(join(folder, source), `package ${source.replace('.sysml', '')} {\n    doc /* This version is empty. The next version has the content. */\n}\n`);
    for (const args of [['include', '--compute-checksum', source], ['info', 'metamodel', '--set', 'sysml'], ['build']]) {
        const { status, output } = run(sysand, args, { cwd: folder });
        if (status !== 0) fail(`The empty version of ${project} could not be built:\n${output}`);
    }
    return { folder, archive: join(folder, 'output', readdirSync(join(folder, 'output')).find(file => file.endsWith('.kpar'))) };
}

const local = join(homedir(), '.local', 'bin', 'sysand');
const sysand = findBinary('sysand', 'MEMO_SYSAND_BIN') ?? (existsSync(local) ? local : undefined)
    ?? fail('sysand not found: put it on PATH or set MEMO_SYSAND_BIN (https://docs.sysand.com/client/).');

const config = await getJson(`${INDEX}/sysand-index-config.json`);
const root = (config?.index_root ?? INDEX).replace(/\/$/, '');
const projects = [];
for (const { name, source, manifest } of publishedPackages()) {
    if (!source) continue;
    const project = `memo-${name.split('/')[1]}`;
    const versions = (await getJson(`${root}/${PUBLISHER}/${project}/versions.json`))?.versions.map(({ version }) => version);
    projects.push({ project, versions, description: manifest.description, website: manifest.homepage ?? 'https://memoarchitect.com/memo/' });
}
const missing = projects.filter(({ versions }) => !versions);
console.log(`Sysand has ${projects.length - missing.length} of the ${projects.length} projects.`);

if (dryRun) {
    for (const { project } of missing) console.log(`${project}: would be created with an empty version ${PLACEHOLDER}.`);
    console.log(`${missing.length} to create. Nothing was uploaded.`);
    process.exit(0);
}
if (missing.length > 0) {
    const token = process.env.SYSAND_TOKEN || await askToken();
    const env = { ...process.env, SYSAND_CRED_1: `${INDEX}/**`, SYSAND_CRED_1_BEARER_TOKEN: token };
    delete env.SYSAND_TOKEN;
    for (const item of missing) {
        const { folder, archive } = placeholder(sysand, item);
        let status, output;
        // Sysand limits how many uploads it takes in a while.
        for (const minutes of [1, 2, 4, 8, 15, 15, 15, 15, 0]) {
            ({ status, output } = run(sysand, ['publish', '--index', INDEX, '--trusted-publishing', 'never', archive], { env }));
            if (status === 0 || minutes === 0 || !/\(429\)|rate limit/i.test(output)) break;
            console.log(`Sysand takes no more uploads for now. Trying ${item.project} again in ${minutes} min.`);
            await sleep(minutes * 60_000);
        }
        rmSync(folder, { recursive: true, force: true });
        // The index can be a moment behind the uploads, so a project of the last run may still look missing.
        if (status !== 0 && !/already exists/i.test(output)) fail(`Sysand refused ${item.project}:\n${output.trim()}\n\nCorrect what it says and run this again: it goes on from here.`);
        console.log(`✔ ${item.project} exists.`);
    }
}

// A project with only the empty version still waits for its first real one, so its trusted publisher may be missing.
const waiting = projects.filter(({ versions }) => !versions || versions.every(version => version === PLACEHOLDER));
if (waiting.length === 0) { console.log('Every project has a real version. There is nothing to do.'); process.exit(0); }
console.log(`
Add the workflow as trusted publisher to each of these ${waiting.length} projects, before the release is merged.
Sign in on ${INDEX}, open the page, and fill in for GitHub:

    GitHub domain         leave empty
    Repository            memoarchitect/memo
    Repository ID         leave empty
    Workflow filename     publish.yml
    Environment           sysand
`);
for (const { project } of waiting) console.log(`${INDEX}/manage/projects/${PUBLISHER}/${project}/publishers/`);
console.log('\nThen delete the token under Settings → Tokens.');
