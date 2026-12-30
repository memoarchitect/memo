import assert from 'node:assert/strict';
import test from 'node:test';
import { readFileSync } from 'node:fs';
import { basename, join, relative } from 'node:path';
import { byName, root, walk } from '../scripts/lib/sysml-source.mjs';

test('API lists both inline state kinds', () => {
  assert.deepEqual(byName.get('StateKind').enumValues, ['mode', 'logical']);
});

test('API lists every inline evidence kind', () => {
  assert.deepEqual(byName.get('EvidenceKind').enumValues, [
    'testArtifact', 'evidence', 'formativeEvaluation', 'usabilityValidation', 'securityClaim',
  ]);
});

test('API includes quoted module kinds alongside ordinary identifiers', () => {
  assert.deepEqual(byName.get('ModuleKind').enumValues, [
    'item', 'unit', 'package', 'library', 'code', 'firmware',
  ]);
});

test('API includes semantic metadata with its authored short name', () => {
  const metadata = byName.get('DerivesFromMetadata');
  assert.equal(metadata.kind, 'metadata def');
  assert.equal(metadata.shortName, 'derivesFrom');
  assert.match(metadata.signature, /^metadata def <derivesFrom> DerivesFromMetadata/);
});

const { featuresOf, effectiveFeatures } = await import('../scripts/lib/sysml-features.mjs');

test('direct feature extraction ignores metadata, nested bodies and braces in strings', () => {
  const body = `@Identity { :>> label = "not { a feature }"; }
    attribute delay : DurationValue[0..1] default 5 [milli*s];
    part child : Component { attribute nested : String; }
    // attribute fake : Boolean;
    attribute link : String = "https://example.com/a{b}";`;
  const fields = featuresOf(body);
  assert.deepEqual(fields.map((field) => field.name), ['delay', 'child', 'link']);
  assert.equal(fields[0].multiplicity, '0..1');
  assert.equal(fields[0].default, '5 [milli*s]');
  assert.equal(fields[2].default, '"https://example.com/a{b}"');
  assert.equal(featuresOf('attribute period : DurationValue default 5 [milli*s];')[0].multiplicity, '');
});

test('API preserves qualified multiple parents and inherited field contracts', () => {
  assert.deepEqual(byName.get('UseCase').parentNames, ['MemoUseCase', 'UseCases::UseCase']);
  const features = effectiveFeatures('LogicalComponent', byName);
  assert.equal(features.find((field) => field.name === 'realizationStage').multiplicity, '0..1');
  assert.equal(features.find((field) => field.name === 'status').declaredBy, 'MemoElement');
  assert.ok(features.some((field) => field.name === 'responsibility'));
});

test('inherited feature collection keeps independent contracts and deduplicates a diamond', () => {
  const field = (name) => ({ name, type: 'String', multiplicity: '0..1', default: '' });
  const definitions = new Map([
    ['Base', { features: [field('shared')] }],
    ['Left', { parentNames: ['Base'], features: [field('sameName')] }],
    ['Right', { parentNames: ['Base'], features: [field('sameName')] }],
    ['Child', { parentNames: ['Left', 'Right'], features: [{ name: 'shared', default: '"override"' }] }],
  ]);
  const fields = effectiveFeatures('Child', definitions);
  assert.equal(fields.filter((field) => field.name === 'sameName').length, 2);
  assert.equal(fields.filter((field) => field.name === 'shared').length, 1);
  assert.equal(fields.find((field) => field.name === 'shared').multiplicity, '0..1');
});

test('version synchronization updates development and published Home labels together', async () => {
  const { mkdtempSync, mkdirSync, readFileSync, writeFileSync, rmSync } = await import('node:fs');
  const { join, dirname } = await import('node:path');
  const { tmpdir } = await import('node:os');
  const { execFileSync } = await import('node:child_process');
  const { root } = await import('../scripts/lib/sysml-source.mjs');
  const { publishedPackages } = await import('../scripts/lib.mjs');
  const folders = publishedPackages().map(({ folder }) => folder).filter((folder) => folder.startsWith('packages/') && folder !== 'packages/tools');
  const directory = mkdtempSync(join(tmpdir(), 'memo-doc-version-'));
  try {
    const files = ['versions.yaml', 'docs/reference/versions.md', 'package.json', 'packages/tools/package.json', 'pyproject.toml', 'README.md', 'packages/tools/README.md',
      'packages/ontology/memo.package.yaml',
      ...folders.map((name) => `${name}/memo.package.yaml`),
      'src/methodology/profiles/memo_profiles.sysml',
      ...folders.map((name) => `${name}/package.json`), 'docs/index.md', 'docs/release-status.json',
      'docs/how-to/install/npm.md', 'docs/release-notes/index.md'];
    for (const file of files) { mkdirSync(dirname(join(directory, file)), { recursive: true }); writeFileSync(join(directory, file), readFileSync(join(root, file))); }
    writeFileSync(join(directory, 'versions.yaml'), readFileSync(join(root, 'versions.yaml'), 'utf8').replace(/^memo: .*$/m, 'memo: 0.26.0').replace(/^(  extension-clinical: ).*$/m, '$10.25.4'));
    writeFileSync(join(directory, 'docs/release-status.json'), JSON.stringify({publishedVersion:'0.25.0'}));
    execFileSync(process.execPath, [join(root, 'scripts/sync-version.mjs')], { cwd: directory });
    const home = readFileSync(join(directory, 'docs/index.md'), 'utf8');
    assert.match(home, /Documentation version: 0\.26\.0 \(development\)/);
    assert.match(home, /Published npm release: 0\.25\.0/);
    assert.match(readFileSync(join(directory, 'packages/extension-clinical/package.json'), 'utf8'), /"version": "0\.25\.4"/);
    assert.match(readFileSync(join(directory, 'packages/extension-clinical/memo.package.yaml'), 'utf8'), /^version: 0\.25\.4$/m);
    assert.match(readFileSync(join(directory, 'docs/reference/versions.md'), 'utf8'), /\| `extension-clinical` \| 0\.25\.4 \|/);
    execFileSync(process.execPath, [join(root, 'scripts/sync-version.mjs'), '--check'], { cwd: directory });
  } finally { rmSync(directory, { recursive: true, force: true }); }
});

test('calculation parameters include returns and complete expression bodies', () => {
  const fields = featuresOf('in owner : MemoAction[1]; return costs : MoneyValue[0..*] = items->select{ it > 0 };');
  assert.equal(fields[0].direction, 'in');
  assert.equal(fields[0].type, 'MemoAction');
  assert.equal(fields[1].direction, 'return');
  assert.equal(fields[1].multiplicity, '0..*');
  assert.equal(fields[1].default, 'items->select{ it > 0 }');
  assert.deepEqual(byName.get('ActivitiesOf').features.map((field) => field.name), ['owner', 'activities']);
});

test('reference sections cover every base and extension source once in reader order', async () => {
  const { referenceSections, sectionFor } = await import('../scripts/lib/reference-sections.mjs');
  const { records } = await import('../scripts/lib/sysml-source.mjs');
  for (const record of records) {
    assert.equal(referenceSections.filter(({prefix}) => record.relativeSource.startsWith(prefix)).length, 1, record.sourcePath);
    assert.ok(sectionFor(record).guide);
  }
  assert.deepEqual([...new Set(referenceSections.map((section) => section.area))], ['Architecture', 'Assurance', 'Foundations', 'Middleware', 'Extensions']);
  assert.deepEqual(referenceSections.slice(0,5).map((section) => section.title), ['Operational', 'Functional', 'Logical', 'Implementation', 'Realization']);
});

test('extension reference preserves package identity, parents, fields and abstract types', async () => {
  const clinical = byName.get('ClinicalProcedure');
  assert.equal(clinical.record.publicNamespace, 'memo_extension_clinical_procedures');
  assert.equal(clinical.record.sourcePath, 'src/clinical/procedures/memo_clinical_procedures.sysml');
  assert.equal(clinical.record.outputPath, 'extensions/clinical/src/procedures/memo_clinical_procedures.md');
  assert.deepEqual(clinical.parentNames, ['ClinicalUseCase']);
  assert.ok(effectiveFeatures('RosPublisher', byName).some((f) => f.name === 'deliverySemantics' && f.declaredBy === 'MessagingPublisher'));
  assert.equal(byName.get('RosMessage').abstract, true);
  assert.equal(byName.get('RosActionSucceeded').kind, 'state def');
  const { readFileSync } = await import('node:fs');
  const { root, declarationRecords } = await import('../scripts/lib/sysml-source.mjs');
  const descriptions = JSON.parse(readFileSync(root + 'scripts/lib/extension-descriptions.json', 'utf8'));
  for (const declaration of declarationRecords.filter((d) => d.record.relativeSource.startsWith('extensions/'))) {
    const extension = declaration.record.relativeSource.split('/')[1].replace(/^anatomy_.*/, 'anatomy').replaceAll('_', '-');
    const guide = readFileSync(root + `docs/ontology/extensions/${extension}.md`, 'utf8');
    assert.ok(descriptions[declaration.name], declaration.name);
    assert.ok(guide.includes(`id="${declaration.name.toLowerCase()}"`), declaration.name);
  }
});


test('reference prefixes preserve the underlying feature kind and name', () => {
  const features = featuresOf(`abstract ref part adjacentToFeatures : AnatomyEntity[0..*];
    ref item topic : MessagingMessage;
    ref occurrence target : MemoAction[1];`);
  assert.deepEqual(features.map(({name, kind, type, multiplicity}) => ({name, kind, type, multiplicity})), [
    {name:'adjacentToFeatures', kind:'ref part', type:'AnatomyEntity', multiplicity:'0..*'},
    {name:'topic', kind:'ref item', type:'MessagingMessage', multiplicity:''},
    {name:'target', kind:'ref occurrence', type:'MemoAction', multiplicity:'1'},
  ]);
  const anatomy = effectiveFeatures('AnatomyEntity', byName);
  assert.equal(anatomy.find((f) => f.name === 'adjacentToFeatures').type, 'AnatomyEntity');
  assert.equal(effectiveFeatures('MessagingPublisher', byName).find((f) => f.name === 'topic').type, 'MessagingMessage');
});

test('every picture in docs/assets is shown on a page', () => {
  const pages = ['docs', 'overrides'].flatMap((folder) => walk(join(root, folder))).concat(join(root, 'mkdocs.yml'))
    .filter((file) => /\.(md|css|js|html|yml)$/.test(file)).map((file) => readFileSync(file, 'utf8')).join('\n');
  const unused = walk(join(root, 'docs', 'assets')).filter((file) => /\.(svg|png)$/.test(file) && !pages.includes(basename(file)));
  assert.deepEqual(unused.map((file) => relative(root, file)), []);
});
