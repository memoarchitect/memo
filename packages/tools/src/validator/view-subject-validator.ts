/**
 * The rules on what a diagram is of. An internal block, block definition or nested system view is linked to one part
 * (CR-ONT-147, CR-ONT-148, CR-ONT-150), and a behavior tree view to one tree (CR-ONT-151).
 *
 * Each rule is declared in the ontology with `evaluator = "views"`. Which diagrams it judges is its `appliesTo`
 * and how much a finding matters is its severity; only the predicate is computed here.
 */
import type { KindRegistry } from '../model/kind-registry.js';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import { diagramNotation } from '../model/view-kinds.js';
import { behaviorTreeSubject, blockViewSubject } from '../model/view-subject.js';
import type { CompiledConstraint } from './constraint-eval.js';
import type { Violation } from './types.js';

const SUBJECT_RULES = new Set(['CR-ONT-147', 'CR-ONT-148', 'CR-ONT-150', 'CR-ONT-151']);

export function validateViewSubjects(model: MemoModel, rules: readonly CompiledConstraint[], kinds?: KindRegistry): Violation[] {
    const subjectRules = rules.filter(rule => SUBJECT_RULES.has(rule.id));
    const violations: Violation[] = [];
    const finding = (rule: CompiledConstraint, view: MemoElement, description: string) => violations.push({
        ruleId: rule.id, severity: rule.severity, description,
        elementId: view.id, elementKind: view.kind, elementName: view.name, layer: view.layer,
    });

    for (const view of model.elements.values()) {
        if (view.isDefinition) continue;
        // The closest notation, not conformance: a parametric view specializes the internal block view and is
        // drawn as something else.
        const notation = notationOf(view.kind, kinds);
        const rule = notation && subjectRules.find(entry => entry.appliesToKind === notation);
        if (!rule) continue;
        const tree = notation === 'MemoBehaviorTreeView';
        const subject = tree ? behaviorTreeSubject(view, model, kinds) : blockViewSubject(view, model, kinds);
        const wanted = tree ? 'behavior tree' : 'part';
        if ('problem' in subject) finding(rule, view, `Diagram "${view.name}" ${subject.problem}. Set subjectElement to the ${wanted} it shows, or expose one ${wanted} definition and nothing beside it.`);
    }

    return violations;
}

/** The built-in view definition whose notation a view is drawn in: its own, or the closest it specializes. */
function notationOf(kind: string, kinds?: KindRegistry): string | undefined {
    return (kinds?.viewLineage(kind) ?? [kind]).find(name => diagramNotation(name));
}
