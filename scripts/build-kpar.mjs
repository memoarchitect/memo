// ─── memo-sysmlv2 build + portability gate ───────────────────────────────────
//
// Builds the MEMO ontology — carrying native `constraint def` / `requirement def` bodies — into KerML Project
// Archives (.kpar) using the EXTERNAL, conformant SysML v2 tool Sensmetry `sysand`. A clean build with zero
// `error:` lines proves the ontology is portable content, not engine config.
//
// One archive per package: the ontology, each package it brings in, the default methodology, and EACH extension. Each is shipped, versioned
// and depended on by itself, and what it depends on is what its package.json lists. An archive that does not
// resolve against only that is not a package of its own, and the build is where that has to show.
//
// Reproduce:  node scripts/build-kpar.mjs   (or: pnpm run build)
// Requires:   sysand on PATH or MEMO_SYSAND_BIN (https://docs.sysand.org/)
// ─────────────────────────────────────────────────────────────────────────────

import { cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join } from 'node:path';
import {
    ERROR_LINE, MEMO_VALIDATOR, REPO_ROOT, findBinary, publishedPackages, resolveMemoCli, run, toolchainCheck, walk, zipEntryNames,
} from './lib.mjs';
import { readVersions, releasedVersions } from './lib/versions.mjs';

const PUBLISHER = 'memoarchitect';
/** `@memoarchitect/extension-anatomy` on npm is `memoarchitect/memo-extension-anatomy` on Sysand. */
const sysandName = (npmName) => `memo-${npmName.split('/')[1]}`;

const versions = readVersions(REPO_ROOT);
const released = releasedVersions(REPO_ROOT);
const projects = publishedPackages().filter(({ folder }) => existsSync(join(REPO_ROOT, folder, 'memo.package.yaml')) || folder === '.')
    .map(({ folder, name, manifest, dependencies }) => ({
        proj: folder,
        npmName: name,
        name: sysandName(name),
        version: manifest.version,
        license: manifest.license,
        description: manifest.description,
        website: manifest.homepage ?? 'https://memoarchitect.com/memo/',
        bundleAadl: existsSync(join(REPO_ROOT, folder, 'externals', 'sysmlv2-aadl')),
        usage: dependencies.map(dependency => ({
            resource: `pkg:sysand/${PUBLISHER}/${sysandName(dependency)}`,
            // As on npm: the ontology takes exactly the versions it was tested with, any other package a range.
            versionConstraint: `${manifest.dependencies?.[dependency] === 'workspace:*' ? '=' : '^'}${versions.get(dependency)}`,
        })),
    }));

const sysand = findBinary('sysand', 'MEMO_SYSAND_BIN');
if (!sysand) {
    console.error('✖ sysand not found — put it on PATH or set MEMO_SYSAND_BIN (https://docs.sysand.org/)');
    process.exit(127);
}

console.log(`── memo-sysmlv2 build: external SysML v2 parse via ${run(sysand, ['--version']).output.trim()} ──`);

let fail = false;
const publishedKpars = [];
// What each archive holds, kept until every one is checked against the archives it depends on.
const contentsRoot = mkdtempSync(join(tmpdir(), 'memo-kpar-contents-'));

for (const { proj, npmName, name, usage, version, license, description, website, bundleAadl } of projects) {
    const dir = join(REPO_ROOT, proj);
    console.log(`\n▶ ${proj}`);

    // The implementation package's archive also bundles the verbatim upstream sysmlv2-aadl library.
    const files = walk(join(dir, 'src'), { keep: (_rel, file) => file.endsWith('.sysml') }).map(rel => `src/${rel}`);

    const aadlFiles = bundleAadl
        ? walk(join(dir, 'externals', 'sysmlv2-aadl', 'aadl.library'), {
            keep: (_rel, file) => file.endsWith('.sysml'),
        }).map(rel => `externals/sysmlv2-aadl/aadl.library/${rel}`)
        : [];
    const allSources = [...new Set([...files, ...aadlFiles])];
    console.log(`  sources: ${allSources.length} .sysml files`);

    const staging = mkdtempSync(join(tmpdir(), 'memo-kpar-'));
    try {
        for (const source of files) {
            mkdirSync(dirname(join(staging, source)), { recursive: true });
            cpSync(join(dir, source), join(staging, source));
        }
        for (const source of aadlFiles) {
            mkdirSync(dirname(join(staging, source)), { recursive: true });
            cpSync(join(dir, source), join(staging, source));
        }
        for (const source of allSources) {
            mkdirSync(dirname(join(contentsRoot, name, source)), { recursive: true });
            cpSync(join(staging, source), join(contentsRoot, name, source));
        }
        // SysAnd resolves the project license from LICENSES/<SPDX-ID>.txt relative to .project.json.
        // MIT packages carry MEMO's MIT.txt plus any bundled/extension-owned licences.
        mkdirSync(join(staging, 'LICENSES'), { recursive: true });
        for (const name of ['MIT', 'Apache-2.0'].filter(name => license.includes(name))) {
            cpSync(join(REPO_ROOT, 'LICENSES', `${name}.txt`), join(staging, 'LICENSES', `${name}.txt`));
        }
        if (bundleAadl) {
            cpSync(join(dir, 'externals', 'sysmlv2-aadl', 'LICENSES', 'CC-BY-ND-4.0.txt'),
                join(staging, 'LICENSES', 'CC-BY-ND-4.0.txt'));
            cpSync(join(dir, 'externals', 'sysmlv2-aadl', 'NOTICE.md'),
                join(staging, 'NOTICE.md'));
        }
        const ownLicenses = join(dir, 'LICENSES');
        if (proj !== '.' && existsSync(ownLicenses)) {
            for (const file of readdirSync(ownLicenses)) cpSync(join(ownLicenses, file), join(staging, 'LICENSES', file));
        }
        if (proj !== '.' && existsSync(join(dir, 'NOTICE.md'))) {
            cpSync(join(dir, 'NOTICE.md'), join(staging, 'NOTICE.md'));
        }
        if (existsSync(join(dir, 'README.md'))) {
            cpSync(join(dir, 'README.md'), join(staging, 'README.md'));
        }
        if (existsSync(join(REPO_ROOT, 'CHANGELOG.md'))) {
            cpSync(join(REPO_ROOT, 'CHANGELOG.md'), join(staging, 'CHANGELOG.md'));
        }
        const projectJson = {
            publisher: PUBLISHER,
            name,
            version,
            description,
            license,
            website,
            usage,
        };
        writeFileSync(join(staging, '.project.json'), `${JSON.stringify(projectJson, null, 2)}\n`);

        // Index sources in batches: a command line has a length limit, and Windows' is the smallest.
        for (let i = 0; i < allSources.length; i += 100) {
            run(sysand, ['include', '--compute-checksum', ...allSources.slice(i, i + 100)], { cwd: staging });
        }
        // Sysand Index requires an explicit metamodel IRI in .meta.json.
        run(sysand, ['info', 'metamodel', '--set', 'sysml'], { cwd: staging });
        // Build the KPAR — the actual external parse.
        const built = run(sysand, ['build'], { cwd: staging });
        built.output.split('\n').filter(line => line && !line.includes('Including file')).forEach(line => console.log(`  ${line}`));
        if (ERROR_LINE.test(built.output)) { console.log('  ✖ external parse reported errors'); fail = true; continue; }
        const outDir = join(staging, 'output');
        const kpar = existsSync(outDir) ? readdirSync(outDir).find(file => file.endsWith('.kpar')) : undefined;
        if (!kpar) { console.log('  ✖ no .kpar produced'); fail = true; continue; }
        const count = zipEntryNames(join(outDir, kpar)).filter(entry => entry.includes('.sysml')).length;
        console.log(`  ✔ ${basename(kpar)} built — ${count} source files, zero errors`);
        // Archives are build products, so keep them outside every source tree.
        const artifactDir = join(REPO_ROOT, 'output', 'kpar', name);
        mkdirSync(artifactDir, { recursive: true });
        cpSync(join(outDir, kpar), join(artifactDir, kpar));
        // A package that no release has yet is built and checked, and not published.
        if (released.get(npmName) === version) publishedKpars.push(`output/kpar/${name}/${kpar}`);
    } finally {
        rmSync(staging, { recursive: true, force: true });
    }
}

mkdirSync(join(REPO_ROOT, 'output', 'kpar'), { recursive: true });
writeFileSync(join(REPO_ROOT, 'output', 'kpar', 'publish-order.txt'), `${publishedKpars.join('\n')}\n`);

console.log('');
if (fail) {
    console.log('✖ build FAILED — ontology does not parse cleanly in external tool.');
    process.exit(1);
}

// ─── Name resolution gate ────────────────────────────────────────────────────
// `sysand build` packages files; it does NOT resolve names. So the build asks the validator — SysIDE, the
// compatibility check, unless another is selected — whether every reference resolves. SCOPE: the packages
// and the examples, everything MEMO ships: `examples/` reaches users via `memo init --example`.
console.log('── name resolution: memo toolchain check ──');
const cli = resolveMemoCli(REPO_ROOT);
if (!cli) process.exit(127);
const checked = toolchainCheck(cli, REPO_ROOT, ['src', ...projects.map(({ proj }) => proj).filter(proj => proj.startsWith('packages/')), 'methodologies', 'extensions', 'examples']);
if (!checked.ok) {
    process.stdout.write(checked.output);
    console.log(`✖ build FAILED — the ${MEMO_VALIDATOR} validator reports a diagnostic validator-exceptions.json does not cover.`);
    process.exit(1);
}
console.log('  ✔ every reference resolves');

// The check above sees the whole repository. Sysand checks one archive with its declared usages, so a name
// from an archive that is not among them has to show here, before the release.
console.log('── each archive with only what it depends on ──');
const usagesOf = new Map(projects.map(({ name, usage }) => [name, usage.map(({ resource }) => resource.split('/').pop())]));
const dependenciesOf = (name, found = new Set()) => {
    for (const dep of usagesOf.get(name) ?? []) {
        if (!found.has(dep)) { found.add(dep); dependenciesOf(dep, found); }
    }
    return [...found];
};
let incomplete = false;
for (const { name, bundleAadl } of projects) {
    // The AADL library is not ours and its licence allows no changed copy, so it is read as a library and its
    // own findings are left out: Sysand reports its eight `standard library package` declarations until its
    // authors change them.
    const aadl = bundleAadl ? [join(contentsRoot, name, 'externals', 'sysmlv2-aadl', 'aadl.library')] : [];
    // No library is still an explicit choice: without one, MEMO Tools would add the ontology beside it.
    const none = join(contentsRoot, 'no-library');
    mkdirSync(none, { recursive: true });
    const libraries = [...aadl, ...dependenciesOf(name).map(dep => join(contentsRoot, dep))];
    const result = toolchainCheck(cli, join(contentsRoot, name), ['.'], { libraries: libraries.length ? libraries : [none] });
    if (result.ok) { console.log(`  ✔ ${name}`); continue; }
    process.stdout.write(result.output);
    console.log(`  ✖ ${name} does not resolve against what it depends on`);
    incomplete = true;
}
rmSync(contentsRoot, { recursive: true, force: true });
if (incomplete) process.exit(1);
console.log('✔ build PASSED — memo-sysmlv2 is portable SysML v2.');
