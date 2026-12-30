// ─── The notebooks' model: `memo compile --out` read by memo_model.py ────────
//
// Analysis notebooks read the SysML v2 model through `python/memo_model.py`,
// which runs `memo compile --out` and so follows `toolchain.compiler` like every
// other command. This reads a compiled stage 1 handoff through the document
// `--out` writes and the Python module, with no compiler involved.
//
// The questions MEMO's own kinds answer (`of_kind`, `linked`, `contents`,
// `value`) need a compiled MEMO model, so those run where a compiler is
// configured, and each compiler has to give the same answers.
// ─────────────────────────────────────────────────────────────────────────────

import { execFile, execFileSync, spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { promisify } from 'node:util';
import { describe, expect, it } from 'vitest';
import { compiledModelDocument, COMPILED_MODEL_FORMAT } from '../commands/compile.js';
import { compilerConfigured, EXAMPLES, examplesPresent } from '../testing/compile-source.js';
import type { Stage1Output } from '../stage2/api-model.js';

const handoff = JSON.parse(readFileSync(resolve(__dirname, 'fixtures/stage2/api-model.stage1.json'), 'utf8')) as Stage1Output;
const pythonDir = resolve(__dirname, '../../python');
const python = spawnSync('python3', ['--version']).status === 0 ? 'python3' : undefined;

describe('the compiled model document', () => {
    it('carries the compiler, its documents and index, and each metaclass\'s supertypes', () => {
        const document = compiledModelDocument('example', handoff, '1.0', true, []) as Record<string, any>;
        expect(document.format).toBe(COMPILED_MODEL_FORMAT);
        expect(document.compiler).toBe('example');
        expect(document.documents).toHaveLength(handoff.documents!.length);
        expect(document.supertypes.PartUsage).toEqual(expect.arrayContaining(['ItemUsage', 'OccurrenceUsage', 'Usage', 'Feature', 'Element']));
    });
});

describe.runIf(Boolean(python))('memo_model.py', () => {
    it('reads elements, ownership and subtypes from the compiled model', () => {
        const dir = mkdtempSync(join(tmpdir(), 'memo-model-'));
        try {
            const path = join(dir, 'model.json');
            writeFileSync(path, JSON.stringify(compiledModelDocument('example', handoff, '1.0', true, [])));
            const script = `
import json, sys
sys.path.insert(0, ${JSON.stringify(pythonDir)})
import memo_model
model = memo_model.Model(json.load(open(${JSON.stringify(path)})))
pump = next(e for e in model.elements('PartUsage') if e.qualified_name == 'Model::pump')
print(json.dumps({
    'compiler': model.compiler,
    'documents': model.documents,
    'parts': sorted(e.qualified_name for e in model.elements('PartUsage')),
    'usages': len(model.elements('Usage', include_subtypes=True)),
    'exactUsages': len(model.elements('Usage')),
    'owner': pump.owner.qualified_name,
    'owned': sorted(e.qualified_name or '' for e in pump.owned_elements if e.is_a('Usage')),
    'isFeature': pump.is_a('Feature'),
    'isDefinition': pump.is_a('Definition'),
}))`;
            const result = JSON.parse(execFileSync(python!, ['-c', script], { encoding: 'utf8' }));
            expect(result.compiler).toBe('example');
            expect(result.documents).toEqual(['model.sysml']);
            expect(result.parts).toContain('Model::pump');
            expect(result.parts).toContain('Model::pump::motor');
            expect(result.usages).toBeGreaterThan(result.parts.length);
            expect(result.exactUsages).toBe(0);
            expect(result.owner).toBe('Model');
            expect(result.owned).toContain('Model::pump::motor');
            expect(result.isFeature).toBe(true);
            expect(result.isDefinition).toBe(false);
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    });
});

const toolsRoot = resolve(__dirname, '../..');
const run = promisify(execFile);
const runPython = async (args: string[], cwd: string) => (await run(python!, args, {
    cwd,
    encoding: 'utf8',
    env: { ...process.env, PYTHONPATH: pythonDir, PYTHONDONTWRITEBYTECODE: '1', MEMO_CLI: `"${process.execPath}" "${join(toolsRoot, 'lib/bin/memo.js')}"` },
})).stdout;

const available = Boolean(python) && compilerConfigured && examplesPresent;

describe.runIf(available)('the starter scripts', () => {
    const example = join(EXAMPLES, 'patient-warmer');
    const scripts = available ? readdirSync(join(example, 'analysis')).filter((name) => name.endsWith('.py')) : [];

    // The page that presents the scripts shows these same output files.
    it.concurrent.each(scripts)('%s prints what its output file says', async (script) => {
        const printed = await runPython([join('analysis', script)], example);
        expect(printed).toBe(readFileSync(join(example, 'analysis/expected', script.replace(/\.py$/, '.txt')), 'utf8'));
    }, 300_000);
});

const PROBE = `package query_probe {
    private import memo::*;
    port def SensorBusPort specializes SpiPort;
    part def SensorBoard specializes HardwareAssembly {
        port bus : SensorBusPort;
        part chip : ElectronicComponent { port pins : UartPort; }
    }
    part def FastSensorBoard specializes SensorBoard {
        port :>> bus : SpiControllerPort { attribute :>> maximumBitRateBps = 20 [mega*bit/s]; }
    }
    part rig : HardwareAssembly {
        @MemoIdentity { :>> label = "Test rig"; }
        doc /* Two sensor boards on one bus. */
        part left : SensorBoard;
        part right : FastSensorBoard;
        interface link : PhysicalInterface connect left.bus to right.bus { attribute :>> signalingKind = SignalingKind::digital; }
    }
    part powerSupply : HardwareAssembly { port out24 : ~DcSupplyPort; }
    connection rigSupply : ContainsPart connect rig to powerSupply;
}
`;

describe.runIf(available)('memo_model.py on MEMO kinds', () => {
    it('follows inheritance, redefinition, conjugation, containment and links', async () => {
        const dir = mkdtempSync(join(tmpdir(), 'memo-query-'));
        try {
            mkdirSync(join(dir, 'model'));
            symlinkSync(join(toolsRoot, 'node_modules'), join(dir, 'node_modules'));
            writeFileSync(join(dir, 'memo.package.yaml'), 'name: query-probe\nentrypoint: model/probe.sysml\ninclude: [model]\ntoolchain:\n  packager: internal\n');
            writeFileSync(join(dir, 'model/probe.sysml'), PROBE);
            writeFileSync(join(dir, 'probe.py'), `
import json
import memo_model
model = memo_model.load()
rig = next(e for e in model.of_kind('HardwareAssembly') if e.name == 'rig')
fast = model.of_kind('SpiControllerPort')[0]
link = model.of_kind('PhysicalInterface')[0]
places = lambda kind, **options: sorted(f'{e.owner.name}.{e.name}' for e in rig.contents(kind, **options))
print(json.dumps({
    'label': rig.label, 'unlabelled': fast.label, 'doc': rig.doc.strip(),
    'serial': places('SerialPort'), 'power': places('PowerPort'),
    'nestedPower': places('PowerPort', containment=()),
    'inherited': fast.value('portKind'), 'quantity': fast.value('maximumBitRateBps').is_a('Expression'),
    'unset': fast.value('noSuchAttribute'),
    'ends': [f'{e.owner.name}.{e.name}' for e in link.ends], 'signaling': link.value('signalingKind'),
    'linked': [e.name for e in rig.linked('ContainsPart')], 'relations': [e.name for e in model.of_kind('ContainsPart')],
}))`);
            expect(JSON.parse(await runPython([join(dir, 'probe.py')], dir))).toEqual({
                label: 'Test rig', unlabelled: 'bus', doc: 'Two sensor boards on one bus.',
                // Both boards bring the chip of their shared type; the fast board's bus replaces the one it redefines.
                serial: ['FastSensorBoard.bus', 'SensorBoard.bus', 'chip.pins', 'chip.pins'],
                power: ['powerSupply.out24'], nestedPower: [],
                inherited: 'digitalSignal', quantity: true, unset: null,
                ends: ['SensorBoard.bus', 'FastSensorBoard.bus'], signaling: 'digital',
                linked: ['powerSupply'], relations: ['rigSupply'],
            });
        } finally {
            rmSync(dir, { recursive: true, force: true });
        }
    }, 300_000);
});
