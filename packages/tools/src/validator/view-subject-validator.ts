/**
 * The block diagram rules (CR-ONT-147..149): an internal block or block definition diagram is linked to one part,
 * and no part has two of a kind under one viewpoint without a stated reason.
 *
 * Each rule is declared in the ontology with `evaluator = "views"`. Which diagrams it judges is its `appliesTo`
 * and how much a finding matters is its severity; only the predicate is computed here.
 */
import type { KindRegistry } from '../model/kind-registry.js';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import { resolveViewElementIds, resolveViewReference } from '../model/view-deriver.js';
import { diagramNotation } from '../model/view-kinds.js';
import type { CompiledConstraint } from './constraint-eval.js';
import type { Violation } from './types.js';

const SUBJECT_RULES = new Set(['CR-ONT-147', 'CR-ONT-148']);
const DUPLICATE_RULE = 'CR-ONT-149';
const COMPOSITION_TYPES = new Set(['composes', 'composedOf', 'decomposedBy', 'aggregation']);

const list = (raw: string | undefined) => raw?.split(',').map(entry => entry.trim()).filter(Boolean) ?? [];

/** The part a block diagram is linked to, or why it is linked to none. */
export function blockViewSubject(
    view: MemoElement, model: MemoModel, kinds?: KindRegistry,
): { part: MemoElement } | { problem: string } {
    const stated = list(view.attributes.subjectElement ?? kinds?.getViewDefaults(view.kind)?.subjectElement);
    if (stated.length > 1) return { problem: `is linked to ${stated.length} elements; link it to one part` };
    if (stated.length === 1) {
        const subject = resolveViewReference(stated[0], model, view.package);
        if (!subject) return { problem: `is linked to "${stated[0]}", which is not in the model` };
        if (subject.construct !== 'part') return { problem: `is linked to "${subject.name}", which is ${article(subject.construct)} and not a part` };
        return { part: subject };
    }

    const exposed = list(view.attributes.expose).map(path => path.replace(/::\*\*?$/, ''));
    const wholePackage = exposed.some(path => model.packages.some(pkg => pkg.qualifiedName === path));
    const named = exposed.flatMap(path => {
        const element = resolveViewReference(path, model, view.package);
        return element ? [{ path, element }] : [];
    });
    const parts = named.filter(entry => entry.element.construct === 'part');
    const roots = parts.filter(entry => !parts.some(other => other.element.id !== entry.element.id && holds(other, entry, model)));
    const rootIds = new Set(roots.map(root => root.element.id));
    if (!wholePackage && rootIds.size === 1) return { part: roots[0].element };
    if (!wholePackage && rootIds.size > 1) {
        const names = [...new Set(roots.map(root => root.element.name))];
        return { problem: `shows ${rootIds.size} separate parts (${some(names)}) and does not say which one it is about` };
    }
    const other = named.find(entry => entry.element.construct !== 'part' && entry.element.construct !== 'port');
    if (!wholePackage && other) return { problem: `shows "${other.element.name}", which is ${article(other.element.construct)}, and no part` };
    const whole = onlyWhole(view, model, kinds);
    return { problem: `is linked to no part${whole ? `; the only whole it draws is "${whole.name}"` : ''}` };
}

const article = (construct: string | undefined) => {
    const word = construct ?? 'element';
    return `${/^[aeio]/.test(word) ? 'an' : 'a'} ${word}`;
};
const some = (names: string[]) => names.length > 3 ? `${names.slice(0, 3).join(', ')} and ${names.length - 3} more` : names.join(', ');

/** Whether `outer` contains `inner`: by the path each was exposed by, or by ownership, through what types a usage. */
function holds(
    outer: { path: string; element: MemoElement }, inner: { path: string; element: MemoElement }, model: MemoModel,
): boolean {
    if (inner.path.startsWith(`${outer.path}::`) || inner.path.startsWith(`${outer.path}.`)) return true;
    const seen = new Set<string>();
    for (let owner = inner.element.owner; owner && !seen.has(owner); owner = model.elements.get(owner)?.owner) {
        if (owner === outer.element.id || owner === outer.element.typedBy) return true;
        seen.add(owner);
    }
    return false;
}

/** The one part usage drawn that no other drawn element holds: the likely subject, named in the finding. */
function onlyWhole(view: MemoElement, model: MemoModel, kinds?: KindRegistry): MemoElement | undefined {
    const drawn = new Set(resolveViewElementIds(view, model, kinds));
    const held = new Set(model.relationships
        .filter(edge => COMPOSITION_TYPES.has(edge.type) && drawn.has(edge.sourceId)).map(edge => edge.targetId));
    const wholes = [...drawn].map(id => model.elements.get(id)).filter((element): element is MemoElement =>
        element?.construct === 'part' && !element.isDefinition && !held.has(element.id) && !(element.owner && drawn.has(element.owner)));
    return wholes.length === 1 ? wholes[0] : undefined;
}

export function validateViewSubjects(model: MemoModel, rules: readonly CompiledConstraint[], kinds?: KindRegistry): Violation[] {
    const subjectRules = rules.filter(rule => SUBJECT_RULES.has(rule.id));
    const duplicateRule = rules.find(rule => rule.id === DUPLICATE_RULE);
    const violations: Violation[] = [];
    const finding = (rule: CompiledConstraint, view: MemoElement, description: string) => violations.push({
        ruleId: rule.id, severity: rule.severity, description,
        elementId: view.id, elementKind: view.kind, elementName: view.name, layer: view.layer,
    });
    const groups = new Map<string, { part: MemoElement; views: MemoElement[] }>();

    for (const view of model.elements.values()) {
        if (view.isDefinition) continue;
        // The closest notation, not conformance: a parametric view specializes the internal block view and is
        // drawn as something else.
        const notation = notationOf(view.kind, kinds);
        const rule = notation && subjectRules.find(entry => entry.appliesToKind === notation);
        if (!rule) continue;
        const subject = blockViewSubject(view, model, kinds);
        if ('problem' in subject) {
            finding(rule, view, `Diagram "${view.name}" ${subject.problem}. Set subjectElement to the part it shows, or expose one part definition and nothing beside it.`);
            continue;
        }
        const viewpoints = list(view.attributes.viewpointDefinition).map(id => id.split(/::|\./).pop()!).sort();
        const key = JSON.stringify([notation, subject.part.id, viewpoints]);
        const group = groups.get(key) ?? { part: subject.part, views: [] };
        group.views.push(view);
        groups.set(key, group);
    }

    if (duplicateRule) for (const { part, views } of groups.values()) {
        const unexplained = views.filter(view => !view.attributes.rationale?.trim());
        if (unexplained.length < 2) continue;
        for (const view of unexplained) {
            const others = views.filter(other => other !== view).map(other => `"${other.name}"`);
            finding(duplicateRule, view, `Diagram "${view.name}" shows "${part.name}" under the same viewpoint as ${some(others)}. `
                + 'Remove the copy, or say on the view why both are needed: @Rationale { :>> text = "..."; }.');
        }
    }
    return violations;
}

/** The built-in view definition whose notation a view is drawn in: its own, or the closest it specializes. */
function notationOf(kind: string, kinds?: KindRegistry): string | undefined {
    return (kinds?.viewLineage(kind) ?? [kind]).find(name => diagramNotation(name));
}
