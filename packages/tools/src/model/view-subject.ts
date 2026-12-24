/**
 * What a block diagram is the diagram OF. The rules that ask for one part (CR-ONT-147, 148 and 150) and the diagram a nested
 * system view is drawn from read it here, so a view that passes its rule always has a part to draw.
 */
import type { KindRegistry } from './kind-registry.js';
import type { MemoElement, MemoModel } from './semantic.js';
import { resolveViewElementIds, resolveViewReference } from './view-deriver.js';

const COMPOSITION_TYPES = new Set(['composes', 'composedOf', 'decomposedBy', 'aggregation']);

const list = (raw: string | undefined) => raw?.split(',').map(entry => entry.trim()).filter(Boolean) ?? [];

/** The one structure a nested system view keeps: `logical`, `hardware` or `software`; undefined for all. */
export function nestedStructure(view: MemoElement, kinds?: KindRegistry): string | undefined {
    return (view.attributes.nestedStructure ?? kinds?.getViewDefaults(view.kind)?.nestedStructure)?.split('::').pop()?.trim() || undefined;
}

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
