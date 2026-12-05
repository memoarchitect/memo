import assert from 'node:assert/strict';
import test from 'node:test';
import { byName } from '../scripts/lib/sysml-source.mjs';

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
  assert.equal(features.find((field) => field.name === 'status').declaredBy, 'MemoPart');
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
  const directory = mkdtempSync(join(tmpdir(), 'memo-doc-version-'));
  try {
    const files = ['VERSION', 'package.json', 'pyproject.toml', 'README.md',
      'ontology/memo.package.yaml', 'profile/memo.package.yaml',
      'methodologies/default/memo.package.yaml', 'methodologies/gpca/memo.package.yaml',
      ...['aadl','anatomy','clinical','cloud','container','messaging','ros'].map((name) => `extensions/${name}/memo.package.yaml`),
      'src/methodology/profiles/memo_profiles.sysml', 'docs/index.md', 'docs/release-status.json',
      'docs/how-to/install/npm.md', 'docs/release-notes/index.md'];
    for (const file of files) { mkdirSync(dirname(join(directory, file)), { recursive: true }); writeFileSync(join(directory, file), readFileSync(join(root, file))); }
    writeFileSync(join(directory, 'VERSION'), '0.26.0\n');
    writeFileSync(join(directory, 'docs/release-status.json'), JSON.stringify({publishedVersion:'0.25.0'}));
    execFileSync(process.execPath, [join(root, 'scripts/sync-version.mjs')], { cwd: directory });
    const home = readFileSync(join(directory, 'docs/index.md'), 'utf8');
    assert.match(home, /Documentation version: 0\.26\.0 \(development\)/);
    assert.match(home, /Published npm release: 0\.25\.0/);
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
