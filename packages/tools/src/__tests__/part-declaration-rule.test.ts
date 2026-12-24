// ─── The same part declared twice (CR-ONT-149) ───────────────────────────────

import { describe, expect, it } from 'vitest';
import { flaggedBy, rulesCompilers, validateWithFixture } from './helpers/rule-fixture.js';

const NAME = 'fixture_part_declarations';
const labelled = (name: string, label: string, type = 'LogicalComponent', body = '') =>
    `part ${name} : ${type} { @MemoIdentity { :>> label = "${label}"; } ${body} }\n`;

const FIXTURE = `package ${NAME} {
    private import memo::*;
    part def Fan :> LogicalComponent;
    `
    // Repeated: one in a whole and one in none, two in one whole, two in none.
    + labelled('cabinet', 'Cabinet', 'LogicalComponent', labelled('shelf', 'Shelf') + labelled('doorOne', 'Door') + labelled('doorTwo', 'door'))
    + labelled('looseShelf', 'Shelf')
    + labelled('lampOne', 'Lamp') + labelled('lampTwo', 'Lamp')
    // Not repeated: a shared definition, a whole each, another type, joined by a relationship.
    + labelled('fanOne', 'Fan unit', 'Fan') + labelled('fanTwo', 'Fan unit', 'Fan')
    + labelled('left', 'Left', 'LogicalComponent', labelled('leftVent', 'Vent')) + labelled('right', 'Right', 'LogicalComponent', labelled('rightVent', 'Vent'))
    + labelled('controller', 'Controller') + labelled('controllerBoard', 'Controller', 'HardwareAssembly')
    + labelled('pumpA', 'Pump') + labelled('pumpB', 'Pump') + 'allocation : RealizedBy allocate pumpA to pumpB;\n'
    + '}\n';

for (const { name, flags } of rulesCompilers) {
    describe(`A part is declared once, through ${name}`, () => {
        it('reports the same name and type in one whole, or with one of the two in none', () => {
            expect(flaggedBy(validateWithFixture(NAME, FIXTURE, flags), 'CR-ONT-149', NAME)).toEqual(['doorTwo', 'lampOne', 'lampTwo', 'looseShelf']);
        }, 240_000);
    });
}
