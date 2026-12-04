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
