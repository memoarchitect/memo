// ─── memo-sysmlv2 build + portability gate ───────────────────────────────────
//
// Builds the MEMO ontology — carrying native `constraint def` / `requirement def` bodies — into KerML Project
// Archives (.kpar) using the EXTERNAL, conformant SysML v2 tool Sensmetry `sysand`. A clean build with zero
// `error:` lines proves the ontology is portable content, not engine config.
//
// Independently round-tripped projects: the ontology, the default methodology, and EACH extension as its own
// KPAR. An extension is ontology — a reusable package that specializes the base — and is shipped, versioned
// and depended on by itself. If an extension does not build and resolve against only what it declares, the
// extension point is not real, and the build is where that has to show. An extension's usage is the base plus
// the OTHER extensions it imports, read from its own `import memo_extension_<name>` lines.
//
// Reproduce:  node scripts/build-kpar.mjs   (or: pnpm run build)
// Requires:   sysand on PATH or MEMO_SYSAND_BIN (https://docs.sysand.org/)
// ─────────────────────────────────────────────────────────────────────────────

import { cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join } from 'node:path';
import {
    ERROR_LINE, MEMO_VALIDATOR, REPO_ROOT, findBinary, resolveMemoCli, run, toolchainCheck, walk, zipEntryNames,
} from './lib.mjs';

const PUBLISHER = 'memoarchitect';
const version = JSON.parse(readFileSync(join(REPO_ROOT, 'package.json'), 'utf8')).version;
const pkgDescription = JSON.parse(readFileSync(join(REPO_ROOT, 'package.json'), 'utf8')).description;

const sysandUsage = (name, ver = version) => ({
    resource: `pkg:sysand/${PUBLISHER}/${name}`,
    versionConstraint: `^${ver}`,
});
const normalizeExtName = (ext) => `memo-extension-${ext.replace(/_/g, '-')}`;

const projects = [
    {
        proj: '.',
        name: 'memo-ontology',
        license: 'MIT AND CC-BY-ND-4.0',
        description: pkgDescription,
        website: 'https://memoarchitect.com/memo/',
        bundleAadl: true,
        usage: [],
    },
    {
        proj: 'src/methodology',
        name: 'memo-methodology-default',
        description: 'Default MEMO medical-device modeling methodology (layers, profiles, workflow gates, and rules).',
        website: 'https://memoarchitect.com/memo/',
        usage: [sysandUsage('memo-ontology')],
    },
];

const extensionsRoot = join(REPO_ROOT, 'extensions');
const extensionDirs = existsSync(extensionsRoot)
    ? readdirSync(extensionsRoot, { withFileTypes: true })
        .filter(entry => entry.isDirectory() && existsSync(join(extensionsRoot, entry.name, 'src')))
        .map(entry => entry.name)
        .sort()
    : [];

// Resolve inter-extension dependencies and sort topologically so publish-order.txt
// publishes dependencies before dependents (e.g. anatomy before clinical).
const extDeps = new Map();
for (const ext of extensionDirs) {
    const dir = join(extensionsRoot, ext);
    const deps = [];
    for (const other of extensionDirs) {
        if (other === ext) continue;
        // `import memo_extension_<other>` or `memo_extension_<other>_<sub>`.
        const importsOther = new RegExp(`import memo_extension_${other}(_[a-z_]+)?(::|;)`);
        if (walk(dir).some(file => importsOther.test(readFileSync(join(dir, file), 'utf8')))) {
            deps.push(other);
        }
    }
    extDeps.set(ext, deps);
}
const orderedExtensions = [];
const visited = new Set();
const visitExt = (ext) => {
    if (visited.has(ext)) return;
    visited.add(ext);
    for (const dep of extDeps.get(ext) ?? []) visitExt(dep);
    orderedExtensions.push(ext);
};
for (const ext of extensionDirs) visitExt(ext);

for (const ext of orderedExtensions) {
    const usage = [
        sysandUsage('memo-ontology'),
        sysandUsage('memo-methodology-default'),
        ...(extDeps.get(ext) ?? []).map(dep => sysandUsage(normalizeExtName(dep))),
    ];
    projects.push({
        proj: `extensions/${ext}`,
        name: normalizeExtName(ext),
        website: 'https://memoarchitect.com/memo/',
        usage,
    });
}

const sysand = findBinary('sysand', 'MEMO_SYSAND_BIN');
if (!sysand) {
    console.error('✖ sysand not found — put it on PATH or set MEMO_SYSAND_BIN (https://docs.sysand.org/)');
    process.exit(127);
}

console.log(`── memo-sysmlv2 build: external SysML v2 parse via ${run(sysand, ['--version']).output.trim()} ──`);

let fail = false;
const publishedKpars = [];

for (const { proj, name, usage, version: projectVersion, license: explicitLicense, description: explicitDescription, website, bundleAadl } of projects) {
    const dir = join(REPO_ROOT, proj);
    console.log(`\n▶ ${proj}`);

    // This project's own .sysml files. The ontology build excludes the methodology sources, which are
    // independently round-tripped, and bundles the verbatim upstream sysmlv2-aadl library.
    const sourceRoot = proj === '.' ? join(dir, 'src') : dir;
    const files = walk(sourceRoot, {
        keep: (rel, file) => file.endsWith('.sysml')
            && !(proj === '.' && (rel === 'methodology' || rel.startsWith('methodology/'))),
    }).map(rel => (proj === '.' ? `src/${rel}` : rel));

    const aadlFiles = bundleAadl
        ? walk(join(REPO_ROOT, 'externals', 'sysmlv2-aadl', 'aadl.library'), {
            keep: (_rel, file) => file.endsWith('.sysml'),
        }).map(rel => `externals/sysmlv2-aadl/aadl.library/${rel}`)
        : [];
    const allSources = [...files, ...aadlFiles];
    console.log(`  sources: ${allSources.length} .sysml files`);

    const staging = mkdtempSync(join(tmpdir(), 'memo-kpar-'));
    try {
        for (const source of files) {
            mkdirSync(dirname(join(staging, source)), { recursive: true });
            cpSync(join(dir, source), join(staging, source));
        }
        for (const source of aadlFiles) {
            mkdirSync(dirname(join(staging, source)), { recursive: true });
            cpSync(join(REPO_ROOT, source), join(staging, source));
        }
        // SysAnd resolves the project license from LICENSES/<SPDX-ID>.txt relative to .project.json.
        // MIT packages carry MEMO's MIT.txt plus any bundled/extension-owned licences.
        mkdirSync(join(staging, 'LICENSES'), { recursive: true });
        if (!explicitLicense || explicitLicense.includes('MIT')) {
            cpSync(join(REPO_ROOT, 'LICENSES', 'MIT.txt'), join(staging, 'LICENSES', 'MIT.txt'));
        }
        if (bundleAadl) {
            cpSync(join(REPO_ROOT, 'externals', 'sysmlv2-aadl', 'LICENSES', 'CC-BY-ND-4.0.txt'),
                join(staging, 'LICENSES', 'CC-BY-ND-4.0.txt'));
            cpSync(join(REPO_ROOT, 'externals', 'sysmlv2-aadl', 'NOTICE.md'),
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
        const descriptor = proj !== '.' && existsSync(join(dir, 'memo.package.yaml')) ? readFileSync(join(dir, 'memo.package.yaml'), 'utf8') : '';
        const license = explicitLicense ?? (/^license:\s*(.+)$/m.exec(descriptor)?.[1].trim().replace(/^['"]|['"]$/g, '') ?? 'MIT');
        const description = explicitDescription ?? (/^description:\s*(.+)$/m.exec(descriptor)?.[1].trim().replace(/^['"]|['"]$/g, '') ?? undefined);
        const projectJson = {
            publisher: PUBLISHER,
            name,
            version: projectVersion ?? version,
            ...(description ? { description } : {}),
            license,
            ...(website ? { website } : {}),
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
        publishedKpars.push(`output/kpar/${name}/${kpar}`);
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
// compatibility check, unless another is selected — whether every reference resolves. SCOPE: src + extensions
// + examples, everything MEMO ships: `examples/` reaches users via `memo-architect init --example`.
console.log('── name resolution: memo toolchain check ──');
const cli = resolveMemoCli(REPO_ROOT);
if (!cli) process.exit(127);
const checked = toolchainCheck(cli, REPO_ROOT, ['src', 'extensions', 'examples']);
if (!checked.ok) {
    process.stdout.write(checked.output);
    console.log(`✖ build FAILED — the ${MEMO_VALIDATOR} validator reports a diagnostic validator-exceptions.json does not cover.`);
    process.exit(1);
}
console.log('  ✔ every reference resolves');
console.log('✔ build PASSED — memo-sysmlv2 is portable SysML v2.');
