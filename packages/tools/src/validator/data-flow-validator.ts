/**
 * The data-flow rules (CR-ONT-132..137), computed from the model's data flow (`model/data-flow.ts`).
 *
 * Each is declared in the ontology with `evaluator = "dataflow"`, so a methodology can disable it or move its
 * severity; the severity here is the declared default.
 */
import { allocationsOf, dataFlow, linksBetween, type DataLink, type FlowEnd } from '../model/data-flow.js';
import { parseQuantity } from '../model/quantity.js';
import type { MemoElement, MemoModel } from '../model/semantic.js';
import type { Violation } from './types.js';

export const DATA_FLOW_RULE_IDS = ['CR-ONT-132', 'CR-ONT-133', 'CR-ONT-134', 'CR-ONT-135', 'CR-ONT-136', 'CR-ONT-137'] as const;

const MESSAGE_MAPPING = 'MessageMapping';

export function validateDataFlow(model: MemoModel): Violation[] {
    const flow = dataFlow(model);
    const out: Violation[] = [];
    const name = (id: string) => model.elements.get(id)?.name ?? id.split('::').pop() ?? id;
    const typeName = (id: string) => model.elements.get(id)?.name ?? id.split('::').pop() ?? id;
    const at = (end: FlowEnd) => [end.parameter, ...end.path].join('.');
    const finding = (ruleId: string, severity: Violation['severity'], element: MemoElement | undefined, id: string, description: string): Violation => ({
        ruleId, severity, description, elementId: element?.id ?? id, elementKind: element?.kind ?? '', elementName: element?.name ?? name(id),
        layer: element?.layer ?? 'unknown',
    });
    const own = (id: string) => model.elements.get(id)?.provenance?.declaration.origin !== 'dependency';

    // CR-ONT-132: an input nothing feeds.
    for (const input of flow.unfed) {
        if (!own(input.function)) continue;
        out.push(finding('CR-ONT-132', 'warning', model.elements.get(input.function), input.function,
            `${name(input.function)} takes ${typeName(input.type)} in "${input.parameter}", and no function in its context gives it: no output of that type or of one that contains it, and no flow into it`));
    }

    // CR-ONT-133: an input several outputs could feed, with no flow saying which.
    for (const { input, producers } of flow.ambiguous) {
        if (!own(input.function)) continue;
        const from = producers.map(p => `${name(p.function)}.${at(p)}`).join(', ');
        out.push(finding('CR-ONT-133', 'warning', model.elements.get(input.function), input.function,
            `${name(input.function)} takes ${typeName(input.type)} in "${input.parameter}", which ${from} could each give; a flow into it says which`));
    }

    // CR-ONT-134: a link worked out from types crosses parts, and no link between those parts can carry it.
    const allocations = allocationsOf(model);
    for (const link of flow.links) {
        if (link.relationship || !own(link.target.function)) continue;
        const from = [...(allocations.get(link.source.function) ?? [])];
        const to = [...(allocations.get(link.target.function) ?? [])];
        if (!from.length || !to.length || from.some(part => to.includes(part))) continue;
        const carried = from.some(a => to.some(b => linksBetween(model, a, b).length > 0));
        if (carried) continue;
        out.push(finding('CR-ONT-134', 'warning', model.elements.get(link.target.function), link.target.function,
            `${name(link.source.function)} on ${from.map(name).join(', ')} gives ${typeName(link.target.type)} to ${name(link.target.function)} on ${to.map(name).join(', ')}, and no interface or connection between those parts carries it`));
    }

    // CR-ONT-135: a step ordered before the step that gives it its data.
    const successors = new Map<string, string[]>();
    for (const rel of model.relationships) {
        if (rel.type !== 'succession') continue;
        successors.set(rel.sourceId, [...(successors.get(rel.sourceId) ?? []), rel.targetId]);
    }
    const reaches = (from: string, to: string): boolean => {
        const seen = new Set<string>();
        const stack = [from];
        while (stack.length) {
            const id = stack.pop()!;
            for (const next of successors.get(id) ?? []) {
                if (next === to) return true;
                if (!seen.has(next)) { seen.add(next); stack.push(next); }
            }
        }
        return false;
    };
    const sameRoute = (link: DataLink) => {
        const a = model.elements.get(link.source.function)?.parentAction;
        return a !== undefined && a === model.elements.get(link.target.function)?.parentAction;
    };
    for (const link of flow.links) {
        if (!sameRoute(link) || !own(link.target.function)) continue;
        if (reaches(link.target.function, link.source.function) && !reaches(link.source.function, link.target.function)) {
            out.push(finding('CR-ONT-135', 'warning', model.elements.get(link.target.function), link.target.function,
                `${name(link.target.function)} is ordered before ${name(link.source.function)}, which gives it ${typeName(link.target.type)}`));
        }
    }

    // CR-ONT-136: a field of the message a mapping maps that holds no stated part of the information.
    for (const mapping of model.elements.values()) {
        if (!mapping.isDefinition || !own(mapping.id) || !isMapping(model, mapping)) continue;
        const wire = mapping.attributes.wire ? flow.resolve(mapping.attributes.wire, mapping.id) : undefined;
        const message = wire ? model.elements.get(wire) : undefined;
        if (!message) continue;
        const bound = new Set(model.relationships
            .filter(rel => rel.type === 'bind' && rel.sourceId === mapping.id && rel.targetId === mapping.id)
            .flatMap(rel => [rel.sourceEnd, rel.targetEnd])
            .filter((end): end is string => Boolean(end?.startsWith('wire.')))
            .map(end => end.slice('wire.'.length)));
        const fields = Object.entries(message.attributes)
            .filter(([, value]) => /^<[^<>]+>$/.test(value))
            .map(([field]) => field)
            .filter(field => ![...bound].some(b => b === field || b.startsWith(`${field}.`) || field.startsWith(`${b}.`)));
        if (fields.length) {
            out.push(finding('CR-ONT-136', 'info', mapping, mapping.id,
                `${mapping.name} maps ${message.name} to ${typeName(flow.resolve(mapping.attributes.information ?? '', mapping.id))}, and says nothing of field${fields.length > 1 ? 's' : ''} ${fields.join(', ')}`));
        }
    }

    // CR-ONT-137: an end-to-end budget smaller than the budgets of the hops on its data path.
    for (const e2e of model.elements.values()) {
        if (e2e.isDefinition || !own(e2e.id) || !e2e.attributes.latencyBudgetMs || !e2e.attributes.information) continue;
        if (!e2e.attributes.sourceFunction || !e2e.attributes.sinkFunction) continue;
        const budget = seconds(e2e.attributes.latencyBudgetMs);
        if (budget === undefined) continue;
        const info = flow.resolve(e2e.attributes.information, e2e.id);
        const fn = (ref: string) => [...model.elements.values()].find(el => el.construct === 'action' && !el.isDefinition
            && (el.id === ref || el.shortName === ref.split('.').pop()))?.id;
        const source = fn(e2e.attributes.sourceFunction), sink = fn(e2e.attributes.sinkFunction);
        if (!source || !sink) continue;
        const carries = (link: DataLink) => flow.conforms(link.target.type, info) || flow.pathsTo(info, link.target.type).length > 0
            || flow.pathsTo(link.target.type, info).length > 0;
        const path = shortestPath(flow.links.filter(carries), source, sink);
        if (!path) continue;
        const hops = path.map(link => link.relationship ? model.relationships.find(r => r.id === link.relationship)?.attributes?.latencyBudgetMs : undefined);
        if (hops.some(h => h === undefined)) continue;
        const sum = hops.reduce((total, h) => total + (seconds(h!) ?? NaN), 0);
        if (Number.isFinite(sum) && sum > budget) {
            out.push(finding('CR-ONT-137', 'warning', e2e, e2e.id,
                `${e2e.name} allows ${e2e.attributes.latencyBudgetMs} from ${name(source)} to ${name(sink)}, and the ${path.length} hop${path.length > 1 ? 's' : ''} on that path are budgeted ${Math.round(sum * 1e6) / 1e3} ms`));
        }
    }
    return out;
}

function isMapping(model: MemoModel, el: MemoElement): boolean {
    if (el.kind === MESSAGE_MAPPING) return true;
    const seen = new Set<string>();
    const stack = [...(el.specializes ?? [])];
    while (stack.length) {
        const id = stack.pop()!;
        if (id.split('::').pop() === MESSAGE_MAPPING) return true;
        if (seen.has(id)) continue;
        seen.add(id);
        stack.push(...(model.elements.get(id)?.specializes ?? []));
    }
    return false;
}

/** A budget in seconds: a quantity (`100 [milli*s]`), or a plain number read as milliseconds, as the name says. */
function seconds(text: string): number | undefined {
    const plain = Number(text.replace(/^"|"$/g, ''));
    if (Number.isFinite(plain)) return plain / 1000;
    try { return parseQuantity(text)?.value; } catch { return undefined; }
}

function shortestPath(links: DataLink[], from: string, to: string): DataLink[] | undefined {
    const queue: { at: string; path: DataLink[] }[] = [{ at: from, path: [] }];
    const seen = new Set([from]);
    while (queue.length) {
        const { at, path } = queue.shift()!;
        if (at === to) return path;
        for (const link of links) {
            if (link.source.function !== at || seen.has(link.target.function)) continue;
            seen.add(link.target.function);
            queue.push({ at: link.target.function, path: [...path, link] });
        }
    }
    return undefined;
}
