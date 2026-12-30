// DHF templates have to be inside the published package.
//
// They lived at `src/compliance/dhf-templates/` — a namespace the V-model
// taxonomy removed — and that directory was absent from the ontology package's
// `files` list. So the templates resolved in a linked sibling workspace and
// shipped to nobody: every installed user's `memo dhf` found an empty template
// set, and no test noticed, because every test runs in the workspace where the
// path happens to exist.
//
// They live under `templates/dhf/` of the layer or discipline that
// writes the document, a directory each package actually publishes. Before 1.3 they
// were in `src/artifacts/templates/dhf/`, the name that finds them in both.

import { describe, it, expect } from 'vitest';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { basename, join } from 'node:path';

import { contentFolders, resolveContentPackageRoot } from '../model/paths.js';
const memoRoot = resolveContentPackageRoot();
const TEMPLATES = 'src/artifacts/templates/dhf';
const STANDARDS = 'src/artifacts/standards';
const available = existsSync(memoRoot);
/** The packages of this repository, with what each one publishes. An entry it does not have itself comes from the repository's root. */
const packages = readdirSync(join(memoRoot, 'packages')).map(name => join(memoRoot, 'packages', name)).filter(dir => existsSync(join(dir, 'package.json')))
    .map(dir => ({ name: basename(dir), files: (JSON.parse(readFileSync(join(dir, 'package.json'), 'utf-8')).files as string[])
        .map(entry => [join(dir, entry), join(memoRoot, entry)].find(path => existsSync(path)) ?? '') }));
const ownersOf = (folder: string) => packages.filter(({ files }) => files.some(entry => entry && `${folder}/`.startsWith(entry))).map(({ name }) => name);

describe.runIf(available)('DHF template packaging', () => {
    it('keeps each package\'s templates with the package, outside the SysML source', () => {
        const owners = contentFolders(TEMPLATES).flatMap(ownersOf);
        expect(owners).toEqual(expect.arrayContaining(['risk', 'cybersecurity', 'human-factors', 'requirements', 'verification', 'implementation', 'architecture', 'assurance']));
        expect(contentFolders(TEMPLATES).filter(folder => folder.includes('/src/'))).toEqual([]);
    });

    it.each([TEMPLATES, STANDARDS])('publishes every directory that holds %s', path => {
        // The check that actually matters: a `files` entry covering the
        // folder. Without one it exists in the repo and not in the tarball.
        const folders = contentFolders(path);
        expect(folders.length).toBeGreaterThan(0);
        for (const folder of folders) {
            expect(ownersOf(folder), folder).toHaveLength(1);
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
