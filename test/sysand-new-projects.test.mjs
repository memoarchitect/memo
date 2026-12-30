import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { chmodSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { basename, join } from 'node:path';
import test from 'node:test';
import { REPO_ROOT, publishedPackages } from '../scripts/lib.mjs';

const projects = publishedPackages().filter(({ source }) => source).map(({ name }) => `memo-${name.split('/')[1]}`);

/** Run the script against an index that has `has` (project to versions), with a `sysand` that only writes down its uploads. */
async function create(args, has) {
    const folder = mkdtempSync(join(tmpdir(), 'memo-sysand-test-'));
    const log = join(folder, 'uploads');
    writeFileSync(log, '');
    const sysand = join(folder, 'sysand');
    writeFileSync(sysand, `#!/usr/bin/env node
const { appendFileSync, mkdirSync, readFileSync, writeFileSync } = require('node:fs');
const args = process.argv.slice(2);
if (args[0] === 'build') { mkdirSync('output'); writeFileSync('output/' + JSON.parse(readFileSync('.project.json', 'utf8')).name + '.kpar', ''); }
if (args[0] === 'publish') appendFileSync(${JSON.stringify(log)}, JSON.stringify({ args, token: process.env.SYSAND_CRED_1_BEARER_TOKEN }) + '\\n');
`);
    chmodSync(sysand, 0o755);
    const server = createServer((request, response) => {
        const project = /^\/memoarchitect\/([^/]+)\/versions\.json$/.exec(request.url)?.[1];
        if (!has[project]) { response.statusCode = 404; return response.end(); }
        response.end(JSON.stringify({ versions: has[project].map(version => ({ version })) }));
    });
    await new Promise(done => server.listen(0, '127.0.0.1', done));
    try {
        const child = spawn(process.execPath, ['scripts/sysand-new-projects.mjs', ...args], {
            cwd: REPO_ROOT, env: { ...process.env, SYSAND_INDEX: `http://127.0.0.1:${server.address().port}`, MEMO_SYSAND_BIN: sysand, SYSAND_TOKEN: 'secret' },
        });
        let output = '';
        for (const stream of [child.stdout, child.stderr]) stream.on('data', data => { output += data; });
        const status = await new Promise(done => child.on('close', done));
        const uploads = readFileSync(log, 'utf8').split('\n').filter(Boolean).map(line => JSON.parse(line));
        return { status, output, uploads };
    } finally { server.close(); rmSync(folder, { recursive: true, force: true }); }
}

test('only the projects Sysand does not have are created, and those without a real version still need the publisher', { skip: process.platform === 'win32' }, async () => {
    const [real, empty, ...others] = projects;
    const { status, output, uploads } = await create([], { [real]: ['1.0.0'], [empty]: ['0.0.0'] });
    assert.equal(status, 0, output);
    assert.deepEqual(uploads.map(({ args }) => basename(args.at(-1), '.kpar')), others);
    assert.ok(uploads.every(({ token }) => token === 'secret'));
    assert.doesNotMatch(output, /secret/);
    const pages = [...output.matchAll(/memoarchitect\/([^/\s]+)\/publishers\//g)].map(([, project]) => project);
    assert.deepEqual(pages, [empty, ...others]);
});

test('a dry run creates no project', { skip: process.platform === 'win32' }, async () => {
    const { status, output, uploads } = await create(['--dry-run'], {});
    assert.equal(status, 0, output);
    assert.equal(uploads.length, 0);
});
