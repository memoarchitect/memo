// ─── A block diagram is linked to one part, a behavior tree view to one tree (CR-ONT-147, 148, 150, 151) ───

import { describe, expect, it } from 'vitest';
import type { CompiledConstraint } from '../validator/constraint-eval.js';
import { validateModel } from '../validator/rule-engine.js';
import { KindRegistry } from '../model/kind-registry.js';
import { toElementIndex } from '../model/element-index.js';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import { flaggedBy, rulesCompilers, validateWithFixture, type RuleReport } from './helpers/rule-fixture.js';

const NAME = 'fixture_block_views';
const view = (name: string, body: string, type = 'MemoInternalBlockView', viewpoint = 'logicalArchitectureViewpoint') =>
    `    view ${name} : ${type} { ${body} ref :>> viewpointDefinition = ${viewpoint}; }\n`;

const FIXTURE = `package ${NAME} {
    private import memo::*;
    part def Gearbox :> LogicalComponent { part stage : LogicalComponent; }
    part def Drive :> LogicalComponent { part gearbox : Gearbox; part motor : LogicalComponent; }
    part drive : Drive;
    part bench : LogicalComponent { part clamp : LogicalComponent; part vice : LogicalComponent; }
    part supply : LogicalComponent;
    part load : LogicalComponent;
    part lamp : LogicalComponent;
    action spin : SystemFunction;
    action def Recover :> BehaviorTree { action retry : BehaviorTreeActionNode; }
    part planner : LogicalComponent { action recover : BehaviorTree { action wait : BehaviorTreeActionNode; } action again : Recover; }
`
    // Linked: stated (a nested part, a wider selection), or the one part exposed.
    + view('statedNested', 'expose drive::**; ref :>> subjectElement = drive.gearbox;')
    + view('statedAmongPeers', 'expose supply; expose load; ref :>> subjectElement = supply;')
    + view('oneRoot', 'expose bench::**;')
    + view('rootAndMember', 'expose drive; expose drive::motor;')
    + view('ofDefinition', 'expose Gearbox::**;')
    // Linked to none.
    + view('peers', 'expose supply; expose load;')
    + view('wholePackage', `expose ${NAME}::*;`, 'MemoBlockDefinitionView')
    + view('ofAction', 'expose spin;', 'MemoBlockDefinitionView')
    + view('statedAction', 'expose lamp; ref :>> subjectElement = spin;')
    // Not a block diagram, though its definition specializes one.
    + view('parametric', 'expose supply; expose load;', 'MemoParametricView')
    // One part, many diagrams: a tree of another depth, the inside with an inner part opened, and the same content again.
    + view('driveOneLevel', 'expose drive; attribute depth = 1; ref :>> subjectElement = drive;', 'MemoBlockDefinitionView')
    + view('driveTwoLevels', 'expose drive; attribute depth = 2; ref :>> subjectElement = drive;', 'MemoBlockDefinitionView')
    + view('driveOpened', 'expose drive::**; ref :>> subjectElement = drive;')
    + view('driveAgain', 'expose drive::**; ref :>> subjectElement = drive;')
    // Nested system views: linked by a definition, linked to none, and one per structure.
    + view('nestedDefinition', 'expose Drive::**;', 'MemoNestedSystemView')
    + view('nestedNothing', '', 'MemoNestedSystemView')
    + view('nestedAll', 'ref :>> subjectElement = supply;', 'MemoNestedSystemView')
    + view('nestedSoftware', 'ref :>> subjectElement = supply; attribute :>> nestedStructure = NestedStructureKind::software;', 'MemoNestedSystemView')
    + view('nestedHardware', 'ref :>> subjectElement = supply; attribute :>> nestedStructure = NestedStructureKind::hardware;', 'MemoNestedSystemView')
    // Behavior tree views: of a tree in a component, of a tree a project definition types, of a definition, and of none.
    + view('treeStated', 'ref :>> subjectElement = planner.recover;', 'MemoBehaviorTreeView')
    + view('treeTyped', 'ref :>> subjectElement = planner.again;', 'MemoBehaviorTreeView')
    + view('treeDefinition', 'expose Recover::**;', 'MemoBehaviorTreeView')
    + view('treeNothing', '', 'MemoBehaviorTreeView')
    + view('treeOfFunction', 'ref :>> subjectElement = spin;', 'MemoBehaviorTreeView')
    + '}\n';


for (const { name, flags } of rulesCompilers) {
    describe(`Block diagram rules, through ${name}`, () => {
        let report: RuleReport;
        const flagged = (rule: string) => flaggedBy(report ??= validateWithFixture(NAME, FIXTURE, flags), rule, NAME);

        it('report an internal block diagram that is linked to no single part', () => {
            expect(flagged('CR-ONT-147')).toEqual(['peers', 'statedAction']);
        }, 240_000);
        it('report a block definition diagram of a package or of an action', () => {
            expect(flagged('CR-ONT-148')).toEqual(['ofAction', 'wholePackage']);
        }, 240_000);
        it('report a nested system view that names no part', () => {
            expect(flagged('CR-ONT-150')).toEqual(['nestedNothing']);
        }, 240_000);
        it('report a behavior tree view that names no tree', () => {
            expect(flagged('CR-ONT-151')).toEqual(['treeNothing', 'treeOfFunction']);
        }, 240_000);
    });
}

// A methodology's decisions reach the engine as the rules it is given and the severity on each.
describe('a block diagram rule follows the methodology', () => {
    const at = (id: string, construct: string, kind: string, attributes: Record<string, string> = {}) =>
        ({ id, name: id, kind, construct, layer: 'logical', file: 'm.sysml', attributes }) as unknown as MemoElement;
    const model = {
        elements: toElementIndex([
            at('a', 'part', 'LogicalComponent'), at('b', 'part', 'LogicalComponent'),
            at('floating', 'view', 'MemoInternalBlockView', { expose: 'a,b', viewpointDefinition: 'v' }),
        ]),
        relationships: [], packages: [], errors: [],
    } as unknown as MemoModel;
    const rule = (severity: 'error' | 'warning') => ({
        id: 'CR-ONT-147', appliesToKind: 'MemoInternalBlockView', evaluator: 'views', severity, ast: { kind: 'bool', value: true },
    }) as unknown as CompiledConstraint;
    const found = (rules: CompiledConstraint[], kinds?: KindRegistry, of = model) =>
        validateModel(of, rules, kinds).violations.filter(v => v.ruleId === 'CR-ONT-147').map(v => v.severity);

    it('reports at the severity the methodology sets', () => {
        expect(found([rule('warning')])).toEqual(['warning']);
        expect(found([rule('error')])).toEqual(['error']);
    });
    it('reports nothing once it is disabled', () => {
        expect(found([])).toEqual([]);
    });
    it('judges a diagram typed by a view definition of the project', () => {
        const kinds = new KindRegistry();
        kinds.registerViewDefinition('MemoInternalBlockView', {}, 'MemoDiagramView');
        kinds.registerViewDefinition('PlantView', {}, 'MemoInternalBlockView');
        const plant = { ...model, elements: toElementIndex([...model.elements.values()].map(element =>
            element.id === 'floating' ? { ...element, kind: 'PlantView' } : element)) } as MemoModel;
        expect(found([rule('warning')], kinds, plant)).toEqual(['warning']);
    });
});
