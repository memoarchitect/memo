import { describe, expect, it } from 'vitest';
import { validateModelConstraints } from '../validator/model-constraints.js';
import type { MemoModel, MemoElement } from '../model/semantic.js';

function makeModel(elementsList: MemoElement[]): MemoModel {
    const elements = new Map(elementsList.map(e => [e.id, e]));
    return {
        elements,
        relationships: [],
        elementsByKind: new Map(),
        elementsByLayer: new Map(),
        relationshipsByType: new Map(),
    } as unknown as MemoModel;
}

describe('assume constraint gating in validateModelConstraints (SysML v2 Lesson 27)', () => {
    it('skips require constraint when assume constraint evaluates to false (not applicable != failed)', () => {
        const model = makeModel([
            {
                id: 'pkg::pump', shortName: 'pump', name: 'pump', kind: 'System', construct: 'part', layer: 'logical', package: 'pkg',
                attributes: { supplyVoltageV: '0', maxFlowErrorPct: '12' },
            },
            {
                id: 'pkg::reqFlowAccuracy', shortName: 'reqFlowAccuracy', name: 'reqFlowAccuracy', kind: 'Requirement', construct: 'requirement', layer: 'assurance', package: 'pkg',
                attributes: {},
            },
            {
                id: 'pkg::reqFlowAccuracy::env', shortName: 'env', name: 'env', kind: 'Constraint', construct: 'constraint', layer: 'assurance', package: 'pkg',
                owner: 'pkg::reqFlowAccuracy',
                attributes: { constraintRole: 'assume', expression: 'pump.supplyVoltageV >= 10' },
            },
            {
                id: 'pkg::reqFlowAccuracy::acc', shortName: 'acc', name: 'acc', kind: 'Constraint', construct: 'constraint', layer: 'assurance', package: 'pkg',
                owner: 'pkg::reqFlowAccuracy',
                attributes: { constraintRole: 'require', expression: 'pump.maxFlowErrorPct <= 5' },
            },
        ] as unknown as MemoElement[]);

        const violations = validateModelConstraints(model);
        expect(violations).toHaveLength(0);
    });

    it('reports error when assume constraint holds and require constraint fails', () => {
        const model = makeModel([
            {
                id: 'pkg::pump', shortName: 'pump', name: 'pump', kind: 'System', construct: 'part', layer: 'logical', package: 'pkg',
                attributes: { supplyVoltageV: '12', maxFlowErrorPct: '12' },
            },
            {
                id: 'pkg::reqFlowAccuracy', shortName: 'reqFlowAccuracy', name: 'reqFlowAccuracy', kind: 'Requirement', construct: 'requirement', layer: 'assurance', package: 'pkg',
                attributes: {},
            },
            {
                id: 'pkg::reqFlowAccuracy::env', shortName: 'env', name: 'env', kind: 'Constraint', construct: 'constraint', layer: 'assurance', package: 'pkg',
                owner: 'pkg::reqFlowAccuracy',
                attributes: { constraintRole: 'assume', expression: 'pump.supplyVoltageV >= 10' },
            },
            {
                id: 'pkg::reqFlowAccuracy::acc', shortName: 'acc', name: 'acc', kind: 'Constraint', construct: 'constraint', layer: 'assurance', package: 'pkg',
                owner: 'pkg::reqFlowAccuracy',
                attributes: { constraintRole: 'require', expression: 'pump.maxFlowErrorPct <= 5' },
            },
        ] as unknown as MemoElement[]);

        const violations = validateModelConstraints(model);
        expect(violations).toHaveLength(1);
        expect(violations[0].severity).toBe('error');
        expect(violations[0].elementId).toBe('pkg::reqFlowAccuracy');
    });
});
