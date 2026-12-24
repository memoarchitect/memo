/**
 * The same part declared twice (CR-ONT-149): one name and one type, in the same whole or with one of the two in none.
 *
 * The rule is declared in the ontology with `evaluator = "parts"`; its `appliesTo` says which parts it judges and its
 * severity how much a finding matters. Only the comparison is made here.
 */
import type { KindRegistry } from '../model/kind-registry.js';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import type { CompiledConstraint } from './constraint-eval.js';
import { kindAndAncestors } from './relationship-end-scope.js';
import type { Violation } from './types.js';

/** What puts a part in a whole: the whole holds it, or it realizes the whole. */
const PLACING = new Set(['composes', 'containsPart', 'realizedBy']);

export function validatePartDeclarations(model: MemoModel, rules: readonly CompiledConstraint[], kinds?: KindRegistry): Violation[] {
    if (rules.length === 0) return [];
    const wholes = new Map<string, Set<string>>();
    const linked = new Set<string>();
    const place = (part: string, whole: string) => (wholes.get(part) ?? wholes.set(part, new Set()).get(part)!).add(whole);
    for (const { type, sourceId, targetId } of model.relationships) {
        if (PLACING.has(type)) place(targetId, sourceId);
        linked.add(JSON.stringify([sourceId, targetId]));
    }
    const alike = new Map<string, MemoElement[]>();
    for (const element of model.elements.values()) {
        // A part a library declares is not this model's to change.
        if (element.construct !== 'part' || element.provenance?.declaration.writable === false) continue;
        if (element.owner) place(element.id, element.owner);
        const key = JSON.stringify([element.name.trim().toLowerCase(), element.kind, Boolean(element.isDefinition)]);
        (alike.get(key) ?? alike.set(key, []).get(key)!).push(element);
    }

    const repeats = new Map<MemoElement, MemoElement[]>();
    const report = (part: MemoElement, other: MemoElement) => (repeats.get(part) ?? repeats.set(part, []).get(part)!).push(other);
    for (const parts of alike.values()) parts.forEach((first, index) => {
        for (const second of parts.slice(index + 1)) {
            if (linked.has(JSON.stringify([first.id, second.id])) || linked.has(JSON.stringify([second.id, first.id]))) continue;
            if (first.typedBy && first.typedBy === second.typedBy && model.elements.has(first.typedBy)) continue;
            const [inFirst, inSecond] = [wholes.get(first.id), wholes.get(second.id)];
            // The one in no whole is the likelier copy, so the finding is on it; in one whole, on the later one.
            if (!inFirst) report(first, second);
            if (!inSecond) report(second, first);
            if (inFirst && inSecond && [...inFirst].some(whole => inSecond.has(whole))) report(second, first);
        }
    });

    const conforms = (kind: string, to: string) => kinds ? kindAndAncestors(kind, kinds).includes(to) : kind === to;
    return rules.flatMap(rule => [...repeats].filter(([part]) => conforms(part.kind, rule.appliesToKind)).map(([part, others]) => ({
        ruleId: rule.id, severity: rule.severity,
        description: `"${part.name}" is declared again: ${others.map(other => other.id).join(', ')} has the same name and type. Use one of them, or give both a shared definition.`,
        elementId: part.id, elementKind: part.kind, elementName: part.name, layer: part.layer,
    })));
}
