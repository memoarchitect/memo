// ─── `port p : ~Sig;` is typed by Sig ─────────────────────────────────────────
//
// A conjugated port is typed through ConjugatedPortTyping (SysML-textual-bnf.kebnf,
// ConjugatedPortTyping), whose `type` is the implicit conjugated port definition
// `~Sig` that Sig owns. Reading only FeatureTyping lost the type: the usage came out
// as kind `Unknown` with no type, so nothing that follows typing (workspace
// membership, an element's classifier) could reach the port definition.
// ─────────────────────────────────────────────────────────────────────────────

import { describe, expect, it } from 'vitest';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { resolveContentPackageRoot } from '../model/paths.js';
import { compileSources, compilerConfigured, examplesPresent, withExample } from '../testing/compile-source.js';

const SOURCE = `package P {
    port def Sig;
    port def In :> Sig::'~Sig' { in item img; }
    part def Device {
        port pOut : Sig;
        port pIn : ~Sig;
        port pNamed : Sig::'~Sig';
        port pSpecial : In;
    }
}`;

describe.runIf(compilerConfigured)('a conjugated port', () => {
    it('is typed by the port definition it conjugates', async () => {
        const { model } = await compileSources([{ source: SOURCE, filePath: 'p.sysml' }]);
        const direct = model.elements.get('P::Device::pOut')!;
        const conjugated = model.elements.get('P::Device::pIn')!;
        expect(direct.portSpec).toMatchObject({ type: 'Sig', isConjugated: false });
        expect(conjugated.portSpec).toMatchObject({ type: 'Sig', isConjugated: true });
        expect(conjugated.attributes.usageType).toBe('Sig');
    });

    it('is the same when the conjugated definition is written by name', async () => {
        const { model } = await compileSources([{ source: SOURCE, filePath: 'p.sysml' }]);
        const named = model.elements.get('P::Device::pNamed')!;
        expect(named.portSpec).toMatchObject({ type: 'Sig', isConjugated: true });
        expect(named.attributes.usageType).toBe('Sig');
    });

    it('may be a port definition of its own, which specializes the original', async () => {
        const { model } = await compileSources([{ source: SOURCE, filePath: 'p.sysml' }]);
        expect(model.elements.get('P::In')!.specializes).toEqual(['P::Sig']);
        expect(model.elements.get('P::Device::pSpecial')!.portSpec).toMatchObject({ type: 'In', isConjugated: false });
    });
});

describe.runIf(compilerConfigured && examplesPresent)('the interface type that docs/ontology/logical.md teaches', () => {
    it('compiles, and both of its port types are logical ports', async () => {
        const guide = readFileSync(join(resolveContentPackageRoot(), 'docs/assets/modeling/logical-link.sysml'), 'utf8');
        await withExample({ 'model/logical-link.sysml': guide }, ({ model }) => {
            expect(model.elements.get('logical_link::ImagePort')?.kind).toBe('LogicalPort');
            expect(model.elements.get('logical_link::ImageInPort')?.kind).toBe('LogicalPort');
            expect(model.elements.get('logical_link::display::image')?.kind).toBe(model.elements.get('logical_link::camera::image')?.kind);
            expect(model.relationships.find(r => r.shortName === 'liveImage')).toMatchObject({
                kind: 'ImageLink', sourceId: 'logical_link::camera::image', targetId: 'logical_link::display::image',
            });
        });
    }, 200_000);
});
