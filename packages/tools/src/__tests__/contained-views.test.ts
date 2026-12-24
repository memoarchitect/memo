// ─── A view inside a bigger view ─────────────────────────────────────────────

import { describe, expect, it } from 'vitest';
import { toElementIndex } from '../model/element-index.js';
import { KindRegistry } from '../model/kind-registry.js';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import { deriveModelViews } from '../model/view-deriver.js';
import { compilerConfigured, modelFromSources } from '../testing/compile-source.js';

const kinds = new KindRegistry();
kinds.registerViewDefinition('MemoInternalBlockView', {}, 'MemoDiagramView');
kinds.registerViewDefinition('MemoNestedSystemView', {}, 'MemoDiagramView');

const at = (name: string, construct: string, attributes: Record<string, string> = {}, more: Partial<MemoElement> = {}) => ({
    id: `P::${more.owner ? `${more.owner.slice(3)}::` : ''}${name}`, shortName: name, name, construct, layer: 'logical', file: 'p.sysml', package: 'P',
    kind: construct === 'view' ? 'MemoInternalBlockView' : 'LogicalComponent', attributes, ...more,
}) as MemoElement;
const derive = (...views: MemoElement[]) => {
    const model = {
        elements: toElementIndex([at('pump', 'part'), at('door', 'part'), at('motor', 'part'), ...views]),
        relationships: [], packages: [], errors: [],
    } as unknown as MemoModel;
    return new Map(deriveModelViews(model, kinds).diagrams.map(({ id, elementIds, containedElementIds, relationshipTypes }) =>
        [id, { shows: elementIds!.map(entry => entry.slice(3)), contained: containedElementIds?.map(entry => entry.slice(3)), relationshipTypes }]));
};

describe('a view inside a bigger view', () => {
    it('adds what it shows, at any depth, and says which elements only it brings', () => {
        const views = derive(
            at('big', 'view', { expose: 'P::pump,P::door', subviews: 'P::middle' }),
            at('middle', 'view', { expose: 'P::door' }),
            at('small', 'view', { expose: 'P::motor' }, { owner: 'P::middle' }));
        expect(views.get('big')).toMatchObject({ shows: ['pump', 'door', 'motor'], contained: ['motor'] });
        expect(views.get('middle')).toMatchObject({ shows: ['door', 'motor'], contained: ['motor'] });
        expect(views.get('middle.small')).toMatchObject({ shows: ['motor'], contained: undefined });
    });

    it('reads a view that leads back to itself once', () => {
        const views = derive(at('a', 'view', { expose: 'P::pump', subviews: 'P::b,P::a' }), at('b', 'view', { expose: 'P::door', subviews: 'P::a' }));
        expect(views.get('a')!.shows).toEqual(['pump', 'door']);
        expect(views.get('b')!.shows).toEqual(['door', 'pump']);
    });

    it('brings the part of a nested system view', () => {
        const nested = at('tour', 'view', { subjectElement: 'P::pump' }, { kind: 'MemoNestedSystemView' });
        expect(derive(nested, at('big', 'view', { expose: 'P::door', subviews: 'P::tour' })).get('big')!.shows).toEqual(['door', 'pump']);
    });

    it('adds its relationship selection to one the bigger view states', () => {
        const flows = { 'selectionQuery.includeRelationshipKinds': 'flow' }, binds = { 'selectionQuery.includeRelationshipKinds': 'bind' };
        const views = derive(at('small', 'view', flows), at('narrow', 'view', { ...binds, subviews: 'P::small' }), at('open', 'view', { subviews: 'P::small' }));
        expect(views.get('narrow')!.relationshipTypes).toEqual(['bind', 'flow']);
        expect(views.get('open')!.relationshipTypes).toEqual([]);
    });
});

describe.skipIf(!compilerConfigured)('a view inside a bigger view, compiled', () => {
    it('is an element of its own when it is declared there, and a name when it is reused', async () => {
        const model = await modelFromSources([{ filePath: 'p.sysml', source: `package P {
            part def LogicalComponent; view def MemoInternalBlockView;
            part pump : LogicalComponent { part motor : LogicalComponent; }
            view small : MemoInternalBlockView { expose pump::motor; }
            view big : MemoInternalBlockView {
                expose pump;
                ref view detail :> small;
                ref view typed : MemoInternalBlockView :> small;
                view inner : MemoInternalBlockView { expose pump::motor; }
            }
        }` }]);
        const views = [...model.elements.values()].filter(element => element.construct === 'view' && !element.isDefinition);
        expect(views.map(({ id, owner }) => [id, owner])).toEqual([['P::small', undefined], ['P::big', undefined], ['P::big::inner', 'P::big']]);
        expect(model.elements.get('P::big')!.attributes.subviews).toBe('P::small');
    });
});
