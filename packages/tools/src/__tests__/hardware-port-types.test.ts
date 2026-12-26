// ─── What a model with typed hardware ports can answer ───────────────────────
//
// How many analog and digital interfaces a system has, and how fast each link
// runs, read from the model the way a rule or a view reads it; and the rules
// that compare a link with the ports it joins, on a model with one deliberate
// defect each and on the same model without them.
// ─────────────────────────────────────────────────────────────────────────────

import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { compilerConfigured, examplesPresent, withExample } from '../testing/compile-source.js';
import { withSpecializationExtents } from '../model/kind-extents.js';
import { resolveContentPackageRoot } from '../model/paths.js';
import { parseQuantity } from '../model/quantity.js';
import { flaggedBy, rulesCompilers, validateWithFixture } from './helpers/rule-fixture.js';

const PKG = 'port_types_fixture';
/** The model the hardware guide teaches, in docs/modeling/hardware.md. */
const guideModel = () => readFileSync(join(resolveContentPackageRoot(), 'docs/assets/modeling/motion-unit.sysml'), 'utf8');

const fixture = (defects: boolean, pkg = PKG) => `package ${pkg} {
    private import memo::*;
    // A project's own technology goes under the nearest type.
    port def SensorBusPort specializes SerialPort;
    part portRig : HardwareAssembly {
        part board : HardwareAssembly {
            port storage : Usb3Port { attribute :>> maximumBitRateBps = 10 [giga*bit/s]; }
            port fieldbus : EtherCatPort;
            port sensorBus : SensorBusPort;
            port level : VoltageSignalPort;
            port supply : DcSupplyPort;
            port spare : PhysicalPort;
        }
        part disk : HardwareComponent { port data : Usb2Port; port supply : DcSupplyPort; }
        part drive : HardwareComponent { port fieldbus : ~EtherCatPort; }
        part probe : HardwareComponent { port level : VoltageSignalPort; port count : PulsePort; }
        interface storageLink : PhysicalInterface connect board.storage to disk.data {
            attribute :>> bitRateBps = ${defects ? '5 [giga*bit/s]' : '400 [mega*bit/s]'};
        }
        interface fieldbusLink : PhysicalInterface connect board.fieldbus to drive.fieldbus {
            attribute :>> signalingKind = SignalingKind::${defects ? 'analog' : 'digital'};
            attribute :>> bitRateBps = 100 [mega*bit/s];
        }
        interface levelLink : PhysicalInterface connect board.level to ${defects ? 'probe.count' : 'probe.level'};
        interface spareLink : PhysicalInterface connect board.spare to probe.count;
    }
}`;

describe.runIf(compilerConfigured && examplesPresent)('typed hardware ports', () => {
    it('counts ports by technology, and gives each link its rate and its limit', async () => {
        await withExample({ 'model/catalog/port_types_fixture.sysml': fixture(false), 'model/catalog/motion_unit.sysml': guideModel() }, project => {
            const model = withSpecializationExtents(project.model, project.registries!.kindRegistry!);
            const ports = (kind: string, pkg = PKG, root = 'portRig') => (model.elementsByKind.get(kind) ?? [])
                .filter(e => !e.isDefinition && e.id.startsWith(`${pkg}::${root}`)).length;
            expect(Object.fromEntries(['PhysicalPort', 'AnalogPort', 'DigitalPort', 'UsbPort', 'EthernetPort', 'SerialPort', 'PowerPort', 'PulsePort', 'DiscretePort']
                .map(kind => [kind, ports(kind)]))).toEqual({
                PhysicalPort: 11, AnalogPort: 2, DigitalPort: 5, UsbPort: 2, EthernetPort: 2, SerialPort: 1, PowerPort: 2, PulsePort: 1, DiscretePort: 0,
            });
            // Three serial ports (the board's, the chip's it is bound to, the tool's) and the two ends of the drive bus.
            expect(['DigitalPort', 'SerialPort', 'EtherCatPort', 'AnalogPort'].map(kind => ports(kind, 'motion_unit', 'motionUnit'))).toEqual([5, 3, 2, 0]);
            const rate = (text?: string) => text ? parseQuantity(text)?.value : undefined;
            const link = (name: string) => {
                const r = model.relationships.find(x => x.kind === 'PhysicalInterface' && x.shortName === name)!;
                const maxima = [r.sourceId, r.targetId].map(id => {
                    const port = model.elements.get(id)!;
                    return rate(port.attributes['maximumBitRateBps'] || model.typeValues!(port.kind)['maximumBitRateBps']);
                });
                return { rate: rate(r.attributes?.['bitRateBps']), maxima };
            };
            const M = rate('1 [mega*bit/s]')!;
            const speeds = Object.fromEntries(['Ethernet100BaseTxPort', 'Ethernet1000BaseTPort', 'Ethernet10GBaseTPort', 'Usb3Gen1Port', 'Usb3Gen2Port', 'Usb3Gen2x2Port', 'EthernetPort', 'Usb3Port']
                .map(kind => [kind, rate(model.typeValues!(kind)['maximumBitRateBps'])]));
            expect(speeds).toEqual({
                Ethernet100BaseTxPort: 100 * M, Ethernet1000BaseTPort: 1_000 * M, Ethernet10GBaseTPort: 10_000 * M,
                Usb3Gen1Port: 5_000 * M, Usb3Gen2Port: 10_000 * M, Usb3Gen2x2Port: 20_000 * M, EthernetPort: undefined, Usb3Port: undefined,
            });
            // The maximum is the port's own, or the one its type gives it.
            expect(link('storageLink')).toEqual({ rate: 400 * M, maxima: [10_000 * M, 480 * M] });
            expect(link('fieldbusLink')).toEqual({ rate: 100 * M, maxima: [100 * M, 100 * M] });
            expect(link('levelLink')).toEqual({ rate: undefined, maxima: [undefined, undefined] });
        });
    }, 600_000);

    for (const compiler of rulesCompilers) {
        it(`reports a link its ports do not allow, with ${compiler.name}`, () => {
            const rules = ['CR-ONT-144', 'CR-ONT-145', 'CR-ONT-146'];
            // Both models in one run: each is a package of its own, so a finding says which it is in.
            const broken = `${PKG}_broken`;
            const report = validateWithFixture('port_types_fixture', `${fixture(false)}\n${fixture(true, broken)}`, compiler.flags);
            const flagged = (pkg: string) => rules.map(rule => flaggedBy(report, rule, pkg));
            expect(flagged(broken)).toEqual([['storageLink'], ['levelLink'], ['fieldbusLink']]);
            expect(flagged(PKG)).toEqual([[], [], []]);
        }, 600_000);
    }
});
