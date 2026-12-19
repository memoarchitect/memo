// ─── `expose x::*[@Metaclass]` narrows a view's membership ────────────────────

import { describe, expect, it } from 'vitest';
import { deriveModelViews, resolveViewElementIds } from '../model/view-deriver.js';
import { compileSources, compilerConfigured } from '../testing/compile-source.js';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import { toElementIndex } from '../model/element-index.js';

const element = (id: string, over: Partial<MemoElement> = {}): MemoElement => ({
    id, name: id, kind: 'SoftwareSystem', construct: 'part',
    layer: 'software_structure', file: 'test.sysml', attributes: {}, ...over,
} as MemoElement);

const modelOf = (els: MemoElement[]) => ({
    elements: toElementIndex(els), relationships: [], incoming: new Map(),
    packages: [], errors: [],
} as unknown as MemoModel);

/** subsystem owns a node (which owns a port) and two boundary ports of its own. */
const subsystem = () => [
    element('subsystem'),
    element('node', { kind: 'RosNode', owner: 'subsystem' }),
    element('nodePort', { kind: 'RosPublisher', construct: 'port', owner: 'node' }),
    element('boundaryOut', { kind: 'RosPublisher', construct: 'port', owner: 'subsystem' }),
    element('boundaryIn', { kind: 'RosSubscriber', construct: 'port', owner: 'subsystem' }),
    element('PortType', { kind: 'RosPublisher', construct: 'port', isDefinition: true, owner: 'subsystem' }),
];

function idsOf(attributes: Record<string, string>): string[] {
    const view = element('v', { kind: 'DiagramView', construct: 'view', attributes });
    const [diagram] = deriveModelViews(modelOf([...subsystem(), view])).diagrams;
    expect(diagram).toBeDefined();
    return [...(diagram!.elementIds ?? [])].sort();
}

describe('expose filter condition', () => {
    it('without a filter, exposes the part and everything it directly owns', () => {
        expect(idsOf({ expose: 'subsystem::*' }))
            .toEqual(['PortType', 'boundaryIn', 'boundaryOut', 'node', 'subsystem']);
    });

    it('[@SysML::PortUsage] keeps only the port usages the part owns', () => {
        // A subsystem's boundary ports, inferred from structure: its own
        // ports, not the ports of the nodes nested inside it.
        expect(idsOf({ expose: 'subsystem::*', 'exposeFilter.0': 'SysML::PortUsage' }))
            .toEqual(['boundaryIn', 'boundaryOut']);
    });

    it('a Definition metaclass keeps only definitions', () => {
        expect(idsOf({ expose: 'subsystem::*', 'exposeFilter.0': 'PortDefinition' }))
            .toEqual(['PortType']);
    });

    it('a filter narrows only the expose it is written on', () => {
        expect(idsOf({
            expose: 'subsystem::*,node::*',
            'exposeFilter.0': 'SysML::PortUsage',
        })).toEqual(['boundaryIn', 'boundaryOut', 'node', 'nodePort']);
    });
});

// The same filters written in SysML and compiled: a filtered expose reaches the compiler's output as an expose of an
// unnamed package that imports the target and holds the filter, and a `filter` statement as a member of the view.
describe.runIf(compilerConfigured)('view filters on a compiled model', () => {
    const SOURCE = `package vf {
        port def P;
        metadata def Reviewed;
        part def Sub { port a : P; port b : P; part inner; }
        part sub : Sub;
        view portsOnly { expose sub::*[@SysML::PortUsage]; }
        view partsOnly { expose sub::*; filter @SysML::PartUsage; }
        view byMetadata { expose sub::*[@Reviewed]; }
    }`;
    const selected = async () => {
        const { model } = await compileSources([{ source: SOURCE, filePath: 'vf.sysml' }]);
        return (name: string) => resolveViewElementIds(model.elements.get(`vf::${name}`)!, model).sort();
    };

    it('keeps an expose that carries a filter, and applies the filter', async () => {
        expect((await selected())('portsOnly')).toEqual(['vf::Sub::a', 'vf::Sub::b']);
    });

    it('applies a view\'s filter statement to what it exposes', async () => {
        expect((await selected())('partsOnly')).toEqual(['vf::Sub::inner', 'vf::sub']);
    });

    it('shows a view whose filter is not a SysML metaclass test unfiltered, not empty', async () => {
        expect((await selected())('byMetadata')).toEqual(['vf::Sub::a', 'vf::Sub::b', 'vf::Sub::inner', 'vf::sub']);
    });
});
