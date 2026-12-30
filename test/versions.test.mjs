import assert from 'node:assert/strict';
import test from 'node:test';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { ONTOLOGY, SCOPE, dividedPackages, missingMigration, nextVersions, parseNote, parseVersions, releaseNew, releasedVersions, writeVersions } from '../scripts/lib/versions.mjs';
import { compareSysml } from '../scripts/lib/sysml-diff.mjs';

const text = 'memo: 1.4.0 # the set\n\npackages:\n  core: 1.3.0\n  core-more: 1.3.2\n  risk: 1.4.1\n  outside: 1.2.0\n';
const versions = parseVersions(text);
const inside = new Map([[ONTOLOGY, [`${SCOPE}risk`]], [`${SCOPE}risk`, [`${SCOPE}core`]]]);
const note = (levels) => ({ levels: new Map(Object.entries(levels).map(([name, level]) => [SCOPE + name, level])) });
const after = (...notes) => Object.fromEntries([...nextVersions(versions, notes.map(note), inside)].map(([name, version]) => [name.slice(SCOPE.length), version]));

test('versions.yaml is read, and written back with its comments', () => {
  assert.equal(versions.get(ONTOLOGY), '1.4.0');
  assert.equal(writeVersions(text, new Map([[`${SCOPE}core`, '1.3.1']])), text.replace('core: 1.3.0', 'core: 1.3.1'));
  assert.throws(() => parseVersions('memo: 1.4\n'), /not a semantic version/);
  assert.throws(() => parseVersions('packages:\n  core: 1.0.0\n'), /`memo` is missing/);
});

test('only the changed packages move, and MEMO moves with the packages it brings in', () => {
  assert.deepEqual(after({ risk: 'patch' }), { ontology: '1.4.1', risk: '1.4.2' });
  assert.deepEqual(after({ core: 'minor' }, { core: 'patch', risk: 'patch' }), { ontology: '1.5.0', core: '1.4.0', risk: '1.4.2' });
  assert.deepEqual(after({ outside: 'minor' }), { outside: '1.3.0' });
});

test('a breaking change moves every package to the next first number', () => {
  assert.deepEqual(after({ outside: 'major' }), { ontology: '2.0.0', core: '2.0.0', 'core-more': '2.0.0', risk: '2.0.0', outside: '2.0.0' });
});

test('a change note names known packages, a level and what a project notices', () => {
  const parse = (body) => parseNote(body, 'changes/x.md', versions);
  assert.deepEqual([...parse('---\nrisk: minor\n---\nA new rule.\n').levels], [[`${SCOPE}risk`, 'minor']]);
  assert.throws(() => parse('---\nrisky: minor\n---\nText\n'), /no package/);
  assert.throws(() => parse('---\nrisk: big\n---\nText\n'), /patch, minor, major/);
  assert.throws(() => parse('---\nrisk: minor\n---\n'), /says nothing/);
});

test('the check tells a breaking change from an addition and from a comment', () => {
  const model = (body) => [`// Text\npackage p {\n${body}\n}\n`];
  const old = 'part def Pump :> Part { attribute rate : Real; attribute label = "a;{b"; }\nconstraint def PumpRule { attribute severity = Kind::warning; }\nenum def Mode { enum on; enum off; }';
  const compare = (body, available) => compareSysml(model(old), model(body), available);
  const none = { major: [], minor: [], patch: [] };
  assert.deepEqual(compare(old), none);
  assert.deepEqual(compare(`${old} // more`), { ...none, patch: ['comments changed'] });
  assert.deepEqual(compare(`${old}\npart def Valve;`).minor, ['Valve is new']);
  assert.deepEqual(compare(old.replace('attribute rate : Real;', '')).major, ['Pump.rate is gone']);
  assert.deepEqual(compare(old.replace('rate : Real', 'rate : Real[1]')).major, ['Pump.rate is now required']);
  assert.deepEqual(compare(old.replace('enum off;', '')).major, ['Mode.off is gone']);
  assert.deepEqual(compare(old.replace('::warning', '::error')).major, ['PumpRule is now error']);
  assert.deepEqual(compare(old.replace('"a;{b"', '"c"')).minor, ['the model text changed']);
  const moved = old.replace(/enum def.*/, '');
  assert.deepEqual(compare(moved).major, ['p::Mode is gone']);
  // A definition that moved to a package this one brings in is still there, if the old package passes it on.
  const q = ['package q { enum def Mode { enum on; enum off; } }'];
  assert.deepEqual(compare(moved, q).major, ['p::Mode is gone']);
  assert.deepEqual(compare(`public import q::*;\n${moved}`, q).major, []);
  assert.deepEqual(compare(`public import q::Mode;\n${moved}`, q).major, []);
  // It is new in the package that gets it, so neither package can release the move as a patch.
  assert.deepEqual(compareSysml(['package q { }'], q), { ...none, minor: ['Mode is new'] });
  assert.deepEqual(compare(`public import q::*;\n${moved}`, q).minor, ['the model text changed']);
  assert.deepEqual(compareSysml(['package r { part def A; }'], model(old)).major, ['the package r is gone']);
  // A member and a general type can come from a more general definition.
  const lifted = old.replace('attribute rate : Real;', '').replace(':> Part', ':> Base');
  assert.deepEqual(compare(`${lifted}\npart def Base { attribute rate : Real; }`).major, ['Pump is no longer a Part']);
  assert.deepEqual(compare(`${lifted}\npart def Base :> Part { attribute rate : Real; }`).major, []);
});

test('a breaking change needs its migration script', () => {
  const root = mkdtempSync(join(tmpdir(), 'memo-migration-'));
  try {
    const file = 'packages/tools/src/migrations/2.0.0.ts';
    assert.equal(missingMigration(root, versions, false), undefined);
    assert.equal(missingMigration(root, versions, true), file);
    mkdirSync(join(root, 'packages/tools/src/migrations'), { recursive: true });
    writeFileSync(join(root, file), '');
    assert.equal(missingMigration(root, versions, true), undefined);
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
});

test('a package that brings in other MEMO packages needs more than a patch', () => {
  const manifest = (names) => JSON.stringify({ dependencies: Object.fromEntries(names.map(name => [name, '1.2.0'])) });
  const [general, nervous] = [`${SCOPE}extension-anatomy-general`, `${SCOPE}extension-anatomy-nervous`];
  assert.deepEqual(dividedPackages(manifest([general, 'yaml']), manifest([general])), []);
  assert.deepEqual(dividedPackages(manifest([general]), manifest([nervous])), [`it now brings in ${nervous}`, `it no longer brings in ${general}`]);
});

test('a package that is new waits for a release', () => {
  const root = mkdtempSync(join(tmpdir(), 'memo-released-'));
  const text = 'memo: 1.2.1\n\npackages:\n  tools: 1.2.1\n\n# Not released yet.\nnew:\n  core: 1.2.1\n  risk: 1.2.1\n';
  try {
    writeFileSync(join(root, 'versions.yaml'), text);
    assert.deepEqual([...releasedVersions(root).keys()], [ONTOLOGY, `${SCOPE}tools`]);
    assert.equal(parseVersions(text).get(`${SCOPE}risk`), '1.2.1');
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
  assert.equal(releaseNew(text, new Map([[`${SCOPE}core`, '2.0.0']])),
    'memo: 1.2.1\n\npackages:\n  core: 1.2.1\n  tools: 1.2.1\n\n# Not released yet.\nnew:\n  risk: 1.2.1\n');
  const released = releaseNew(text, new Map([[`${SCOPE}core`, '2.0.0'], [`${SCOPE}risk`, '2.0.0']]));
  assert.equal(released, 'memo: 1.2.1\n\npackages:\n  core: 1.2.1\n  risk: 1.2.1\n  tools: 1.2.1\n');
  assert.equal(releaseNew(released, new Map()), released);
});
