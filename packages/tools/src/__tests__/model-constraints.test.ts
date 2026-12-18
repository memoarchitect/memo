// A `require constraint` and an `assert constraint` the model declares are evaluated, with quantities
// compared as quantities. A constraint that names something unresolvable is reported, never passed.

import { describe, expect, it } from 'vitest';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import { toElementIndex } from '../model/element-index.js';
import { validateModelConstraints, MODEL_CONSTRAINT_RULE_ID } from '../validator/model-constraints.js';
import { validateModel } from '../validator/rule-engine.js';
import type { CompiledConstraint } from '../validator/constraint-eval.js';
import { compiledExample, examplesPresent } from '../testing/compile-source.js';

const element = (over: Partial<MemoElement>): MemoElement =>
    ({ id: 'x', name: 'x', kind: 'Thing', construct: 'part', layer: 'implementation', file: 'f.sysml', attributes: {}, ...over }) as MemoElement;

function model(elements: MemoElement[]): MemoModel {
    return { elements: toElementIndex(new Map(elements.map(e => [e.id, e]))), relationships: [], errors: [], packages: [],
        elementsByKind: new Map(), elementsByLayer: new Map(), relationshipsByType: new Map(), outgoing: new Map(), incoming: new Map() } as unknown as MemoModel;
}

const loop = element({ id: 'p::loop', shortName: 'loop', name: 'loop', package: 'p', attributes: { wcetMs: '1 [s]', deadlineMs: '500 [milli*second]' } });
const requirement = element({ id: 'p::req', shortName: 'req', name: 'req', kind: 'Requirement', package: 'p' });
const constraint = (expression: string, role = 'require') => element({
    id: `p::req::c`, shortName: 'c', name: 'c', kind: 'ConstraintUsage', construct: 'constraint', package: 'p', owner: 'p::req',
    attributes: { constraintRole: role, expression },
});

describe('model constraints', () => {
    it('compares two quantities in one unit, whatever each was written in', () => {
        expect(validateModelConstraints(model([loop, requirement, constraint('loop.wcetMs <= loop.deadlineMs')]))).toHaveLength(1);
        expect(validateModelConstraints(model([loop, requirement, constraint('loop.deadlineMs <= loop.wcetMs')]))).toEqual([]);
        expect(validateModelConstraints(model([loop, requirement, constraint('loop.wcetMs <= 2000 [milli * second]')]))).toEqual([]);
    });

    it('reports a violated constraint against the element that owns it', () => {
        const [v] = validateModelConstraints(model([loop, requirement, constraint('loop.wcetMs <= 10 [milli * second]')]));
        expect(v).toMatchObject({ ruleId: MODEL_CONSTRAINT_RULE_ID, severity: 'error', elementId: 'p::req' });
        expect(v.description).toContain('does not hold');
    });

    it('says a constraint was not evaluated when a name resolves to nothing, rather than passing it', () => {
        const [v] = validateModelConstraints(model([loop, requirement, constraint('loop.missing <= 10 [milli * second]')]));
        expect(v).toMatchObject({ severity: 'info' });
        expect(v.description).toMatch(/not evaluated.*names nothing/);
    });

    it('refuses to compare a duration with a mass', () => {
        const [v] = validateModelConstraints(model([loop, requirement, constraint('loop.wcetMs <= 3 [kilo*g]')]));
        expect(v.description).toMatch(/not evaluated.*Cannot compare/);
    });

    it('reads an attribute of the owning element before an element of the package', () => {
        const owner = element({ id: 'p::req', shortName: 'req', name: 'req', kind: 'Requirement', package: 'p', attributes: { limit: '1 [s]' } });
        expect(validateModelConstraints(model([loop, owner, constraint('limit == 1000 [milli*second]')]))).toEqual([]);
    });
});

// An item's constraints are written once on the item, usually typed by a constraint definition whose inputs the
// item binds; a function's constraints name its item parameters. Neither may read a declared-but-unvalued attribute
// as a value, and neither may be skipped.
describe('item and parameter constraints', () => {
    const definition = element({ id: 'p::Positive', shortName: 'Positive', name: 'Positive', construct: 'constraint', isDefinition: true, package: 'p',
        attributes: { constraintRole: 'constraint', expression: 'w > 0 and w <= 1920' } });
    const frame = (columns: string) => element({ id: 'p::Frame', shortName: 'Frame', name: 'Frame', kind: 'DataItem', construct: 'item', isDefinition: true, package: 'p', attributes: { columns } });
    const typed = element({ id: 'p::Frame::size', shortName: 'size', name: 'size', construct: 'constraint', package: 'p', owner: 'p::Frame',
        attributes: { constraintRole: 'assert' }, constraintDefinition: { id: 'p::Positive', inputs: { w: 'columns' } } } as Partial<MemoElement>);

    it('evaluates a constraint typed by a definition with the inputs its usage binds', () => {
        expect(validateModelConstraints(model([definition, frame('640'), typed]))).toEqual([]);
        const [v] = validateModelConstraints(model([definition, frame('0'), typed]));
        expect(v).toMatchObject({ severity: 'error', elementId: 'p::Frame' });
    });

    it('reports an attribute declared without a value as not evaluated, never as failed', () => {
        const [v] = validateModelConstraints(model([definition, frame('<Integer>'), typed]));
        expect(v).toMatchObject({ severity: 'info' });
        expect(v.description).toMatch(/not evaluated.*has no value/);
    });

    it('judges a form that gives its own value against the constraint its item asserts', () => {
        const form = (columns?: string) => element({ id: 'p::WideFrame', shortName: 'WideFrame', name: 'WideFrame', kind: 'Frame', construct: 'item', isDefinition: true, package: 'p',
            attributes: columns === undefined ? {} : { columns } });
        // The form inherits the item's unvalued attribute: judged once, on the item, not again on the form.
        expect(validateModelConstraints(model([definition, frame('<Integer>'), form(), typed])).map(v => v.elementId)).toEqual(['p::Frame']);
        // The form redefines it out of range: the item's constraint fails against the form.
        const found = validateModelConstraints(model([definition, frame('<Integer>'), form('4000'), typed]));
        expect(found.find(v => v.elementId === 'p::WideFrame')).toMatchObject({ severity: 'error' });
        expect(found.find(v => v.elementId === 'p::WideFrame')?.description).toContain('inherited from Frame');
        expect(validateModelConstraints(model([definition, frame('<Integer>'), form('800'), typed])).map(v => v.elementId)).toEqual(['p::Frame']);
    });

    it('does not evaluate a function constraint over its parameters, which hold values only in a run', () => {
        const step = element({ id: 'p::flow::shrink', shortName: 'shrink', name: 'shrink', construct: 'action', package: 'p',
            parameters: [{ name: 'original', direction: 'in', type: 'Frame' }, { name: 'reduced', direction: 'out', type: 'Frame' }] } as Partial<MemoElement>);
        const keeps = element({ id: 'p::flow::shrink::keeps', shortName: 'keeps', name: 'keeps', construct: 'constraint', package: 'p', owner: 'p::flow::shrink',
            attributes: { constraintRole: 'assert', expression: 'reduced.columns <= original.columns' } });
        const [v] = validateModelConstraints(model([frame('640'), step, keeps]));
        expect(v).toMatchObject({ severity: 'info' });
        expect(v.description).toMatch(/parameter of shrink: its values come from a run/);
    });
});

// MC-001 is a rule the ontology declares, so a methodology that disables it loses it and one that changes its
// severity changes the finding's; a caller that loaded no rules still gets the evaluation.
describe('MC-001 is tailorable', () => {
    const failing = model([loop, requirement, constraint('loop.wcetMs <= 10 [milli * second]')]);
    const rule = (over: Partial<CompiledConstraint> = {}): CompiledConstraint => ({
        id: 'MC-001', description: 'd', appliesToKind: 'Model', severity: 'error', evaluator: 'constraints',
        ast: { kind: 'bool', value: true } as never, ...over,
    });
    const other = (): CompiledConstraint => rule({ id: 'XX-001', evaluator: undefined, appliesToKind: 'Nothing' });
    const mc = (nativeConstraints?: CompiledConstraint[]) =>
        validateModel(failing, nativeConstraints).violations.filter(v => v.ruleId === MODEL_CONSTRAINT_RULE_ID);

    it('reports under the rule\'s severity, and counts the rule', () => {
        expect(mc([rule({ severity: 'warning' })]).map(v => v.severity)).toEqual(['warning']);
        expect(validateModel(failing, [rule()]).rulesEvaluated).toBeGreaterThan(0);
    });

    it('reports nothing when the methodology left the rule out, and everything when no rules were loaded', () => {
        expect(mc([other()])).toEqual([]);
        expect(mc()).toHaveLength(1);
    });
});

// The example's own constraints, through the compiler the suite runs under: the text the builder records
// reads the same under both compilers, and the constraints hold.
describe.runIf(examplesPresent)('the pump example constraints', () => {
    it('are elements with readable text, and hold', async () => {
        const project = await compiledExample('embedded-infusion-pump');
        const text = (id: string) => project.model.elements.get(`memo_examples_embedded_infusion_pump::${id}`)?.attributes.expression;
        expect(text('reqControlLoopDeadline::withinDeadline')).toBe('rtControlLoop.Execution_Time <= 10 [milli * second]');
        expect(text('vcControlLoopDeadline::wcetWithinBudget')).toBe('rtControlLoop.Execution_Time <= rtControlLoop.Deadline');
        expect(validateModelConstraints(project.model)).toEqual([]);
    }, 120_000);
});
