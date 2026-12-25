import { describe, expect, it } from 'vitest';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import { validateModelConstraints } from '../validator/model-constraints.js';
import { MEMORY_BUDGET_RULE_ID, parseMegabytes, validateMemoryBudgets } from '../validator/memory-budget-validator.js';
import { validateModel } from '../validator/rule-engine.js';
import { parseConstraintExpression } from '../validator/constraint-eval.js';
import type { EffectiveRule } from '../model/methodology-resolver.js';

function el(id: string, overrides: Partial<MemoElement> = {}): MemoElement {
    return {
        id,
        shortName: id.split('::').pop()!,
        name: id.split('::').pop()!,
        kind: 'MemoPart',
        construct: 'part',
        layer: 'implementation',
        file: 'model/test.sysml',
        package: 'test',
        attributes: {},
        ...overrides,
    };
}

function modelOf(elements: MemoElement[], relationships: MemoModel['relationships'] = []): MemoModel {
    const elementsByKind = new Map<string, MemoElement[]>();
    for (const e of elements) {
        const list = elementsByKind.get(e.kind) ?? [];
        list.push(e);
        elementsByKind.set(e.kind, list);
    }
    return {
        elements: new Map(elements.map(e => [e.id, e])),
        elementsByKind,
        relationships,
        views: new Map(),
        packages: new Set(['test']),
        diagnostics: [],
    } as unknown as MemoModel;
}

describe('model constraints: library functions and self on attribute def', () => {
    it('evaluates SequenceFunctions::size and NumericalFunctions calls in model constraints', () => {
        const packet = el('test::packet', {
            attributes: { items: '(a, b, c)', delta: '-5' },
        });
        const okConstraint = el('test::packet::sizeOk', {
            construct: 'constraint',
            owner: 'test::packet',
            attributes: { expression: 'SequenceFunctions::size(items) == 3 and NumericalFunctions::abs(delta) == 5' },
        });
        const badConstraint = el('test::packet::sizeBad', {
            construct: 'constraint',
            owner: 'test::packet',
            attributes: { expression: 'SequenceFunctions::size(items) >= 5' },
        });

        const violations = validateModelConstraints(modelOf([packet, okConstraint, badConstraint]));
        expect(violations).toHaveLength(1);
        expect(violations[0].severity).toBe('error');
        expect(violations[0].description).toContain('sizeBad');
    });

    it('evaluates self constraints on an attribute def against bound usages instead of emitting info on the def', () => {
        const attrDef = el('test::OcclusionPressure', {
            construct: 'attribute',
            isDefinition: true,
            kind: 'OcclusionPressure',
        });
        const rangeConstraint = el('test::OcclusionPressure::range', {
            construct: 'constraint',
            owner: 'test::OcclusionPressure',
            attributes: { constraintRole: 'assert', expression: 'self >= 0 and self <= 25' },
        });
        const okUsage = el('test::nominalLimit', {
            construct: 'attribute',
            kind: 'OcclusionPressure',
            attributes: { usageType: 'OcclusionPressure', value: '15' },
        });
        const overUsage = el('test::highLimit', {
            construct: 'attribute',
            kind: 'OcclusionPressure',
            attributes: { usageType: 'OcclusionPressure', value: '30' },
        });

        const violations = validateModelConstraints(modelOf([attrDef, rangeConstraint, okUsage, overUsage]));
        expect(violations).toHaveLength(1);
        expect(violations[0]).toMatchObject({
            severity: 'error',
            elementId: 'test::highLimit',
        });
    });
});

describe('memory budget validation (AR-MEM-001)', () => {
    it('parses plain numbers and storage quantities into megabytes', () => {
        expect(parseMegabytes('96.0')).toBe(96);
        expect(parseMegabytes('128 [MB]')).toBe(128);
        expect(parseMegabytes('1 [GB]')).toBe(1000);
        expect(parseMegabytes('512 [KB]')).toBeCloseTo(0.512, 6);
    });

    it('flags a MemoryDevice whose bound SoftwareComponents exceed capacityMB, naming both figures', () => {
        const flash = el('test::flash', { kind: 'MemoryDevice', layer: 'realization', attributes: { capacityMB: '128 [MB]' } });
        const ctrl = el('test::controller', { kind: 'SoftwareComponent', attributes: { memoryBudget: '96.0' } });
        const logger = el('test::logger', { kind: 'SoftwareComponent', attributes: { memoryBudget: '64 [MB]' } });
        const model = modelOf([flash, ctrl, logger], [
            { id: 'r1', type: 'MemoryBinding', sourceId: 'test::controller', targetId: 'test::flash' },
            { id: 'r2', type: 'MemoryBinding', sourceId: 'test::logger', targetId: 'test::flash' },
        ] as MemoModel['relationships']);

        const violations = validateMemoryBudgets(model);
        expect(violations).toHaveLength(1);
        expect(violations[0]).toMatchObject({ ruleId: MEMORY_BUDGET_RULE_ID, severity: 'error', elementId: 'test::flash' });
        expect(violations[0].description).toContain('128 MB');
        expect(violations[0].description).toContain('160 MB');
    });

    it('passes when total bound memory budgets fit within device capacity', () => {
        const flash = el('test::flash', { kind: 'MemoryDevice', layer: 'realization', attributes: { capacityMB: '256 [MB]' } });
        const ctrl = el('test::controller', { kind: 'SoftwareComponent', attributes: { memoryBudget: '96.0' } });
        const model = modelOf([flash, ctrl], [
            { id: 'r1', type: 'MemoryBinding', sourceId: 'test::controller', targetId: 'test::flash' },
        ] as MemoModel['relationships']);

        expect(validateMemoryBudgets(model)).toEqual([]);
    });
});

describe('per-layer rule severity overrides', () => {
    it('applies different severities for the same rule across implementation and realization layers', () => {
        const implItem = el('test::implActuator', { kind: 'Actuator', layer: 'implementation', attributes: {} });
        const realItem = el('test::realActuator', { kind: 'Actuator', layer: 'realization', attributes: {} });
        const model = modelOf([implItem, realItem]);
        const constraint = {
            id: 'CR-TEST-LAYER',
            name: 'PatientContactStatedRule',
            description: 'patientContact must be stated',
            appliesToKind: 'Actuator',
            severity: 'warning' as const,
            message: 'patientContact must be stated',
            expression: "attributes.patientContact != ''",
            ast: parseConstraintExpression("attributes.patientContact != ''"),
            tailoring: 'methodology' as const,
        };
        const effectiveRules: EffectiveRule[] = [{
            sourceRuleId: 'CR-TEST-LAYER',
            sourceRuleType: 'PatientContactStatedRule',
            activeRuleId: 'CR-TEST-LAYER',
            activeRuleType: 'PatientContactStatedRule',
            disposition: 'enabled',
            declaredSeverity: 'warning',
            effectiveSeverity: 'warning',
            layerSeverityOverrides: { implementation: 'warning', realization: 'error' },
            tailoring: 'methodology',
            policyChain: [],
        }];

        const result = validateModel(model, [constraint], undefined, effectiveRules);
        const findings = result.violations.filter(v => v.ruleId === 'CR-TEST-LAYER');
        expect(findings).toHaveLength(2);
        expect(findings.find(v => v.elementId === 'test::implActuator')?.severity).toBe('warning');
        expect(findings.find(v => v.elementId === 'test::realActuator')?.severity).toBe('error');
    });
});
