// ─── View Validator ──────────────────────────────────────────────────────────
//
// Structural checks for view elements (Epic KK-1). Every diagram view must
// resolve to exactly one of the eight SysML v2 spec view kinds — an unmapped
// legacy `diagramType` key or an off-taxonomy `viewKind` declaration cannot,
// so both are flagged as warnings.
// ─────────────────────────────────────────────────────────────────────────────

import { contextRelationTypes, diagramContractError, diagramRelationshipError, drawnRelationshipKinds, isContextViewpoint, resolveViewReference, resolveViewElementIds } from '../model/view-deriver.js';
import type { RelationshipRegistry } from '../model/relationship-registry.js';
import type { KindRegistry } from '../model/kind-registry.js';
import type { MemoModel } from '../model/semantic.js';
import { kindAndAncestors } from './relationship-end-scope.js';
import type { Violation } from './types.js';
import { DiagramKind, diagramNotation, CONTEXT_VIEW, DIAGRAM_TYPE_TO_VIEW_KIND, VIEW_KINDS, normalizeViewKind } from '../model/view-kinds.js';

/**
 * Run view-specific structural validation.
 *
 * Checks:
 * 1. VW-001 — diagramType key has no view-kind mapping
 * 2. VW-002 — declared viewKind on a diagram view is not a spec view kind
 * 3. VW-003 — a view has no viewpoint conformance binding
 * 4. VW-004 — a view violates its typed drawing contract
 * 5. VW-005 — the selected relationships do not belong to the notation
 * 6. VW-006 — the selection omits the content required by the drawing
 */
export function validateViews(model: MemoModel, kinds?: KindRegistry, registry?: RelationshipRegistry): Violation[] {
    const definitions = registry?.toDefinitionDTOs();
    const types = contextRelationTypes(definitions);
    const violations: Violation[] = [];

    for (const el of model.elements.values()) {
        const notation = diagramNotation(el.kind, kinds);
        const diagramType = el.attributes.diagramType || notation?.diagramType;
        const lineage = !notation && kinds?.hasViewDefinition(el.kind) ? kinds.viewLineage(el.kind) : [];
        const untyped = el.kind === 'MemoDiagramView' || (lineage.includes('MemoDiagramView')
            && !lineage.some(name => name === 'MemoTraceabilityMatrixView' || name === 'MemoDependencyMatrixView'));
        const defaults = notation && kinds?.getViewDefaults(el.kind);
        const declared = el.attributes.viewKind ?? defaults?.viewKind;
        const viewpointBinding = el.attributes['viewpointDefinition'] || el.attributes['viewpoint'];
        const viewpoints = viewpointBinding?.split(',').map(id => id.trim()) ?? [];
        const presentationKind = el.attributes.presentationKind ?? defaults?.presentationKind;
        if (notation || untyped || presentationKind?.split('::').pop() === CONTEXT_VIEW.presentation
            || diagramType === CONTEXT_VIEW.diagramType || viewpoints.some(isContextViewpoint)) {
            const subject = el.attributes.subjectElement;
            const elementIds = resolveViewElementIds(el, model, kinds);
            const relationshipTypes = el.attributes['selectionQuery.includeRelationshipKinds']?.split(',').map(kind => kind.trim()).filter(Boolean) ?? [];
            const reason = diagramContractError({
                viewDefinition: untyped ? 'MemoDiagramView' : el.kind, diagramType: diagramType ?? '', viewKind: declared, viewpointId: viewpoints[0] ?? '', viewpointIds: viewpoints,
                properties: { diagramKind: el.attributes.diagramKind ?? defaults?.diagramKind, layoutHint: el.attributes.layoutHint ?? defaults?.layoutHint, presentationKind, subjectElement: subject ? resolveViewReference(subject, model, el.package)?.id ?? subject : '' },
                elementIds, relationshipTypes,
            }, id => model.elements.get(id), model.relationships, types, notation);
            const issue = (ruleId: string, description: string) => violations.push({
                ruleId, severity: 'error', description,
                elementId: el.id, elementKind: el.kind, elementName: el.name, layer: el.layer,
            });
            if (reason) issue('VW-004', reason);
            if (notation) {
                const invalid = diagramRelationshipError(notation, relationshipTypes, definitions);
                if (invalid) issue('VW-005', invalid);
                // A newly created canvas can be empty. Once populated, selecting a
                // container alone must not masquerade as a flow of its steps.
                if (elementIds.length) {
                    const selected = new Set(elementIds);
                    const has = (construct: string) => elementIds.some(id => model.elements.get(id)?.construct === construct);
                    const filters = new Set(drawnRelationshipKinds(el, model).map(type => type.split('::').pop()!.toLowerCase()));
                    const hasAction = (...expected: string[]) => elementIds.some(id => {
                        const action = model.elements.get(id);
                        if (action?.construct !== 'action') return false;
                        const lineage = kinds ? kindAndAncestors(action.kind, kinds) : [action.kind];
                        return lineage.some(kind => expected.includes(kind));
                    });
                    const functional = () => hasAction('FunctionalFlow', 'FunctionalScenario', 'FunctionalStep', 'MemoFunction', 'SystemFunction', 'ComponentFunction');
                    const visible = (type: string) => !filters.size || filters.has(type.toLowerCase());
                    if (notation.diagramKind === DiagramKind.Activity) {
                        const hasOrder = model.relationships.some(edge => selected.has(edge.sourceId) && selected.has(edge.targetId)
                            && visible(edge.type) && (edge.type === 'succession' || edge.type === 'flow'));
                        if (!has('action') || (['ofd', 'ffd'].includes(notation.diagramType) && !hasOrder))
                            issue('VW-006', 'Expose the actions and the successions or flows linking their steps.');
                        else if (notation.diagramType === 'ffd' && !functional())
                            issue('VW-006', 'A functional flow must expose a functional flow or its functions.');
                        else if (notation.diagramType === 'ofd' && !hasAction('Scenario', 'ScenarioStep', 'OperationalWorkflow'))
                            issue('VW-006', 'An operational flow must expose a scenario or its operative actions.');
                    } else if (notation.diagramKind === DiagramKind.InternalBlock) {
                        const connectors = model.relationships.filter(edge => selected.has(edge.sourceId) && selected.has(edge.targetId)
                            && ['interface', 'logicalConnector', 'bind', 'flow', 'connect', 'connection'].includes(edge.type));
                        if (!has('part') && !has('port')) issue('VW-006', 'An internal block view must expose parts or ports.');
                        else if (connectors.length && !connectors.some(edge => visible(edge.type)))
                            issue('VW-006', 'The relationship selector hides every internal connector between the selected elements.');
                    } else if (notation.diagramKind === DiagramKind.Sequence && !has('action') && !has('occurrence') && !has('message')) {
                        issue('VW-006', 'A sequence view must expose actions, occurrences or messages.');
                    } else if (notation.diagramKind === DiagramKind.StateMachine && !has('state')) {
                        issue('VW-006', 'A state machine view must expose its states.');
                    } else if (notation.diagramType === 'ucd' && !has('use case')) {
                        issue('VW-006', 'A use case view must expose a use case.');
                    } else if (notation.diagramType === 'ftd' && !functional()) {
                        issue('VW-006', 'A functional tree must expose functions.');
                    }
                }
            }
        }
        if (!diagramType && !declared) continue;
        if (!viewpointBinding) {
            violations.push({
                ruleId: 'VW-003',
                description: `View "${el.name}" must conform to at least one viewpoint through viewpointDefinition`,
                severity: 'error',
                elementId: el.id,
                elementKind: el.kind,
                elementName: el.name,
                layer: el.layer,
            });
        }

        if (diagramType && !DIAGRAM_TYPE_TO_VIEW_KIND[diagramType]) {
            violations.push({
                ruleId: 'VW-001',
                description: `View "${el.name}" has unmapped diagramType "${diagramType}" — it does not resolve to a SysML v2 view kind`,
                severity: 'warning',
                elementId: el.id,
                elementKind: el.kind,
                elementName: el.name,
                layer: el.layer,
            });
        }

        // Document-backed views use DocumentViewKind on the same attribute;
        // only diagram views must use the eight diagram view kinds.
        if (diagramType && declared && !normalizeViewKind(declared)) {
            violations.push({
                ruleId: 'VW-002',
                description: `View "${el.name}" declares viewKind "${declared}" which is not one of the SysML v2 view kinds (${VIEW_KINDS.join(', ')})`,
                severity: 'warning',
                elementId: el.id,
                elementKind: el.kind,
                elementName: el.name,
                layer: el.layer,
            });
        }
    }

    return violations;
}
