import { beforeAll, describe, it, expect } from 'vitest';
import { deriveModelViews } from '../model/view-deriver.js';
import { KindRegistry } from '../model/kind-registry.js';
import type { RelationshipRegistry } from '../model/relationship-registry.js';
import { validateViews } from '../validator/view-validator.js';
import {
    DiagramKind, diagramNotation, diagramNotations, VIEW_KINDS,
    DIAGRAM_TYPE_TO_VIEW_KIND,
    isViewKind,
    normalizeViewKind,
    resolveViewKind,
} from '../model/view-kinds.js';
import { shortNameOf, toElementIndex } from '../model/element-index.js';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import { compiledExample, compilerConfigured, examplesPresent } from '../testing/compile-source.js';

/** An element as the builder would state it: views and viewpoints are read from their flat attributes. */
function el(shortName: string, kind: string, attributes: Record<string, string> = {}, construct: MemoElement['construct'] = 'part'): MemoElement {
    return {
        id: `TestViews::${shortName}`, shortName, name: shortName, kind, construct, layer: 'views',
        file: 'model/views.sysml', package: 'TestViews', attributes,
    } as MemoElement;
}

function modelOf(...elements: MemoElement[]): MemoModel {
    return {
        elements: toElementIndex(elements), relationships: [], packages: [], errors: [],
        elementsByKind: new Map(), elementsByLayer: new Map(), relationshipsByType: new Map(),
        unresolvedReferences: [],
    } as unknown as MemoModel;
}

// ─── KK-1: diagramType → view kind mapping ──────────────────────────────────

describe('KK-1: view-kind taxonomy', () => {
    it('defines exactly the 8 spec view kinds', () => {
        expect(VIEW_KINDS).toEqual([
            'general', 'interconnection', 'actionflow', 'statetransition',
            'sequence', 'grid', 'browser', 'geometry',
        ]);
    });

    it('maps every legacy diagramType key to exactly one spec view kind', () => {
        const legacyKeys = [
            'bdd', 'ibd', 'req', 'ucd', 'context', 'act', 'afd', 'pkg', 'par', 'risk',
            'stm', 'seq', 'fmea', 'alloc', 'threat-model', 'ofd', 'ffd',
        ];
        for (const key of legacyKeys) {
            const kind = DIAGRAM_TYPE_TO_VIEW_KIND[key];
            expect(kind, `diagramType "${key}" must map to a view kind`).toBeDefined();
            expect(isViewKind(kind)).toBe(true);
        }
    });

    it('maps operational and functional flows to the activity-flow base renderer', () => {
        expect(resolveViewKind(undefined, 'ofd')).toBe('actionflow');
        expect(resolveViewKind(undefined, 'ffd')).toBe('actionflow');
    });

    it('reserves geometry for screen layouts', () => {
        expect(Object.keys(DIAGRAM_TYPE_TO_VIEW_KIND).filter(key => DIAGRAM_TYPE_TO_VIEW_KIND[key] === 'geometry')).toEqual(['geometry']);
        expect(resolveViewKind('DiagramViewKind::geometry', undefined)).toBe('geometry');
        expect(resolveViewKind('DiagramViewKind::geometry', 'bdd')).toBe('geometry');
    });

    it('normalizes qualified enum references', () => {
        expect(normalizeViewKind('DiagramViewKind::statetransition')).toBe('statetransition');
        expect(normalizeViewKind('general')).toBe('general');
        // DocumentView declares DocumentViewKind values under the same
        // attribute name — those are not spec view kinds
        expect(normalizeViewKind('DocumentViewKind::RMF')).toBeUndefined();
        expect(normalizeViewKind(undefined)).toBeUndefined();
        expect(normalizeViewKind('bogus')).toBeUndefined();
    });

    it('resolves declared viewKind over diagramType, falls back to mapping, then browser', () => {
        expect(resolveViewKind('DiagramViewKind::grid', 'bdd')).toBe('grid');
        expect(resolveViewKind(undefined, 'stm')).toBe('statetransition');
        expect(resolveViewKind(undefined, 'unknown-type')).toBe('general');
        expect(resolveViewKind(undefined, undefined)).toBe('browser');
        expect(resolveViewKind('DocumentViewKind::DHF', undefined)).toBe('browser');
    });
});

// ─── KK-1: derived views carry viewKind ─────────────────────────────────────

describe('KK-1: deriveModelViews view kinds', () => {
    it('every derived view resolves to exactly one spec view kind', () => {
        const model = modelOf(
            el('fmeaView', 'DiagramView', { viewKind: 'DiagramViewKind::grid', diagramType: 'fmea' }),
            el('modeView', 'DiagramView', { diagramType: 'stm' }),
            el('dhfView', 'DocumentView', { viewKind: 'DocumentViewKind::DHF' }),
        );
        const { diagrams } = deriveModelViews(model);

        expect(diagrams).toHaveLength(3);
        for (const d of diagrams) {
            expect(d.viewKind, `diagram "${d.name}" must carry a view kind`).toBeDefined();
            expect(isViewKind(d.viewKind!)).toBe(true);
        }
        const byName = new Map(diagrams.map(d => [d.name, d]));
        expect(byName.get('fmeaView')?.viewKind).toBe('grid');
        expect(byName.get('modeView')?.viewKind).toBe('statetransition');
        expect(byName.get('dhfView')?.viewKind).toBe('browser');
    });

    it('inherits an ontology view definition binding after project extensions are applied', () => {
        const registry = new KindRegistry();
        registry.registerViewDefinition('GeometryView', { viewKind: 'DiagramViewKind::geometry' }, 'DiagramView');
        const model = modelOf(el('screenLayout', 'GeometryView', { name: 'Screen layout' }));

        expect(deriveModelViews(model, registry).diagrams[0].viewKind).toBe('geometry');
    });

    it('derives a nested system view as its part and the one structure it keeps', () => {
        const registry = new KindRegistry();
        registry.registerViewDefinition('MemoNestedSystemView', {}, 'MemoDiagramView');
        registry.registerViewDefinition('HardwareTour', { nestedStructure: 'NestedStructureKind::hardware' }, 'MemoNestedSystemView');
        const model = modelOf(
            el('Kiln', 'System'), el('kiln', 'System'),
            el('stated', 'MemoNestedSystemView', { subjectElement: 'kiln', nestedStructure: 'NestedStructureKind::software' }),
            el('exposed', 'HardwareTour', { expose: 'Kiln::**' }),
            el('floating', 'MemoNestedSystemView'),
        );
        const drawn = new Map(deriveModelViews(model, registry).diagrams.map(d => [d.name, d]));

        expect(drawn.get('stated')).toMatchObject({ diagramType: 'nested', viewKind: 'interconnection', elementIds: ['TestViews::kiln'],
            properties: { subjectElement: 'TestViews::kiln', nestedStructure: 'software' } });
        expect(drawn.get('exposed')).toMatchObject({ diagramType: 'nested', elementIds: ['TestViews::Kiln'],
            properties: { subjectElement: 'TestViews::Kiln', nestedStructure: 'hardware' } });
        expect(drawn.get('floating')).toMatchObject({ diagramType: 'nested', elementIds: [] });
        expect(drawn.get('floating')?.properties?.subjectElement).toBeUndefined();
    });

    it('derives a behavior tree view as the tree it names', () => {
        const registry = new KindRegistry();
        registry.registerViewDefinition('MemoBehaviorTreeView', {}, 'MemoDiagramView');
        const model = modelOf(el('recover', 'BehaviorTree'), el('spin', 'SystemFunction'),
            el('tree', 'MemoBehaviorTreeView', { subjectElement: 'recover' }), el('other', 'MemoBehaviorTreeView', { subjectElement: 'spin' }));
        const drawn = new Map(deriveModelViews(model, registry).diagrams.map(d => [d.name, d]));

        expect(drawn.get('tree')).toMatchObject({ diagramType: 'btree', viewKind: 'general', elementIds: ['TestViews::recover'], properties: { subjectElement: 'TestViews::recover' } });
        expect(drawn.get('other')).toMatchObject({ diagramType: 'btree', elementIds: [] });
    });

    it.runIf(compilerConfigured && examplesPresent)('derives the shipped UI screen-region views as geometry', async () => {
        const project = await compiledExample('ui-screen-regions');
        const diagrams = deriveModelViews(project.model, project.registries?.kindRegistry).diagrams;

        expect(diagrams.find(view => view.id === 'UIE-001')?.viewKind).toBe('geometry');
        expect(diagrams.find(view => view.id === 'UIE-008')?.viewKind).toBe('geometry');
        expect(diagrams.find(view => view.id === 'UIV-001')?.viewKind).toBe('general');
        expect(diagrams.find(view => view.id === 'REQ-101')?.viewKind).toBe('grid');
        expect(diagrams.find(view => view.id === 'FUN-101')?.viewKind).toBe('general');
        expect(diagrams.find(view => view.id === 'RSK-101')?.viewKind).toBe('general');
    });

    it('lists one reusable view under every bound viewpoint', () => {
        const model = modelOf(
            el('softwareViewpoint', 'Viewpoint', { id: 'VP-SW', title: 'Software' }),
            el('safetyViewpoint', 'Viewpoint', { id: 'VP-SAFE', title: 'Safety' }),
            el('firmwareView', 'DiagramView', {
                name: 'Firmware Review', diagramType: 'bdd', viewpointDefinition: 'softwareViewpoint, safetyViewpoint',
            }),
        );
        const { viewpoints, diagrams } = deriveModelViews(model);

        expect(viewpoints.map(vp => vp.id)).toEqual(['VP-SW', 'VP-SAFE']);
        expect(diagrams[0].viewpointId).toBe('VP-SW');
        expect(diagrams[0].viewpointIds).toEqual(['VP-SW', 'VP-SAFE']);
    });

    it('recognizes extension kinds through the transitive specialization closure', () => {
        const model = modelOf(
            el('softwareViewpoint', 'Viewpoint', { id: 'VP-SW' }),
            el('firmware', 'FirmwareComponent'),
            el('firmwareView', 'DiagramView', {
                name: 'Firmware Review', diagramType: 'bdd', viewpointDefinition: 'softwareViewpoint',
                'selectionQuery.includeElementKinds': 'SoftwareComponent',
            }),
        );
        const registry = new KindRegistry();
        registry.register({ name: 'SoftwareComponent', label: 'Software Component', layer: 'software', sysmlConstruct: 'part def' });
        registry.register({ name: 'FirmwareComponent', label: 'Firmware Component', layer: 'software', sysmlConstruct: 'part def', superType: 'SoftwareComponent' });
        registry.computeDerivedBy();
        const { viewpoints, diagrams } = deriveModelViews(model, registry);

        expect(viewpoints[0].visibleKinds).toEqual(['SoftwareComponent', 'FirmwareComponent']);
        expect(diagrams[0].elementIds?.map(id => shortNameOf(id))).toContain('firmware');
    });
});

// ─── KK-1 acceptance: every shipped diagram sample view resolves to one of the 8 kinds ──

describe.runIf(compilerConfigured && examplesPresent)('KK-1 acceptance: shipped example views', () => {
    it('every view resolves to exactly one of the 8 spec view kinds, with no validation warnings', async () => {
        const project = await compiledExample('sysml-diagram-samples');
        const { diagrams } = deriveModelViews(project.model, project.registries?.kindRegistry);

        expect(diagrams.length).toBeGreaterThan(0);
        for (const d of diagrams) {
            expect(d.viewKind, `view "${d.name}" must resolve to a spec view kind`).toBeDefined();
            expect(isViewKind(d.viewKind!), `"${d.viewKind}" is not a spec view kind`).toBe(true);
        }
        expect(validateViews(project.model, project.registries?.kindRegistry, project.registries?.relationshipRegistry)).toHaveLength(0);
        for (const entry of diagramNotations().filter(entry => entry.diagramKind)) {
            const defaults = project.registries?.kindRegistry?.getViewDefaults(entry.definition);
            expect(defaults?.diagramKind?.split('::').pop()?.replaceAll("'", ''), entry.definition).toBe(entry.diagramKind);
            expect(normalizeViewKind(defaults?.viewKind), entry.definition).toBe(entry.viewKind);
        }
    });
});

describe.runIf(compilerConfigured && examplesPresent)('action-flow sample subtypes', () => {
    it('derives the three explicitly declared diagram types without collapsing them', async () => {
        const project = await compiledExample('sysml-diagram-samples');
        const { diagrams } = deriveModelViews(project.model, project.registries?.kindRegistry);
        const byId = new Map(diagrams.map(diagram => [diagram.id, diagram]));

        expect(byId.get('diag-sample-therapySessionFlow')?.diagramType).toBe('afd');
        expect(byId.get('diag-sample-processStepsDetail')?.diagramType).toBe('afd');
        expect(byId.get('diag-sample-medicationDeliveryFlow')?.diagramType).toBe('ffd');
        expect(byId.get('diag-sample-clinicalSetupActivity')?.diagramType).toBe('ofd');
        const actionFlowIds = ['diag-sample-therapySessionFlow', 'diag-sample-processStepsDetail',
            'diag-sample-medicationDeliveryFlow', 'diag-sample-clinicalSetupActivity'];
        expect(actionFlowIds.every(id => byId.get(id)?.viewKind === 'actionflow')).toBe(true);
    });
});

// ─── KK-1: validator flags unmapped diagram types ───────────────────────────

describe('KK-1: view validation', () => {
    it('flags unmapped diagramType with a warning (VW-001)', () => {
        const violations = validateViews(modelOf(
            el('legacyView', 'DiagramView', { name: 'Legacy View', diagramType: 'flowchart', viewpointDefinition: 'testViewpoint' })));

        const vw001 = violations.filter(v => v.ruleId === 'VW-001');
        expect(vw001).toHaveLength(1);
        expect(vw001[0].severity).toBe('warning');
        expect(vw001[0].description).toContain('flowchart');
    });

    it('flags off-taxonomy viewKind on diagram views (VW-002)', () => {
        const violations = validateViews(modelOf(
            el('oddView', 'DiagramView', {
                name: 'Odd View', viewKind: 'DiagramViewKind::freeform', diagramType: 'bdd', viewpointDefinition: 'testViewpoint',
            })));

        const vw002 = violations.filter(v => v.ruleId === 'VW-002');
        expect(vw002).toHaveLength(1);
        expect(vw002[0].severity).toBe('warning');
    });

    it('accepts all mapped diagram types without warnings', () => {
        expect(validateViews(modelOf(
            el('okView', 'DiagramView', {
                name: 'OK View', viewKind: 'DiagramViewKind::interconnection', diagramType: 'ibd', viewpointDefinition: 'testViewpoint',
            })))).toHaveLength(0);
    });

    it('requires every view to conform to at least one viewpoint (VW-003)', () => {
        const violations = validateViews(modelOf(
            el('orphanView', 'DiagramView', { name: 'Orphan View', diagramType: 'bdd' })));
        const vw003 = violations.filter(v => v.ruleId === 'VW-003');
        expect(vw003).toHaveLength(1);
        expect(vw003[0].severity).toBe('error');
    });
});

describe('MEMO diagram families', () => {
    it('keeps every drawing family distinct and all built-in definitions unique', () => {
        const all = diagramNotations();
        expect(new Set(all.map(n => n.definition)).size).toBe(all.length);
        expect(new Set(all.map(n => n.diagramKind).filter(Boolean))).toEqual(new Set(Object.values(DiagramKind)));
        expect(diagramNotation('MemoSequenceView')?.diagramKind).toBe(DiagramKind.Sequence);
        expect(diagramNotation('MemoStateTransitionView')?.diagramKind).toBe(DiagramKind.StateMachine);
    });
    it('inherits notation and checks overrides through a project view hierarchy', () => {
        const kinds = new KindRegistry();
        kinds.registerViewDefinition('UntypedView', {}, 'MemoDiagramView');
        expect(validateViews(modelOf(el('graph', 'UntypedView', {}, 'view')), kinds)[0]?.ruleId).toBe('VW-004');
        kinds.registerViewDefinition('ProcedureView', {}, 'MemoFunctionalFlowView');
        kinds.registerViewDefinition('ReviewView', {}, 'ProcedureView');
        const view = el('review', 'ReviewView', { viewpointDefinition: 'reviewPoint' }, 'view');
        const model = modelOf(view);
        expect(deriveModelViews(model, kinds).diagrams[0]).toMatchObject({
            diagramType: 'ffd', diagramKind: DiagramKind.Activity, viewKind: 'actionflow', viewDefinition: 'ReviewView',
        });
        expect(validateViews(model, kinds)).toEqual([]);
        view.attributes.diagramKind = 'MemoDiagramKind::stateMachine';
        expect(validateViews(model, kinds)[0]?.ruleId).toBe('VW-004');
    });
    it('rejects relabelled graphs and unbound context views', () => {
        for (const view of [el('fake', 'MemoGeneralView', { diagramType: 'context' }, 'view'),
            el('graph', 'MemoGeneralView', { viewpointDefinition: 'contextViewpoint' }, 'view'),
            el('sequence', 'MemoSequenceView', { presentationKind: 'PresentationKind::activityDiagram' }, 'view'),
            el('empty', 'MemoContextView', {}, 'view')]) {
            expect(validateViews(modelOf(view))[0]?.ruleId).toBe('VW-004');
        }
    });
});

describe.skipIf(!compilerConfigured || !examplesPresent)('view selection rules', () => {
    // What each view may select is stated in the ontology.
    let kinds: KindRegistry;
    let relations: RelationshipRegistry;
    beforeAll(async () => {
        const { registries } = await compiledExample();
        kinds = registries!.kindRegistry!;
        relations = registries!.relationshipRegistry!;
    }, 200_000);
    const selection = (definition: string, types: string, expose = '') => el('drawing', definition, {
        viewpointDefinition: 'reviewPoint', expose, 'selectionQuery.includeRelationshipKinds': types,
    }, 'view');

    it.each([
        ['MemoInternalBlockView', 'InteractsInContext'],
        ['MemoBlockDefinitionView', 'Flow'],
        ['MemoFunctionalFlowView', 'TracesRisk'],
        ['MemoOperationalFlowView', 'HasSubject'],
        ['MemoUseCaseView', 'LogicalConnector'],
        ['MemoSequenceView', 'Mitigates'],
        ['MemoThreatModelView', 'Composes'],
        ['MemoRiskView', 'LogicalConnector'],
        ['MemoRequirementsTraceView', 'InteractsInContext'],
        ['MemoAllocationView', 'Succession'],
        ['MemoStateTransitionView', 'AllocatedTo'],
    ])('rejects incompatible relationships in %s', (kind, type) => {
        expect(validateViews(modelOf(selection(kind, type)), kinds, relations).map(v => v.ruleId)).toEqual(['VW-005']);
    });
    it.each([
        ['MemoRiskView', 'LeadsToHarm'],
        ['MemoThreatModelView', 'ExposesAsset'],
        ['MemoContainmentView', 'GroupedIn'],
        ['MemoActionFlowView', 'Succession'],
        ['MemoRequirementsView', 'Mitigates'],
        // By its layer.
        ['MemoRequirementsTraceView', 'HeldBy'],
    ])('accepts the relationship %s is for', (kind, type) => {
        expect(validateViews(modelOf(selection(kind, type)), kinds, relations).filter(v => v.ruleId === 'VW-005')).toEqual([]);
    });
    it('names only relationships the ontology or the language has', () => {
        const known = new Set(relations.toDefinitionDTOs().flatMap(d => [d.name, d.sysmlName]));
        const native = ['flow', 'connect', 'connection', 'interface', 'bind', 'binding', 'message', 'transition'];
        const named = diagramNotations(kinds).flatMap(n => n.permittedRelationshipKinds ?? []);
        expect(named.length).toBeGreaterThan(0);
        expect(named.filter(name => !known.has(name) && !native.includes(name))).toEqual([]);
    });
    it('takes the list a project states for its own view', () => {
        const registry = new KindRegistry();
        registry.registerViewDefinition('MemoTreeView', { permittedRelationshipKinds: 'Composes' }, 'MemoDiagramView');
        registry.registerViewDefinition('ControlTree', { permittedRelationshipKinds: 'Mitigates' }, 'MemoTreeView');
        expect(diagramNotation('ControlTree', registry)?.permittedRelationshipKinds).toEqual(['Mitigates']);
        expect(validateViews(modelOf(selection('ControlTree', 'Composes')), registry)[0].ruleId).toBe('VW-005');
    });
    it('checks inherited selectors while leaving a free graph available', () => {
        const registry = new KindRegistry();
        registry.registerViewDefinition('MemoInternalBlockView', { permittedRelationshipKinds: 'Composes, connect' }, 'MemoDiagramView');
        registry.registerViewDefinition('ReviewDiagram', {}, 'MemoInternalBlockView');
        expect(validateViews(modelOf(selection('ReviewDiagram', 'Succession')), registry)[0].ruleId).toBe('VW-005');
        expect(validateViews(modelOf(selection('MemoGeneralView', 'Succession,Mitigates')))).toEqual([]);
    });
    it.each([
        ['MemoFunctionalFlowView', 'OperativeAction'],
        ['MemoOperationalFlowView', 'SystemFunction'],
    ])('checks the semantic family of the ordered steps in %s', (definition, kind) => {
        const first = el('first', kind, {}, 'action'), second = el('second', kind, {}, 'action');
        const model = modelOf(first, second, selection(definition, '', 'first,second'));
        model.relationships.push({ id: 'order', sourceId: first.id, targetId: second.id, type: 'succession' } as MemoModel['relationships'][number]);
        expect(validateViews(model).map(v => v.ruleId)).toEqual(['VW-006']);
    });
    it('rejects a container without steps and a filter hiding the only connector', () => {
        const chain = el('chain', 'FunctionalFlow', {}, 'action');
        expect(validateViews(modelOf(chain, selection('MemoFunctionalFlowView', '', 'chain')))[0].ruleId).toBe('VW-006');
        const first = el('input', 'LogicalComponent'), second = el('output', 'LogicalComponent');
        const diagram = selection('MemoInternalBlockView', 'Flow', 'input,output');
        const model = modelOf(first, second, diagram);
        model.relationships.push({ id: 'link', sourceId: first.id, targetId: second.id, type: 'interface' } as MemoModel['relationships'][number]);
        expect(validateViews(model)[0].ruleId).toBe('VW-006');
        diagram.attributes['selectionQuery.includeRelationshipKinds'] = 'Interface';
        expect(validateViews(model)).toEqual([]);
    });
});
