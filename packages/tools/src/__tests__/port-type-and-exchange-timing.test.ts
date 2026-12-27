import { describe, expect, it } from 'vitest';
import { compilerConfigured, examplesPresent, withExample } from '../testing/compile-source.js';
import { flaggedBy, rulesCompilers, validateWithFixture, type RuleReport } from './helpers/rule-fixture.js';

const NAME = 'fixture_port_types';
const FIXTURE = `package ${NAME} {
    private import memo::*;
    port def VendorPort :> MemoPort;
    port def DriveBus :> Usb2Port;
    part unit : LogicalComponent {
        port plain : MemoPort;
        port vendor : VendorPort;
        port command : LogicalPort;
        port bus : DriveBus;
        port topic : SoftwarePort;
    }
}
`;

describe('a port says whether it is logical, physical or software (CR-ONT-152)', () => {
    for (const { name, flags } of rulesCompilers) {
        let report: RuleReport | undefined;
        it(`flags a port whose type is none of them, under ${name}`, () => {
            report ??= validateWithFixture(NAME, FIXTURE, flags);
            expect(flaggedBy(report, 'CR-ONT-152', NAME)).toEqual(['plain', 'vendor']);
        }, 200_000);
    }
});

describe.runIf(compilerConfigured && examplesPresent)('the AADL timing of an exchange', () => {
    it('is read as written, and through a cast', async () => {
        const timing = 'Communication_Properties::Supported_Timing_Protocols::Immediate';
        const exchange = (name: string, value: string) =>
            `interface ${name} : ComponentExchange connect a.p to b.q { attribute :>> Timing = ${value}; }`;
        await withExample({ 'model/timing.sysml': `package timing {
            private import memo::*;
            part a : SoftwareModule { port p : SoftwarePort; }
            part b : SoftwareModule { port q : SoftwarePort; }
            ${exchange('plain', timing)}
            ${exchange('cast', `${timing} as Communication_Properties::Timing`)}
        }` }, ({ model }) => {
            const read = model.relationships.filter(r => r.file.endsWith('timing.sysml')).map(r => r.attributes?.Timing);
            expect(read).toEqual(['Supported_Timing_Protocols::Immediate', 'Supported_Timing_Protocols::Immediate']);
        });
    }, 200_000);
});
