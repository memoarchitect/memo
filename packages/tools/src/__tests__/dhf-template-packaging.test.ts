// DHF templates have to be inside the published package.
//
// They lived at `src/compliance/dhf-templates/` — a namespace the V-model
// taxonomy removed — and that directory was absent from the ontology package's
// `files` list. So the templates resolved in a linked sibling workspace and
// shipped to nobody: every installed user's `memo dhf` found an empty template
// set, and no test noticed, because every test runs in the workspace where the
// path happens to exist.
//
// They live under `src/artifacts/templates/dhf/` of the layer or discipline that
// writes the document, which is both where the artifacts taxonomy puts document
// templates and a directory each package actually publishes.

import { describe, it, expect } from 'vitest';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';

import { contentFolders, resolveContentPackageRoot } from '../model/paths.js';
const memoRoot = resolveContentPackageRoot();
const TEMPLATES = 'src/artifacts/templates/dhf';
const STANDARDS = 'src/artifacts/standards';
const available = existsSync(memoRoot);
/** The `files` list of the package that a content folder is in. */
const published = (folder: string, path: string): string[] =>
    JSON.parse(readFileSync(join(folder.slice(0, -path.length), 'package.json'), 'utf-8')).files;

describe.runIf(available)('DHF template packaging', () => {
    it('keeps each package\'s templates under the artifacts taxonomy', () => {
        const owners = contentFolders(TEMPLATES).map(folder => folder.slice(0, -TEMPLATES.length - 1).split('/').at(-1));
        expect(owners).toEqual(expect.arrayContaining(['risk', 'cybersecurity', 'human-factors', 'requirements', 'verification', 'implementation', 'architecture', 'assurance']));
        expect(readdirSync(join(memoRoot, 'src')).filter(name => !name.endsWith('.sysml'))).toEqual([]);
    });

    it.each([TEMPLATES, STANDARDS])('publishes every directory that holds %s', path => {
        // The check that actually matters: a `files` entry covering the
        // folder. Without one it exists in the repo and not in the tarball.
        const folders = contentFolders(path);
        expect(folders.length).toBeGreaterThan(0);
        for (const folder of folders) {
            expect(published(folder, path).some(entry => path.startsWith(entry.replace(/\/$/, ''))), folder).toBe(true);
        }
    });

    it('lists no path in files that does not exist', () => {
        // `ontology/memo.rendering.yaml` outlived the file the session-3 flip
        // deleted. A stale entry is harmless until it is load-bearing, and
        // there is no reason to find out which one it is.
        const pkg = JSON.parse(readFileSync(join(memoRoot, 'package.json'), 'utf-8'));
        // `stage1/` is written at release by `memo ship-library` and ignored by git,
        // so a checkout has none; that is the one entry allowed to be absent.
        // An entry that starts with `!` leaves files out, so it names nothing that has to exist.
        const missing = (pkg.files as string[])
            .filter(entry => !entry.startsWith('!'))
            .filter(entry => entry !== 'stage1/')
            .filter(entry => !existsSync(join(memoRoot, entry.replace(/\/$/, ''))));
        expect(missing).toEqual([]);
    });
});
