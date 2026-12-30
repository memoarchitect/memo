import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { existsSync, mkdtempSync, readFileSync, readdirSync, rmSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { dirname, join } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';
import { deflateRawSync, gunzipSync } from 'node:zlib';
import test from 'node:test';
import { packPackage, publishedPackages } from '../scripts/lib.mjs';
import { subjectPath } from '../scripts/lib/layout.mjs';
import { readVersions } from '../scripts/lib/versions.mjs';

const root = dirname(dirname(fileURLToPath(import.meta.url)));
const read = (...parts) => readFileSync(join(root, ...parts), 'utf8');
const packageVersion = JSON.parse(read('package.json')).version;

// The generated FMA classes (src/anatomy/*/fma) have a test of their own.
const walkSysml = (dir) => readdirSync(join(root, dir), { withFileTypes: true }).flatMap((entry) =>
  entry.isDirectory() ? ['node_modules', 'fma'].includes(entry.name) ? [] : walkSysml(join(dir, entry.name)) : entry.name.endsWith('.sysml') ? [join(dir, entry.name)] : []);

// `src/` holds the source of every package, in a folder for each. `subjectPath` gives a file's path in the `memo::` tree.
const SEPARATE = /^src\/(?:methodology|clinical|anatomy)\//;
const isClinicalPart = (file) => /^src\/clinical\/(?:enumerations|relationships|rules|viewpoints|modeling_steps)\//.test(file);
const walkOntology = () => walkSysml('src').filter((file) => !SEPARATE.test(file));
const subjects = new Map([...walkOntology(), ...walkSysml('src/clinical')].map((file) => [subjectPath(file.slice('src/'.length)), file]));
/** Whether the ontology has this file or folder in its `memo::` tree. The clinical package adds to that tree too. */
const inOntology = (...parts) => [...subjects.keys()].some((path) => path === parts.join('/') || path.startsWith(`${parts.join('/')}/`));
const readOntology = (...parts) => {
  const file = subjects.get(parts.join('/'));
  assert.ok(file, `no package has ${parts.join('/')}`);
  return read(file);
};
/** The packages of the ontology's layers, disciplines and what they share. */
const contentPackages = publishedPackages().filter(({ source, folder }) => source && folder !== '.' && !SEPARATE.test(`${source}/`)).map(({ folder }) => folder.split('/')[1]).sort();

const matchingBrace = (source, openingBrace) => {
  let depth = 1;
  for (let index = openingBrace + 1; index < source.length; index += 1) {
    if (source[index] === '{') depth += 1;
    if (source[index] === '}') depth -= 1;
    if (depth === 0) return index;
  }
  throw new Error('unbalanced package body in memo.sysml');
};

const namespaceMembers = (source) => {
  const members = [];
  const clean = source.replace(/\/\/.*$/gm, '');
  let cursor = 0;
  while (cursor < clean.length) {
    const remainder = clean.slice(cursor);
    const token = remainder.match(/\b(package\s+([A-Za-z_]\w*)\s*\{|alias\s+([A-Za-z_]\w*)\s+for\s+([A-Za-z_]\w*)\s*;)/);
    if (!token) break;
    cursor += token.index;
    if (token[2]) {
      const openingBrace = clean.indexOf('{', cursor);
      const closingBrace = matchingBrace(clean, openingBrace);
      members.push({ kind: 'package', name: token[2], body: clean.slice(openingBrace + 1, closingBrace) });
      cursor = closingBrace + 1;
    } else {
      members.push({ kind: 'alias', name: token[3], target: token[4] });
      cursor += token[0].length;
    }
  }
  return members;
};

test('manifest declares its packages and content-owned init values', () => {
  const manifest = read('memo.manifest.yaml');
  for (const expected of [
    'manifest: 1',
    '"@memoarchitect/ontology": ./packages/ontology',
    '"@memoarchitect/methodology-default": ./packages/methodology-default',
    'defaultExtends: "@memoarchitect/methodology-default"',
    'rootImport: "memo"',
    'template: ./templates/default',
    'standard-sysml-diagrams: ./examples/sysml-diagram-samples',
    'ros-mobile-robot: ./examples/ros-mobile-robot',
    'clinical: ./packages/extension-clinical',
    'anatomy: ./packages/extension-anatomy',
  ]) assert.match(manifest, new RegExp(expected.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')));
});

test('logical package descriptors contain identity/location only and no .project.json', () => {
  const packages = { 'packages/ontology': 'ontology', 'packages/methodology-default': 'methodology-default' };
  for (const [pkg, name] of Object.entries(packages)) {
    const descriptor = read(pkg, 'memo.package.yaml');
    assert.match(descriptor, /^name:/m);
    assert.match(descriptor, new RegExp(`^version: ["']?${readVersions(root).get(`@memoarchitect/${name}`)}["']?$`, 'm'));
    assert.doesNotMatch(descriptor, /^(?:type|extends|usage|ontologies|methodology|modules):/m);
    assert.equal(existsSync(join(root, pkg, '.project.json')), false);
  }
});

test('published content contains no SysAnd project descriptors', () => {
  assert.equal(existsSync(join(root, '.project.json')), false);
});

test('compiled and generated output is ignored', () => {
  for (const generatedPath of [
    'output/kpar/memo-ontology/example.kpar',
    'src/example/output/example.kpar',
    'src/example/.meta.json',
    'build/native/example.o',
    `dist/memo_ontology-${packageVersion}-py3-none-any.whl`,
    'site/index.html',
    '__pycache__/module.pyc',
    '.pytest_cache/state',
    'coverage/index.html',
  ]) {
    assert.doesNotThrow(() => execFileSync('git', ['check-ignore', '--no-index', '-q', generatedPath], {
      cwd: root,
    }), `${generatedPath} must be ignored`);
  }
  assert.throws(() => execFileSync('git', ['check-ignore', '--no-index', '-q', 'src/foundation/core/rules/coverage/coverage_rules.sysml'], {
    cwd: root,
  }), 'the ontology coverage namespace must not be ignored');
});

test('the ontology, the methodology and each extension are npm packages of their own', () => {
  const packages = new Map(publishedPackages().map((item) => [item.name, item]));
  const versions = readVersions(root);
  assert.deepEqual([...packages.keys()].sort(), [
    '@memoarchitect/architecture', '@memoarchitect/assurance', '@memoarchitect/core', '@memoarchitect/cybersecurity',
    '@memoarchitect/diagrams', '@memoarchitect/documents',
    '@memoarchitect/extension-anatomy',
    '@memoarchitect/extension-anatomy-base',
    '@memoarchitect/extension-anatomy-body-regions',
    '@memoarchitect/extension-anatomy-cardiovascular',
    '@memoarchitect/extension-anatomy-digestive',
    '@memoarchitect/extension-anatomy-endocrine',
    '@memoarchitect/extension-anatomy-general',
    '@memoarchitect/extension-anatomy-integumentary',
    '@memoarchitect/extension-anatomy-musculoskeletal',
    '@memoarchitect/extension-anatomy-nervous',
    '@memoarchitect/extension-anatomy-reproductive',
    '@memoarchitect/extension-anatomy-respiratory',
    '@memoarchitect/extension-anatomy-urinary',
    '@memoarchitect/extension-clinical',
    '@memoarchitect/functional', '@memoarchitect/human-factors', '@memoarchitect/implementation', '@memoarchitect/logical',
    '@memoarchitect/methodology-default', '@memoarchitect/ontology', '@memoarchitect/operational', '@memoarchitect/realization',
    '@memoarchitect/requirements', '@memoarchitect/risk', '@memoarchitect/standards', '@memoarchitect/tools', '@memoarchitect/verification',
  ]);
  for (const { name, folder, manifest, dependencies } of packages.values()) {
    assert.equal(manifest.version, versions.get(name), `${name} has its version from versions.yaml`);
    assert.equal(manifest.version.split('.')[0], packageVersion.split('.')[0], `${name} shares the first number`);
    if (name === '@memoarchitect/ontology') continue;
    assert.ok(existsSync(join(root, folder, 'README.md')), `${name} needs a README, which npm and Sysand show`);
    if (name === '@memoarchitect/tools') continue;
    assert.match(read(folder, 'memo.package.yaml'), new RegExp(`^name: '${name}'$`, 'm'), `${name} has one name everywhere`);
  }
  // Only what a package imports, and all of it: `scripts/build-kpar.mjs` resolves each one against its dependencies alone.
  const short = (name) => packages.get(`@memoarchitect/${name}`).dependencies.map((each) => each.split('/')[1]).sort();
  // The ontology is every layer, every discipline and what they share, with clinical. It leaves the anatomy of the body
  // systems out: a project adds the ones it uses.
  assert.deepEqual(short('ontology'), [...contentPackages, 'extension-anatomy-base', 'extension-clinical'].sort());
  assert.deepEqual(short('extension-clinical'), ['extension-anatomy-base', 'operational']);
  assert.deepEqual(short('extension-anatomy-base'), ['core']);
  assert.deepEqual(short('core'), []);
  // Each layer builds on the one before it, and no layer on a discipline. Nothing builds on the ontology that it brings in.
  const basics = ['core', 'diagrams', 'documents', 'standards'];
  const layers = ['operational', 'functional', 'logical', 'implementation', 'realization'];
  const all = (name, found = new Set()) => { for (const each of short(name)) if (!found.has(each)) { found.add(each); all(each, found); } return found; };
  for (const name of basics) for (const each of all(name)) assert.ok(basics.includes(each), `${name} builds on ${each}`);
  layers.forEach((name, at) => assert.deepEqual([...all(name)].sort(), [...basics, ...layers.slice(0, at)].sort(), `${name} builds on the layers before it`));
  assert.deepEqual([...all('architecture')].sort(), [...basics, ...layers].sort(), 'the architecture package spans the layers');
  for (const name of ['architecture', 'requirements', 'risk', 'cybersecurity', 'human-factors', 'verification']) assert.ok(all('assurance').has(name), `assurance spans ${name}`);
  for (const name of short('ontology')) assert.ok(!all(name).has('ontology'), `${name} builds on the ontology`);
  assert.ok(!all('ontology').has('methodology-default'), 'the methodology is not part of the ontology');
});

test('one import of `memo` brings in no body system of the anatomy', () => {
  // Every class of a body system would be loaded by every model, which is what made MEMO 1.2.0 freeze.
  const imports = new Map();
  for (const file of execFileSync('git', ['ls-files', '-z', '--cached', '--others', '--exclude-standard', 'src'], { cwd: root, encoding: 'utf8' }).split('\0').filter((each) => each.endsWith('.sysml') && existsSync(join(root, each)) && !each.includes('/fma/'))) {
    for (const [, name, body] of stripComments(read(file)).matchAll(/^package (\w+) \{([\s\S]*?)^\}/gm)) {
      imports.set(name, [...body.matchAll(/\b(memo_\w+)\b/g)].map(([, used]) => used));
    }
  }
  const reached = new Set(['memo']);
  for (const name of reached) for (const used of imports.get(name) ?? []) reached.add(used);
  assert.ok(reached.size > 100, 'the imports of `memo` are followed');
  assert.deepEqual([...reached].filter((name) => name.startsWith('memo_extension_anatomy') && name !== 'memo_extension_anatomy_vocabulary'), []);
});

test('the ontology declares nothing itself, its packages name no extension, and one import brings the methodology in', () => {
  for (const file of ['src/memo.sysml']) assert.doesNotMatch(stripComments(read(file)), /\bdef\b|\bprivate import memo/, `${file} only brings packages together`);
  for (const file of walkOntology().filter((each) => each !== 'src/memo.sysml')) {
    assert.doesNotMatch(stripComments(read(file)), /\bmemo_(?:namespace_)?(?:methodology|extension)/, `${file} names a package it does not depend on`);
  }
  const facade = read('src', 'methodology', 'memo_methodology.sysml');
  const own = walkSysml('src/methodology').flatMap((file) =>
    [...read(file).matchAll(/^package\s+(memo_methodology_\w+)/gm)].map(([, name]) => name));
  for (const name of ['definitions', 'profiles']) {
    assert.ok(own.includes(`memo_methodology_${name}`));
    assert.match(facade, new RegExp(`public import memo_methodology_${name}::\\*;`));
  }
});

test('src holds SysML only, and packages says which folder of it each package takes', () => {
  const files = execFileSync('git', ['ls-files', '--cached', '--others', '--exclude-standard', 'src', 'packages'], { cwd: root, encoding: 'utf8' })
    .trim().split('\n').filter((file) => existsSync(join(root, file)) && !file.startsWith('packages/tools/'));
  assert.deepEqual(files.filter((file) => file.startsWith('src/') !== file.endsWith('.sysml')), [], 'SysML is in src, and nothing else is');
  const packages = publishedPackages().filter(({ source }) => source);
  for (const { name, folder, source, manifest } of packages) {
    assert.match(read(folder === '.' ? 'packages/ontology' : folder, 'memo.package.yaml'), /^name: ["']@memoarchitect\//m);
    assert.ok(manifest.files.includes(source.endsWith('.sysml') ? source : `${source}/`), `${name} publishes its source`);
    assert.equal(folder, folder === '.' ? '.' : `packages/${name.split('/')[1]}`, 'a folder has the name of its package');
    if (folder !== '.') assert.equal(manifest.repository.directory, folder);
  }
  // Every source is in one package.
  for (const file of walkSysml('src')) assert.equal(packages.filter(({ source }) => file === source || file.startsWith(`${source}/`)).length, 1, `${file} is in one package`);
});

test('a package is packed with its folder of src, its licences and a descriptor that finds them', () => {
  const directory = mkdtempSync(join(tmpdir(), 'memo-pack-test-'));
  try {
    const item = publishedPackages().find(({ name }) => name === '@memoarchitect/implementation');
    execFileSync('tar', ['-xzf', packPackage(item, directory), '-C', directory]);
    const has = (...parts) => existsSync(join(directory, 'package', ...parts));
    assert.match(readFileSync(join(directory, 'package', 'memo.package.yaml'), 'utf8'), /^sysmlDir: \.\/src\/architecture\/implementation$/m);
    for (const file of ['README.md', 'LICENSES/MIT.txt', 'LICENSES/CC-BY-ND-4.0.txt', 'src/architecture/implementation/memo_architecture_implementation.sysml',
      'externals/sysmlv2-aadl/LICENSE.txt', 'externals/sysmlv2-aadl/aadl.library/AADL.sysml', 'templates/dhf/iec-62304/sad.md']) assert.ok(has(file), `the archive has ${file}`);
    assert.ok(!has('src', 'architecture', 'logical'), 'and no other package\'s source');
    assert.doesNotMatch(readFileSync(join(directory, 'package', 'package.json'), 'utf8'), /workspace:/);
  } finally { rmSync(directory, { recursive: true, force: true }); }
});

test('the two readings of the source layout agree', () => {
  const tools = read('packages', 'tools', 'src', 'model', 'subject-path.ts');
  const scripts = read('scripts', 'lib', 'layout.mjs');
  const rules = (text) => [...text.matchAll(/^ {4}\[\/\^.*$/gm)].map(([rule]) => rule);
  assert.ok(rules(tools).length > 10);
  assert.deepEqual(rules(tools), rules(scripts));
});

test('the manifest template is a complete source project using the public memo import', () => {
  for (const dir of ['default']) {
    const descriptor = read('templates', dir, 'memo.package.yaml');
    assert.match(descriptor, /name: ["']{{name}}["']/);
    assert.doesNotMatch(descriptor, /^(?:type|extends|usage|ontologies|methodology|modules):/m);
    const npmPackage = JSON.parse(read('templates', dir, 'package.json'));
    assert.equal(npmPackage.name, '{{npmName}}');
    assert.equal(npmPackage.private, true);
    assert.deepEqual(npmPackage.dependencies, {
      '@memoarchitect/methodology-default': '{{ontologyVersion}}', '@memoarchitect/ontology': '{{ontologyVersion}}',
    });
    const syside = read('templates', dir, 'syside.toml');
    assert.match(syside, /"model"/);
    assert.match(syside, /"node_modules\/@memoarchitect\/ontology\/src"/);
    assert.match(syside, /"node_modules\/@memoarchitect\/methodology-default\/src"/);
    for (const file of [
      ['assurance', 'requirements', 'requirements.sysml'],
      ['dhf', 'catalog.sysml'],
    ]) assert.match(read('templates', dir, 'model', 'systems', 'product', ...file), /import memo::\*/);
    // The starter declares a System, so it names the packages it needs: the root import is what `--ontology`
    // swaps for another ontology's, and a System is not part of every ontology's root.
    const starter = read('templates', dir, 'model', 'systems', 'product', 'arch', 'logical', 'system.sysml');
    assert.match(starter, /import memo_architecture_logical_structure::\*/);
    assert.match(starter, /part def ProductSystem specializes System/);
  }
});

test('examples are focused, full models live in their own repositories, and src contains no examples', () => {
  assert.equal(inOntology('examples'), false);
  // End-to-end models moved out: memo-gpca-example and memo-surgical-robotics-example.
  for (const moved of ['gpca-pump', 'robot-cell-family', 'robot-platform']) {
    assert.equal(existsSync(join(root, 'examples', moved)), false, `${moved} belongs in its own repository`);
  }
  assert.equal(existsSync(join(root, 'methodologies', 'gpca')), false, 'the GPCA methodology moved with its example');
  const examples = readdirSync(join(root, 'examples')).filter((entry) => !entry.startsWith('.')).sort();
  const expected = [
    'connected-patient-monitor', 'embedded-infusion-pump',
    'functional-logical-physical', 'gastric-bypass-variants', 'infusion-system-ibd', 'ivd-laboratory-system',
    'manual-surgical-instrument', 'nested-architecture-dsm', 'patient-warmer', 'pulse-oximeter', 'reusable-instrument',
    'ros-mobile-robot', 'software-only-medical-device',
    'surgical-closure-workflow', 'surgical-robot', 'sysml-diagram-samples', 'temperature-alarm',
    'ui-screen-regions',
  ];
  assert.deepEqual(examples, expected);
});

// People start from the examples, so each one is set up as a new project is (`templates/default`).
test('every example is a project set up as the template sets one up', () => {
  const layout = /^model\/(?:methodology\/|(?:sos|systems\/[a-z0-9_]+)\/(?:clinical|arch|assurance|dhf|viewpoints)\/)/;
  const published = new Set(publishedPackages().map(({ name }) => name));
  for (const example of readdirSync(join(root, 'examples')).filter((entry) => !entry.startsWith('.'))) {
    const files = execFileSync('git', ['ls-files', '--cached', '--others', '--exclude-standard'], { cwd: join(root, 'examples', example), encoding: 'utf8' })
      .split('\n').filter((file) => file && existsSync(join(root, 'examples', example, file)));
    for (const needed of ['README.md', 'package.json', 'memo.package.yaml', 'model/methodology/project.sysml']) assert.ok(files.includes(needed), `${example} needs ${needed}`);
    assert.deepEqual(files.filter((file) => file.startsWith('model/') && !layout.test(file)), [], `${example} keeps its model in the template's folders`);
    assert.deepEqual(files.filter((file) => /^(?:memo_packages|\.memo|\.sysand|node_modules)\//.test(file)), [], `${example} holds no copied or generated package`);

    // It lists the packages it uses, and no other.
    const text = stripComments(files.filter((file) => file.endsWith('.sysml')).map((file) => read('examples', example, file)).join('\n'));
    const used = new Set(['@memoarchitect/ontology']);
    if (/\bmemo_methodology/.test(text)) used.add('@memoarchitect/methodology-default');
    for (const [, name] of text.matchAll(/\bmemo_extension_(anatomy)/g)) used.add(`@memoarchitect/extension-${name.replace('_', '-')}`);
    const { dependencies } = JSON.parse(read('examples', example, 'package.json'));
    assert.deepEqual(Object.keys(dependencies).filter((name) => published.has(name)).sort(), [...used].sort(), `${example} lists the packages it uses`);
  }
});

test('ontology namespace facade references no example packages', () => {
  const facade = read('src', 'memo.sysml');
  assert.doesNotMatch(facade, /memo_examples/);
});

test('use cases use one standard type with a context kind, and two level types', () => {
  const useCases = readOntology('architecture', 'operational', 'use_cases', 'memo_use_cases.sysml');
  assert.match(useCases, /use case def UseCase/);
  assert.match(readOntology('architecture', 'operational', 'clinical', 'memo_clinical_levels.sysml'), /use case def ClinicalUseCase :> UseCase/);
  assert.match(useCases, /use case def OperationalUseCase :> UseCase/);
  assert.match(useCases, /attribute useCaseKind : UseCaseKind/);
  assert.doesNotMatch(useCases, /(?:Service|Manufacturing|Development|Medical)UseCase/);
});

test('logical hierarchy declares recursive system containment explicitly', () => {
  const hierarchy = readOntology(
    'architecture', 'logical', 'structure', 'memo_logical_structure.sysml',
  );
  assert.match(hierarchy, /part constituentSystemOfSystems : SystemOfSystems\[0\.\.\*\];/);
  assert.match(hierarchy, /part constituentSystem : System\[0\.\.\*\];/);
  assert.match(hierarchy, /part system : System\[0\.\.\*\];/);
  assert.match(hierarchy, /part subsystem : Subsystem\[0\.\.\*\];/);
  assert.match(hierarchy, /part component : LogicalComponent\[0\.\.\*\];/);
});

test('source paths and backing package names remain aligned', () => {
  const expectations = {
    'src/core/dimensions/dimensions.sysml': 'memo_core_dimensions',
    'src/core/terminology/terminology.sysml': 'memo_core_terminology',
    'src/architecture/operational/context/actors/memo_actors.sysml': 'memo_architecture_operational_context_actors',
    'src/architecture/description/memo_architecture_description.sysml': 'memo_architecture_description',
    'src/architecture/operational/context/use_context/memo_use_context.sysml': 'memo_architecture_operational_context_use_context',
    'src/assurance/requirements/needs/memo_needs.sysml': 'memo_assurance_requirements_needs',
    'src/architecture/operational/use_cases/memo_use_cases.sysml': 'memo_architecture_operational_use_cases',
    'src/architecture/operational/activities/memo_activities.sysml': 'memo_architecture_operational_activities',
    'src/architecture/operational/workflows/memo_workflows.sysml': 'memo_architecture_operational_workflows',
    'src/architecture/operational/scenarios/memo_scenarios.sysml': 'memo_architecture_operational_scenarios',
    'src/assurance/human_factors/memo_human_factors.sysml': 'memo_assurance_human_factors',
    'src/architecture/implementation/ui/memo_ui.sysml': 'memo_architecture_implementation_ui',
    'src/architecture/implementation/software/runtime/memo_software_runtime.sysml': 'memo_architecture_implementation_software_runtime',
    'src/architecture/realization/deployment/memo_deployment.sysml': 'memo_architecture_realization_deployment',
    'src/viewpoints/catalog/memo_viewpoint_catalog_logical.sysml': 'memo_viewpoints_catalog_logical',
    'src/rules/ontology/ontology_invariants_risk.sysml': 'memo_rules_ontology_risk',
    'src/core/enumerations/memo_enumerations_core.sysml': 'memo_core_enumerations_core',
  };
  for (const [file, pkg] of Object.entries(expectations)) {
    const source = readOntology(...file.split('/').slice(1));
    assert.match(source, new RegExp(`^package ${pkg} \\{`, 'm'), `${file} must declare ${pkg}`);
  }
});

test('source modules follow the nested memo namespace layout', () => {
  const namespace = read('src', 'memo.sysml');
  const globalPackages = new Map(namespaceMembers(namespace)
    .filter(({ kind }) => kind === 'package')
    .map((pkg) => [pkg.name, pkg]));
  const assertNamespaceTree = (body, path = []) => {
    for (const member of namespaceMembers(body)) {
      const namespacePath = [...path, member.name];
      const directory = namespacePath.join('/');
      assert.equal(inOntology(directory), true,
        `memo::${namespacePath.join('::')} needs SysML source in ${directory}/`);
      if (member.kind === 'package') assertNamespaceTree(member.body, namespacePath);
      if (member.kind === 'alias') {
        const target = globalPackages.get(member.target);
        assert.ok(target, `${member.target} must resolve to a namespace adapter package`);
        assertNamespaceTree(target.body, namespacePath);
      }
    }
  };
  assertNamespaceTree(globalPackages.get('memo').body);
  for (const legacyDirectory of [
    'activities', 'context', 'scenarios', 'use_cases', 'workflows',
  ]) {
    assert.equal(inOntology(legacyDirectory), false);
  }
  assert.equal(inOntology('assurance', 'verification_validation'), true);
  assert.equal(inOntology('assurance', 'verification'), false);
  for (const discipline of [
    'requirements', 'risk', 'cybersecurity', 'human_factors',
    'verification_validation',
  ]) {
    assert.equal(inOntology('assurance', discipline), true);
  }
  for (const legacyDiscipline of ['needs', 'safety', 'safety_analysis']) {
    assert.equal(inOntology('assurance', legacyDiscipline), false);
  }
  for (const extensionOnlyDirectory of ['clinical_procedures', 'medical_products']) {
    assert.equal(inOntology(extensionOnlyDirectory), false);
  }

  const rootNamespace = namespace.match(/^package memo \{([\s\S]*?)^\}/m)?.[1] ?? '';
  for (const removedRootAlias of ['activities', 'context', 'scenarios', 'use_cases', 'workflows']) {
    assert.doesNotMatch(rootNamespace, new RegExp(`alias ${removedRootAlias}\\b`));
  }
  assert.match(namespace, /package operational \{\s+alias structure/s);
  assert.match(namespace, /package logical \{[\s\S]*alias structure/s);
  assert.match(namespace, /package hardware \{[\s\S]*alias structure/s);
  assert.match(namespace, /package requirements \{[\s\S]*alias needs/s);
  assert.match(namespace, /package risk \{[\s\S]*alias 'analysis'/s);
  assert.doesNotMatch(namespace, /package memo_namespace_artifacts_[a-z_]+ \{\s*\}/);
});

test('migrated names do not reappear in ontology or canonical example', () => {
  const roots = ['src', 'examples'];
  const banned = [
    /\bSemanticLink\b/, /\bLogicalFunction\b/, /\bFunctionalChain\b/,
    /\bArcadiaLayerKind\b/, /\barchLayer\b/, /\bRiskBeforeMitigation\b/,
    /\bRiskAfterMitigation\b/, /\bRiskControl\b/,
  ];
  const walk = (dir) => readdirSync(join(root, dir), { withFileTypes: true }).flatMap((entry) =>
    entry.isDirectory() ? entry.name === 'fma' ? [] : walk(join(dir, entry.name)) : entry.name.endsWith('.sysml') ? [join(dir, entry.name)] : []);
  for (const dir of roots) {
    for (const file of walk(dir)) {
      const source = read(file);
      for (const pattern of banned) assert.doesNotMatch(source, pattern, `${file} contains banned name ${pattern}`);
    }
  }
});

test('ISO 14971 concepts are dedicated ontology elements', () => {
  const operational = readOntology('architecture', 'operational', 'structure', 'memo_operational.sysml');
  const risk = readOntology('assurance', 'risk', 'memo_risk.sysml');
  assert.match(operational, /\brequirement def IntendedUse\b/);
  assert.match(risk, /\bpart def ReasonablyForeseeableMisuse\b/);
  for (const type of [
    'SafetyRelatedCharacteristic', 'HazardCause', 'Hazard', 'SequenceOfEvents',
    'HazardousSituation', 'Harm', 'Risk', 'RiskControlMeasure', 'ResidualRisk',
    'Benefit', 'OverallResidualRiskEvaluation',
  ]) {
    assert.match(risk, new RegExp(`\\b(?:part|item) def ${type}\\b`), `${type} must be a dedicated element`);
  }
});

test('the memo root exports the public domain packages', () => {
  const library = read('src', 'memo.sysml');
  assert.equal(inOntology('medical_device_library.sysml'), false);
  assert.doesNotMatch(library, /memo_medical_device_library/);
  for (const pkg of [
    'memo_core_dimensions', 'memo_core_terminology', 'memo_architecture_operational_context_actors',
    'memo_architecture_description', 'memo_architecture_operational_context_use_context',
    'memo_assurance_requirements_needs', 'memo_architecture_operational_use_cases',
    'memo_architecture_operational_activities', 'memo_architecture_operational_workflows',
    'memo_architecture_operational_scenarios', 'memo_assurance_human_factors',
    'memo_architecture_implementation_ui', 'memo_architecture_implementation_software_runtime',
    'memo_architecture_realization_deployment',
    'memo_viewpoints_catalog',
  ]) assert.match(library, new RegExp(`public import ${pkg}::\\*;`), `library must export ${pkg}`);
  assert.doesNotMatch(library, /memo_(?:clinical_procedures|medical_products_)/);
});

// ─── Extensions ──────────────────────────────────────────────────────────────
//
// An extension is a way to MODEL, not a sample: a reusable ontology package
// that specializes the base and is selected by a methodology or a project
// binding. So it is a package like any other, and `examples/` holds projects
// that USE an extension. The rules the tests below enforce are written down in
// docs/ontology/extensions/authoring.md; each test enforces the stated rule rather than an
// accident of the current content.

/** `clinical` -> `Clinical`, `ros` -> `Ros`, `cloud` -> `Cloud`. */
const extensionPrefix = (dir) => dir.split(/[-_]/)
  .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
  .join('');

/** Each extension by the name in its SysML packages, `anatomy_nervous`, with its folder in `packages/` and its source. */
const extensionPlaces = new Map([['template', { folder: 'templates/extension', source: 'templates/extension/model' }],
  ...publishedPackages().filter(({ name }) => name.includes('/extension-')).map((item) => [item.name.split('/extension-')[1].replaceAll('-', '_'), item])]);
const extensionDirs = () => [...extensionPlaces.keys()].sort();
/** The extensions. Anatomy is one, in a package per body system (`anatomy_nervous`): their classes and facades are generated. */
const extensions = () => extensionDirs().filter((dir) => !dir.startsWith('anatomy_'));
const extensionSources = (dir) => extensionDirs().filter((each) => each === dir || (dir === 'anatomy' && each.startsWith('anatomy_')))
  .flatMap((each) => walkSysml(extensionPlaces.get(each).source));

/**
 * Comments are prose about the model, not the model. Stripping them is what
 * lets a comment explain `attribute def RosQosProfile` without the collision
 * check reading it as a declaration — which it did, on the first run.
 */
const stripComments = (content) => content
  .replace(/\/\*[\s\S]*?\*\//g, '')
  .replace(/\/\/[^\n]*/g, '');

const DEFINITION_RE = new RegExp(
  '\\b(?:attribute|part|item|action|requirement|use case|port|interface|state|verification'
  + '|connection|allocation|enum|constraint|metadata|view|viewpoint|occurrence|flow)'
  // A metadata def may introduce a short name first: `metadata def <derive> X`.
  + ' def\\s+(?:<[^>]+>\\s+)?([A-Za-z_]\\w*)', 'g');

const definitionNames = (content) => new Set(
  Array.from(stripComments(content).matchAll(DEFINITION_RE), (match) => match[1]));

/** name -> first supertype, for every relation definition in `content`. */
const relationSupertypes = (content) => new Map(Array.from(stripComments(content).matchAll(
  /\b(?:connection|allocation) def\s+([A-Za-z_]\w*)\s*(?::>|specializes)\s*([A-Za-z_][\w:]*)/g,
), (match) => [match[1], match[2].split('::').pop()]));

test('extensions are ontology, not examples', () => {
  assert.equal(existsSync(join(root, 'examples', 'extensions')), false,
    'extensions moved out of examples/; an extension is a modelling mechanism, not a sample');
  assert.ok(extensionDirs().includes('template'), 'the extension skeleton ships');

  // The manifest lists them in their own section, not among the examples.
  const manifest = read('memo.manifest.yaml');
  assert.match(manifest, /^extensions:$/m);
  for (const dir of extensionDirs()) {
    assert.match(manifest, new RegExp(`\\n  ${dir}: \\./${extensionPlaces.get(dir).folder}$`, 'm'),
      `memo.manifest.yaml must list the extension ${dir}`);
  }
  assert.doesNotMatch(manifest, /examples\/extensions/);

  // The ontology's npm package carries the skeleton to copy, and no extension: each is a package of its own.
  const { files } = JSON.parse(read('package.json'));
  assert.deepEqual(files.filter((entry) => /^(?:src|templates)/.test(entry)), ['src/memo.sysml', 'templates/']);
  assert.match(read('scripts', 'build-kpar.mjs'), /toolchainCheck\(cli, REPO_ROOT, \['src', 'externals', 'examples'\]\)/);
});

// The anatomy package's classes are written from the FMA index (scripts/anatomy/generate-fma.mjs, on install).
// What both carry is FMA's, under CC BY 4.0: it must be whole and attributed.
test('the anatomy extension ships every class of a whole, attributed FMA index', () => {
  const index = JSON.parse(gunzipSync(readFileSync(join(root, 'scripts', 'anatomy', 'data', 'fma-index.json.gz'))).toString('utf8'));
  assert.match(index.source.licence, /CC BY 4\.0/);
  assert.ok(index.classes[index.root], 'the root class is in the index');
  for (const [id, [name, parent, home, , relations]] of Object.entries(index.classes)) {
    assert.match(name, /^[A-Za-z]\w*$/, `${id} has a SysML basic name`);
    assert.match(home, /^[a-z][a-z0-9_]*$/, `${id} has a home file`);
    if (id !== index.root) assert.ok(index.classes[parent], `${id}'s parent ${parent} is in the index`);
    for (const [relation, target] of relations) {
      assert.ok(index.relations[relation], `${id} names relation ${relation}, which the index declares`);
      assert.ok(index.classes[target], `${id} names ${target}, which is in the index`);
    }
  }
  const names = Object.values(index.classes).map(([name]) => name);
  assert.equal(new Set(names).size, names.length, 'class names are unique');

  // What MEMO adds is in the index, told apart from FMA's by its id, and names nothing FMA already does.
  const additions = JSON.parse(read('scripts', 'anatomy', 'data', 'additions.json')).classes;
  assert.deepEqual(Object.keys(index.classes).filter((id) => !id.startsWith('fma')).sort(), Object.keys(additions).sort());
  assert.match(index.source.modification, /MEMO's addition, not FMA's/);

  // Every relation the index uses has its feature on AnatomyEntity.
  const vocabulary = read('src', 'anatomy', 'base', 'vocabulary', 'memo_extension_anatomy_vocabulary.sysml');
  assert.match(vocabulary, /CC BY 4\.0/);
  for (const { feature } of Object.values(index.relations)) assert.match(vocabulary, new RegExp(`\\b${feature} :`));

  // Each package holds the classes of its body system, and names only its own and those of the packages it depends on.
  const packages = extensionDirs().filter((dir) => dir.startsWith('anatomy_') && dir !== 'anatomy_base');
  const declared = new Map();
  const homeOf = new Map();
  const texts = new Map();
  for (const dir of packages) {
    const { folder, source, manifest } = extensionPlaces.get(dir);
    assert.ok(manifest.files.includes('LICENSES/CC-BY-4.0.txt'));
    assert.match(read(folder, 'NOTICE.md'), /Foundational Model of Anatomy/);
    assert.match(read(folder, 'memo.package.yaml'), /^license: MIT AND CC-BY-4\.0$/m);
    assert.match(read(folder, 'README.md'), /derived from the \*\*Foundational Model of Anatomy/);
    const fma = join(source, 'fma');
    texts.set(dir, readdirSync(join(root, fma)).map((file) => {
      const text = read(fma, file);
      assert.match(text, /^\/\/ memo:reference-library/, `${file} says that a model uses a few of its classes`);
      assert.match(text, /CC BY 4\.0/, `${file} carries the attribution`);
      for (const [, id, name] of text.matchAll(/^    (?:abstract )?part def <(\w+)> (\w+)/gm)) {
        assert.ok(!declared.has(id), `${id} is declared once`);
        declared.set(id, name);
        homeOf.set(name, dir);
      }
      return text;
    }).join('\n'));
    // Sysand accepts an archive of up to 1 MiB.
    assert.ok(deflateRawSync(texts.get(dir)).length < 900 * 1024, `${dir} fits in a Sysand archive`);
  }
  for (const dir of packages) {
    const allowed = new Set([dir, ...Object.keys(extensionPlaces.get(dir).manifest.dependencies)
      .map((name) => name.split('/extension-')[1]?.replaceAll('-', '_'))]);
    const outside = [...texts.get(dir).matchAll(/^ {4}part def <\w+> \w+ :> (\w+)|^ {8}(?:ref )?part (?::>> )?\w+ : (\w+)/gm)]
      .map(([, parent, target]) => parent ?? target).filter((name) => name !== 'AnatomyEntity' && !allowed.has(homeOf.get(name)));
    assert.deepEqual([...new Set(outside)], [], `${dir} names only classes of the packages it depends on`);
  }
  assert.equal(declared.size, names.length, 'every class is declared, once');
  for (const [id, [name]] of Object.entries(index.classes)) assert.equal(declared.get(id), name);
  assert.doesNotMatch(stripComments(read('src', 'anatomy', 'all', 'anatomy_extension.sysml')), /memo_extension_anatomy_fma/,
    'the facade does not bring all of anatomy into every model that needs the vocabulary');
});

// Each anatomy package is documented by its README and its page: what they say it holds, it holds.
test('every anatomy package has a README and a page whose structures are in it', () => {
  const index = JSON.parse(gunzipSync(readFileSync(join(root, 'scripts', 'anatomy', 'data', 'fma-index.json.gz'))).toString('utf8'));
  const systems = extensionDirs().filter((dir) => dir.startsWith('anatomy_') && dir !== 'anatomy_base').map((dir) => dir.slice('anatomy_'.length));
  for (const system of systems) {
    const count = Object.values(index.classes).filter((each) => each[5] === system).length.toLocaleString('en-US');
    const slug = system.replaceAll('_', '-');
    for (const text of [read('packages', `extension-anatomy-${slug}`, 'README.md'), read('docs', 'ontology', 'extensions', `anatomy-${slug}.md`)]) {
      const rows = [...text.matchAll(/^\| `(\w+)` \| `(\w+)` \|/gm)];
      assert.ok(rows.length >= 8, `${system} lists its main structures`);
      for (const [, name, id] of rows) assert.deepEqual([index.classes[id]?.[0], index.classes[id]?.[5]], [name, system]);
      assert.ok(text.includes(`declares ${count} structures`), `${system} says how many structures it declares: ${count}`);
      assert.match(text, new RegExp(`import memo_extension_anatomy_${system}::\\*;`), `${system} shows how to import it`);
    }
  }
  // The package over all of them references each, and declares nothing.
  const all = read('src', 'anatomy', 'all', 'memo_extension_anatomy_fma.sysml');
  assert.deepEqual([...all.matchAll(/public import memo_extension_anatomy_(\w+)::\*;/g)].map(([, name]) => name).sort(), systems.sort());
  assert.doesNotMatch(all, /\bdef\b/);
});

test('every extension carries an identity-only descriptor and its facade package', () => {
  for (const dir of extensions()) {
    const descriptor = read(extensionPlaces.get(dir).folder, 'memo.package.yaml');
    assert.match(descriptor, dir === 'template' ? /^name:/m : /^name: ["']@memoarchitect\//m);
    assert.doesNotMatch(descriptor, /^(?:type|extends|usage|ontologies|methodology|modules):/m);
    const sources = extensionSources(dir);
    assert.ok(sources.length >= 1, `${dir} needs SysML source`);
    const content = stripComments(sources.map((file) => read(file)).join('\n'));
    assert.match(content, new RegExp(`\\bpackage\\s+memo_extension_${dir}\\s*\\{`), `${dir} needs its facade package`);
    // An extension is selected by importing it. A methodology of its own
    // carried only a list of its packages, which the facade's imports state.
    assert.doesNotMatch(content, /:\s*MethodologyDefinition\b/, `${dir} declares a methodology; its facade selects it`);
  }
  // The clinical extension is the worked example of specializing the base.
  const clinical = read('src', 'clinical', 'procedures', 'memo_clinical_procedures.sysml');
  assert.match(clinical, /use case def ClinicalProcedure :> ClinicalUseCase/);
  // A procedure has a workflow and is not one, and a choice in it is a native variation, not a type.
  assert.doesNotMatch(clinical, /\b(?:ClinicalProcedureWorkflow|ClinicalTechnique|ProcedureOption|ProcedureVariant|InstrumentSet)\b/);
});

// The authoring page, "One import brings an extension in". An extension is
// brought into a project by importing its facade, `memo_extension_<name>`, and
// a public import is what passes packages on: so the facade publicly imports
// every other package the extension ships, and every other extension it
// imports anywhere — the dependency the KPAR build records from those same
// lines. A facade that left one out would leave that package out of every
// project that imports the extension.
const facadeImports = (dir) => {
  const content = stripComments(extensionSources(dir).map((f) => read(f)).join('\n'));
  const facade = content.match(new RegExp(`\\bpackage\\s+memo_extension_${dir}\\s*\\{([\\s\\S]*?)^\\}`, 'm'));
  assert.ok(facade, `the extension ${dir} declares no facade package memo_extension_${dir}`);
  const imports = [...facade[1].matchAll(/^\s*(public|private)\s+import\s+(\w+)::\*;/gm)];
  return {
    content,
    public: imports.filter(([, visibility]) => visibility === 'public').map(([, , pkg]) => pkg).sort(),
  };
};

test('an extension facade publicly imports every package it ships, and the extensions it imports', () => {
  for (const dir of extensions()) {
    const { content, public: publicImports } = facadeImports(dir);
    const own = Array.from(content.matchAll(/\bpackage\s+(\w+)/g), (m) => m[1])
      // All of anatomy is imported by its own name, so that a model that needs the vocabulary only does not take it in.
      .filter((name) => name !== `memo_extension_${dir}` && name !== 'memo_extension_anatomy_fma'
        // The modeling steps are brought in by a methodology, not by the content they are about.
        && !name.startsWith('memo_modeling_steps_'));
    const others = extensions().filter((other) => other !== dir
      // The packages of anatomy-base, which every project has, are imported by name. They do not bring anatomy in.
      && new RegExp(`import memo_extension_${other}(?!_vocabulary)(_[a-z_]+)?(::|;)`).test(content))
      .map((other) => `memo_extension_${other}`);
    if (dir === 'clinical') others.push('memo_extension_anatomy_vocabulary');
    assert.deepEqual(publicImports, [...own, ...others].sort(),
      `the extension ${dir}: its facade must publicly import exactly its own packages and the extensions it imports`);
  }
  // A project never retypes an extension's package names, and an example that
  // uses an extension's definitions brings the extension in: its entrypoint
  // publicly imports the facade, or one whose facade imports it.
  // surgical-closure-workflow used the clinical extension with no selection
  // for it, and nothing said so.
  const dependsOn = new Map(extensions().map((dir) => [dir, facadeImports(dir).public
    .map((pkg) => pkg.match(/^memo_extension_([a-z]+)$/)?.[1]).filter((other) => other && other !== dir)]));
  for (const example of readdirSync(join(root, 'examples'), { withFileTypes: true }).filter((e) => e.isDirectory())) {
    const content = stripComments(walkSysml(join('examples', example.name)).map((f) => read(f)).join('\n'));
    assert.doesNotMatch(content, /"memo_extension_/, `examples/${example.name} names an extension package as a string`);
    const used = extensions().filter((dir) => new RegExp(`import memo_extension_${dir}(_[a-z_]+)?(::|;)`).test(content));
    if (used.length === 0) continue;
    const descriptor = read('examples', example.name, 'memo.package.yaml');
    const entrypoint = stripComments(read('examples', example.name, descriptor.match(/^entrypoint:\s*(\S+)/m)[1]));
    const pending = extensions().filter((dir) => new RegExp(`public import memo_extension_${dir}::\\*;`).test(entrypoint));
    const selected = new Set();
    while (pending.length > 0) {
      const dir = pending.pop();
      if (selected.has(dir)) continue;
      selected.add(dir);
      pending.push(...dependsOn.get(dir));
    }
    for (const dir of used) {
      assert.ok(selected.has(dir),
        `examples/${example.name} uses the ${dir} extension but its entrypoint does not publicly import memo_extension_${dir}`);
    }
  }
});

test('extension definitions collide with neither the base nor each other (D2)', () => {
  // The authoring page, rule 2. Definition names share one flat namespace with
  // the base AND with every other extension, so the prefix is what lets two
  // independent extensions be included in one project.
  const base = definitionNames(walkOntology().map((file) => read(file)).join('\n'));
  const owners = new Map();
  for (const dir of extensions()) {
    const prefix = extensionPrefix(dir);
    const declared = definitionNames(extensionSources(dir).filter((file) => !isClinicalPart(file)).map((f) => read(f)).join('\n'));
    for (const name of declared) {
      assert.ok(!base.has(name), `the extension ${dir} redeclares the base definition ${name}`);
      const other = owners.get(name);
      assert.ok(other === undefined,
        `the extension ${dir} and ${other} both declare ${name}`);
      owners.set(name, dir);
      assert.ok(name.startsWith(prefix),
        `the extension ${dir} declares ${name}, which does not carry the ${prefix} prefix`);
    }
  }
});

test('a relation declared by an extension specializes a base relation (D1)', () => {
  // The authoring page, rule 1. Native constructs come first (ROS uses ports,
  // interfaces, items and flows). When a domain genuinely needs a new
  // relation, it may declare one, but it may not root independently: that
  // would leave it without the identification core and relationship registry.
  //
  // The guard this replaces was `doesNotMatch(clinical, /connection def/)` — a
  // regression check on one example that had hardened into an apparent rule.
  const baseRelations = relationSupertypes(walkOntology().map((file) => read(file)).join('\n'));
  const extensionRelations = relationSupertypes(
    extensionDirs().flatMap((dir) => walkSysml(extensionPlaces.get(dir).source)).map((file) => read(file)).join('\n'));
  for (const [name, supertype] of extensionRelations) {
    // Walk the specialization chain; it must terminate in a base relation.
    const seen = new Set([name]);
    let current = supertype;
    while (current !== undefined && extensionRelations.has(current) && !seen.has(current)) {
      seen.add(current);
      current = extensionRelations.get(current);
    }
    assert.ok(current !== undefined && baseRelations.has(current),
      `${name} roots on ${current ?? 'nothing'}, which is not a base relation`);
  }
});

test('MEMO definitions use their native metaclass wrapper', () => {
  // The standalone SysML activity sample intentionally demonstrates the
  // language without MEMO. Every ontology, extension, and ordinary MEMO
  // example definition must instead specialize a construct-specific root.
  const nativeSample = join('examples', 'sysml-diagram-samples', 'model', 'systems', 'sysml_diagram_samples', 'arch', 'logical', 'sysml_v2_activity_example.sysml');
  const files = [...walkSysml('src'), ...walkSysml('examples')]
    .filter((file) => file !== nativeSample && !file.includes('/.venv/'));
  const roots = new Set([
    'MemoPart', 'MemoAction', 'MemoPort', 'MemoInterface', 'MemoItem',
    'MemoUseCase', 'MemoConstraint', 'MemoRequirementElement',
    'MemoVerificationCase', 'MemoState',
  ]);
  const definition = /^\s*(?:abstract\s+)?(?:part|item|action|port|interface|use case|constraint|requirement|verification|state) def\s+([A-Za-z_]\w*)([^\n]*)/gm;

  for (const file of files) {
    for (const match of read(file).matchAll(definition)) {
      const [, name, declaration] = match;
      if (roots.has(name)) continue;
      assert.match(declaration, /(?:\bspecializes\b|:>)/,
        `${file}: ${name} bypasses its MEMO metaclass wrapper`);
    }
  }
});

test('every MEMO item definition reaches MemoItem', () => {
  const nativeSample = join('examples', 'sysml-diagram-samples', 'model', 'systems', 'sysml_diagram_samples', 'arch', 'logical', 'sysml_v2_activity_example.sysml');
  const files = [...walkSysml('src'), ...walkSysml('examples')]
    .filter((file) => file !== nativeSample && !file.includes('/.venv/'));
  const parents = new Map([['MemoItem', undefined]]);
  const itemDefinition = /^\s*(?:abstract\s+)?item def\s+([A-Za-z_]\w*)\s*(?:(?:specializes|:>)\s*([A-Za-z_]\w*))?/gm;

  for (const file of files) {
    for (const match of read(file).matchAll(itemDefinition)) parents.set(match[1], match[2]);
  }
  for (const name of parents.keys()) {
    if (name === 'MemoItem') continue;
    const seen = new Set([name]);
    let current = parents.get(name);
    while (current !== undefined && current !== 'MemoItem' && !seen.has(current)) {
      seen.add(current);
      current = parents.get(current);
    }
    assert.equal(current, 'MemoItem', `${name} does not specialize MemoItem`);
  }
});

test('the base declares no attribute conditional on an enum value (D3 regression)', () => {
  // Plan §11.2. The regression that slowly rebuilds a god object is an
  // optional attribute documented "set only when <enum> = <value>": a subtype
  // family in disguise, and usually a technology the base has no business
  // asserting. `SoftwareComponent`'s twelve left in session 4.
  //
  // KNOWN AND RECORDED, not a licence to add more:
  //   SoftwareModule — 13 module-kind-conditional attributes, incl. the SOUP
  //   block. Unlike the runtime twelve these are NOT extension material: SOUP
  //   is IEC 62304 §8 and applies to every regulated project, so the fix is a
  //   subtype in the base, not an extension. Recorded here so the count cannot
  //   grow while that change waits.
  const EXEMPT = new Map([['SoftwareModule', 13]]);
  const marker = /^\s*\/\/.*\b(?:set only (?:for|when)|-specific detail)\b/i;
  const offenders = new Map();
  for (const file of walkOntology()) {
    const lines = read(file).split('\n');
    let owner = null;
    let conditional = false;
    for (const line of lines) {
      const definition = line.match(/\b(?:part|item|action|port|connection|allocation) def\s+([A-Za-z_]\w*)/);
      if (definition) { owner = definition[1]; conditional = false; }
      if (marker.test(line)) { conditional = true; continue; }
      if (/^\s*}/.test(line)) conditional = false;
      if (conditional && /^\s*attribute\s+\w+\s*:/.test(line) && owner) {
        offenders.set(owner, (offenders.get(owner) ?? 0) + 1);
      }
    }
  }
  assert.equal(offenders.has('SoftwareComponent'), false,
    'SoftwareComponent carries runtime-kind-conditional attributes again');
  for (const [owner, count] of offenders) {
    assert.ok(EXEMPT.has(owner), `${owner} declares ${count} enum-conditional attribute(s); move them to an extension`);
    assert.ok(count <= EXEMPT.get(owner), `${owner} grew from ${EXEMPT.get(owner)} to ${count} conditional attributes`);
  }
});

test('reference prose avoids inventory counts and removed extension vocabulary', () => {
  const reference = readdirSync(join(root, 'docs', 'reference'), { withFileTypes: true })
    .flatMap((entry) => {
      if (entry.isFile() && entry.name.endsWith('.md')) return [read('docs', 'reference', entry.name)];
      if (entry.isDirectory() && entry.name === 'elements') {
        return readdirSync(join(root, 'docs', 'reference', 'elements'))
          .filter((name) => name.endsWith('.md'))
          .map((name) => read('docs', 'reference', 'elements', name));
      }
      return [];
    })
    .join('\n');
  assert.doesNotMatch(reference, /\b\d+\s+(?:definitions|declarations|rules|source files)\b/);
  assert.doesNotMatch(reference, /medical-products|memo_extension_medical_products/);
});

test('npm pack includes all content and no JavaScript', () => {
  const [pack] = JSON.parse(execFileSync('npm', ['pack', '--dry-run', '--json'], {
    cwd: root,
    encoding: 'utf8',
    env: { ...process.env, npm_config_cache: join(tmpdir(), 'memo-ontology-npm-cache') },
  }));
  const files = pack.files.map(({ path }) => path);
  for (const example of readdirSync(join(root, 'examples'), { withFileTypes: true })) {
    if (!example.isDirectory() || example.name.startsWith('.')) continue;
    const base = `examples/${example.name}`;
    const books = files.filter(path => path.startsWith(`${base}/dashboards/viewpoint-book-`) && path.endsWith('.md'));
    assert.ok(books.length, `${base} needs a packaged book`);
    for (const path of books) {
      const book = JSON.parse(read(path).match(/^viewpoint-book: (.+)$/m)?.[1] ?? 'null');
      assert.ok(book?.systemId && book.chapters?.length, `${path} needs a system and chapters`);
      for (const chapter of book.chapters) {
        const sections = book.sections[chapter];
        assert.ok(sections?.length, `${path} has no sections for ${chapter}`);
        assert.ok(sections.every(id => typeof id === 'string' && id.trim()), `${path} needs explicit view IDs`);
      }
    }
  }
  for (const expected of [
    'memo.manifest.yaml',
    'packages/ontology/memo.package.yaml',
    'templates/extension/memo.package.yaml',
    'templates/extension/model/extension.sysml',
    'templates/default/CODEOWNERS',
    'templates/default/memo.package.yaml',
    'templates/default/package.json',
    'templates/default/syside.toml',
    'templates/default/model/README.md',
    'templates/default/model/methodology/project.sysml',
    'templates/default/model/systems/product/arch/logical/system.sysml',
    'templates/default/model/systems/product/assurance/requirements/requirements.sysml',
    'templates/default/model/systems/product/dhf/catalog.sysml',
    'examples/surgical-robot/model/methodology/project.sysml',
    'examples/sysml-diagram-samples/README.md',
    'src/memo.sysml',
  ]) assert.ok(files.includes(expected), `missing ${expected}`);
  assert.equal(files.some((path) => /\.(?:c|m)?js$/.test(path)), false);
  assert.equal(files.some((path) => path.endsWith('.project.json')), false);
  assert.equal(files.some((path) => path.endsWith('.meta.json') || path.endsWith('.kpar')), false);
  assert.equal(files.some((path) => path.startsWith('src/examples/')), false);
  assert.equal(files.some((path) => /^(?:src|packages)\/(?!ontology\/|memo\.sysml$)/.test(path)), false, 'each is its own package');
});

// A package name is its folder. `src/architecture/logical/structure/` holds
// `memo_architecture_logical_structure`, and a file inside may extend that
// with its own name (`..._structure_wiring`), never depart from it. Layers and
// extensions are selected by package name, and the folder tree is how a reader
// finds them, so the two must not drift: a package that left its folder would
// still resolve, and sit in the wrong layer on disk. Packages are NOT nested,
// and the tools do not resolve by path; this only holds the two in step.
test('every package is named for the folder it lives in', () => {
  const expectedPrefix = (file) => {
    const folders = (path) => path.split('/').slice(0, -1);
    const path = file.slice('src/'.length);
    if (path.startsWith('methodology/')) return ['memo', ...folders(subjectPath(path))].join('_');
    if (path.includes('/modeling_steps/')) return 'memo_modeling_steps';
    if (SEPARATE.test(file) && !isClinicalPart(file)) return `memo_extension_${path.split('/')[0]}`;
    return ['memo', ...folders(subjectPath(path))].join('_');
  };
  // The facade declares the `memo::` namespace and the namespace aliases; it
  // lives at the root and names packages from every folder.
  const exempt = new Set(['src/memo.sysml', 'src/methodology/memo_methodology.sysml']);
  const wrong = [];
  for (const file of walkSysml('src')) {
    if (exempt.has(file)) continue;
    const prefix = expectedPrefix(file);
    for (const [, name] of read(file).matchAll(/^package\s+(\w+)/gm)) {
      if (name !== prefix && !name.startsWith(`${prefix}_`)) wrong.push(`${file}: ${name} (folder says ${prefix})`);
    }
  }
  assert.deepEqual(wrong, [], `packages that do not follow their folder:\n${wrong.join('\n')}`);
});

// A layer is selected by importing it: `public import memo_architecture_logical::*;`
// in a methodology's package. The layer package is a facade that publicly
// imports every package in the layer's namespace — every package whose name
// begins with the layer's name and an underscore — and nothing else, so a
// package added to a layer is selected wherever the layer is, and a facade
// cannot quietly select a neighbour.
test('each architecture layer facade publicly imports exactly the packages in its namespace', () => {
  const declared = new Set(walkOntology().flatMap((file) =>
    [...read(file).matchAll(/^package\s+(\w+)/gm)].map(([, name]) => name)));
  for (const layer of ['operational', 'functional', 'logical', 'implementation', 'realization']) {
    const name = `memo_architecture_${layer}`;
    const source = readOntology('architecture', layer, `${name}.sysml`);
    assert.match(source, new RegExp(`^package ${name} \\{`, 'm'));
    const imported = [...source.matchAll(/^\s*(public|private)\s+import\s+(\w+)::\*;/gm)];
    assert.deepEqual(imported.filter(([, visibility]) => visibility !== 'public').map(([, , pkg]) => pkg), [],
      `${name} selects by public import only`);
    const expected = [...declared].filter((pkg) => pkg.startsWith(`${name}_`)).sort();
    assert.deepEqual(imported.map(([, , pkg]) => pkg).sort(), expected, `${name} imports its namespace`);
    assert.doesNotMatch(source.replace(/\/\/.*$/gm, ''), /\b(part|item|attribute|port|connection|action|constraint|enum)\s+def\b/,
      `${name} declares nothing of its own`);
  }
});

test('external sysmlv2-aadl library carries verbatim upstream files (SHA-256), attribution, and licence', () => {
  const base = join('externals', 'sysmlv2-aadl');
  for (const required of [
    join(base, '.project.json'),
    join(base, 'LICENSE.txt'),
    join(base, 'LICENSES', 'CC-BY-ND-4.0.txt'),
    join(base, 'NOTICE.md'),
  ]) assert.equal(existsSync(join(root, required)), true, `missing ${required}`);
  assert.equal(existsSync(join(root, base, 'local-compat.patch')), false, 'local-compat.patch must not ship');

  assert.match(read(base, 'LICENSE.txt'), /Attribution-NoDerivatives 4\.0 International/);
  assert.match(read(base, 'NOTICE.md'), /d7a4a8a9fdc8ad521f110e3a0137911ef5fa7572/);

  const project = JSON.parse(read(base, '.project.json'));
  assert.equal(project.name, 'sysmlv2-aadl');

  // Exact upstream SHA-256 digests from Systems-Modeling/SysML-v2-AADL-Release
  // @ d7a4a8a9fdc8ad521f110e3a0137911ef5fa7572 (CC BY-ND 4.0 verbatim check).
  const expectedHashes = {
    'AADL.sysml': '79a8715fd99450d5ee8549d3ba8282b8f04ff505399425d12cd7363e69bc0212',
    'AADL_Project.sysml': '6801ecb0c269ad64b40aaa7a4e1287cd5a47b0ae18a4a6c6d40e71a3fa932acc',
    'Base_Types.sysml': '80c4cc796509d782b66f59f1856686b0ebe7a8dcfa81d10f9e3baf833ba1d2da',
    'Communication_Properties.sysml': '01be2b9e686623c05fc01d673dce201627184303bd1e7a21402572f1e5427b73',
    'Data_Model.sysml': 'fb4bb8361292db9de45bb5b3f99cadfa14df92f5e0d5758dec17c81849c03e37',
    'Deployment_Properties.sysml': '95a946d87a3eff61796ad2ff8ef4d267a2c7ba42efef64399cacf4f711f1d934',
    'Memory_Properties.sysml': 'ed7e1bed47fa1a8157892c6e9aaa758b441409167b7cedfa3f3f81c044c30de8',
    'Programming_Properties.sysml': '21550e4fdb4db10b0bb070314b955ba20319f6b1e90fd79a6ef976196d11ac04',
    'Thread_Properties.sysml': '0c4440f8d6dba75a9e262d32a17f14b22983ff38f42cca3c6262a74bdaf604cc',
    'Timing_Properties.sysml': 'c08ef66b7818d088cfcd3acbc1dab81e03b7c2f2a80c38be07934af676cc252e',
    'behavior_properties.sysml': '6c6b24d9d7692ba78ed56df59ef20a4d3aa8b4aca165165cf9fe334729906565',
  };
  const actual = readdirSync(join(root, base, 'aadl.library')).filter(f => f.endsWith('.sysml')).sort();
  assert.deepEqual(actual, Object.keys(expectedHashes).sort());
  for (const [file, digest] of Object.entries(expectedHashes)) {
    const bytes = readFileSync(join(root, base, 'aadl.library', file));
    const sha = createHash('sha256').update(bytes).digest('hex');
    assert.equal(sha, digest, `external AADL file ${file} must remain byte-for-byte verbatim upstream`);
  }
});
