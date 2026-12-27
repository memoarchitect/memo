/**
 * The data flow of a model: which function's output feeds which function's input.
 *
 * A function says what it operates on through its `in` and `out` item parameters. The data flow is made
 * of those: an output feeds an input when the output's type, or a part of it at any depth, is the input's
 * type or a form of it (a definition that specializes it). A link is worked out from the types where exactly
 * one output can feed the input; where several can, a written flow says which, and an input with several
 * candidates and no written flow is ambiguous. A written flow always wins, and it may start or end inside a
 * part (`flow from acquire.sample.trackingData to compensate.trackingData`). An item that states no type is
 * linked by a written flow only, and an input without one is not judged.
 *
 * Links are worked out among functions in one context: the steps of one route (a functional flow or an
 * operative scenario), or every function outside any route. A route's steps are a closed world. How the other
 * functions are organized has no bearing: a function nested deep in a decomposition tree feeds and is fed by
 * any function anywhere else in the tree, or outside it.
 *
 * Read by the data-flow rules (CR-ONT-132..137) and by tools that show the data flow.
 */
import type { MemoElement, MemoModel, MemoRelationship } from './semantic.js';

/** Kinds whose steps are a closed world: their own context for working links out. */
const ROUTE_KINDS = new Set(['FunctionalFlow', 'FunctionalScenario', 'Scenario']);
/** Kinds whose steps only say when a function runs: the ports of a tree's nodes read and write its blackboard. */
const TREE_KINDS = new Set(['BehaviorTree']);

/** One end of a data link: a function's parameter, and the path into it. */
export interface FlowEnd {
    /** The function (an action usage) whose parameter this is. */
    function: string;
    parameter: string;
    /** The path into the parameter's item, empty for the whole item. */
    path: string[];
    /** The definition the end carries, by qualified name when it resolves, else as written. */
    type: string;
    /** The definition of the whole parameter, before the path: `type` itself when the path is empty. */
    parameterType: string;
}

export interface DataLink {
    source: FlowEnd;
    target: FlowEnd;
    /** The written flow, when the link is not worked out. */
    relationship?: string;
}

export interface DataFlow {
    links: DataLink[];
    /** Inputs nothing feeds: no written flow, and no output of a type that fits. */
    unfed: FlowEnd[];
    /** Inputs more than one output could feed by type, with no written flow saying which. */
    ambiguous: { input: FlowEnd; producers: FlowEnd[] }[];
    /** The parts a definition declares, its own and inherited, by name. */
    partsOf(definition: string): { name: string; type: string }[];
    /** Whether `type` is `wanted` or a form of it (specializes it, directly or not). */
    conforms(type: string, wanted: string): boolean;
    /** Each path from `type` down its parts to something that conforms to `wanted`; `[]` when `type` itself does. */
    pathsTo(type: string, wanted: string): string[][];
    /** A type name as written, resolved to the definition's qualified name when one is declared. */
    resolve(name: string, from?: string): string;
}

/** The type of an item that states none: every item is one, so it says nothing of what is carried. */
const UNTYPED = 'Item';
const MAX_DEPTH = 8;
const cache = new WeakMap<MemoModel, DataFlow>();

export function dataFlow(model: MemoModel): DataFlow {
    const known = cache.get(model);
    if (known) return known;

    // ─── Definitions, their supertypes and their parts ──────────────────────
    const byShort = new Map<string, MemoElement[]>();
    for (const el of model.elements.values()) {
        if (!el.isDefinition) continue;
        const short = el.shortName ?? el.id.split('::').pop()!;
        byShort.set(short, [...(byShort.get(short) ?? []), el]);
    }
    const resolve = (name: string, from?: string): string => {
        if (model.elements.get(name)?.isDefinition) return name;
        const short = name.split('::').pop()!;
        const named = byShort.get(short) ?? [];
        if (named.length === 1) return named[0].id;
        const pkg = from ? model.elements.get(from)?.package ?? from : undefined;
        const near = named.find(d => d.package === pkg);
        return near?.id ?? name;
    };
    const supers = (id: string): string[] => (model.elements.get(id)?.specializes ?? []).map(s => resolve(s));
    const ancestors = new Map<string, Set<string>>();
    const ancestorsOf = (id: string): Set<string> => {
        let set = ancestors.get(id);
        if (set) return set;
        set = new Set();
        ancestors.set(id, set);
        for (const parent of supers(id)) {
            set.add(parent);
            for (const above of ancestorsOf(parent)) set.add(above);
        }
        return set;
    };
    const conforms = (type: string, wanted: string): boolean => {
        const t = resolve(type), w = resolve(wanted);
        return t === w || ancestorsOf(t).has(w);
    };
    const ownParts = new Map<string, { name: string; type: string }[]>();
    for (const el of model.elements.values()) {
        if (el.construct !== 'item' || el.isDefinition || !el.owner) continue;
        const owner = model.elements.get(el.owner);
        if (!owner?.isDefinition || owner.construct !== 'item') continue;
        const type = el.typedBy ?? resolve(el.attributes?.usageType ?? el.kind, owner.id);
        ownParts.set(owner.id, [...(ownParts.get(owner.id) ?? []), { name: el.shortName ?? el.name, type }]);
    }
    const partsOf = (definition: string): { name: string; type: string }[] => {
        const id = resolve(definition);
        const seen = new Set<string>();
        const out: { name: string; type: string }[] = [];
        for (const d of [id, ...ancestorsOf(id)]) for (const part of ownParts.get(d) ?? []) {
            if (seen.has(part.name)) continue; // a redefinition nearer the form wins
            seen.add(part.name);
            out.push(part);
        }
        return out;
    };
    const pathsTo = (type: string, wanted: string): string[][] => {
        const found: string[][] = [];
        const walk = (current: string, path: string[], visiting: Set<string>) => {
            if (conforms(current, wanted)) { found.push(path); return; }
            if (path.length >= MAX_DEPTH) return;
            const id = resolve(current);
            if (visiting.has(id)) return;
            visiting.add(id);
            for (const part of partsOf(id)) walk(part.type, [...path, part.name], visiting);
            visiting.delete(id);
        };
        walk(type, [], new Set());
        return found;
    };

    // ─── Functions and their parameters ─────────────────────────────────────
    interface Param { name: string; direction: string; type: string }
    const paramsOf = (action: MemoElement): Param[] => {
        const own = action.parameters ?? [];
        const typeId = action.typedBy ?? (action.attributes?.actionType ? resolve(action.attributes.actionType, action.id) : undefined);
        const inherited = typeId ? model.elements.get(typeId)?.parameters ?? [] : [];
        const byName = new Map<string, Param>();
        for (const p of [...inherited, ...own]) if (p.direction === 'in' || p.direction === 'out') {
            byName.set(p.name, { name: p.name, direction: p.direction, type: resolve(p.type, action.id) });
        }
        return [...byName.values()];
    };
    const isA = (action: MemoElement, kinds: Set<string>) => [action.kind, action.typedBy, ...(action.typedBy ? ancestorsOf(action.typedBy) : [])]
        .some(id => id !== undefined && kinds.has(id.split('::').pop()!));
    /** The nearest of an action and the actions around it that is one of `kinds`. */
    const nearest = (action: MemoElement | undefined, kinds: Set<string>): string | undefined => {
        const seen = new Set<string>();
        for (let el = action; el && !seen.has(el.id); el = el.parentAction ? model.elements.get(el.parentAction) : undefined) {
            seen.add(el.id);
            if (isA(el, kinds)) return el.id;
        }
        return undefined;
    };
    const functions = [...model.elements.values()].filter(el => el.construct === 'action' && !el.isDefinition && !nearest(el, TREE_KINDS));
    const params = new Map(functions.map(f => [f.id, paramsOf(f)]));
    // The nearest route that holds a function; '' for a function in no route, whatever tree it sits in.
    const contextOf = (f: MemoElement): string => nearest(f.parentAction ? model.elements.get(f.parentAction) : undefined, ROUTE_KINDS) ?? '';

    // ─── Written flows ──────────────────────────────────────────────────────
    const links: DataLink[] = [];
    const written = new Set<string>(); // `${function}|${parameter}` of every input a written flow reaches
    const end = (rel: MemoRelationship, side: 'source' | 'target'): FlowEnd | undefined => {
        const fn = side === 'source' ? rel.sourceId : rel.targetId;
        const steps = (side === 'source' ? rel.sourceEnd : rel.targetEnd)?.split('.').filter(Boolean) ?? [];
        const param = params.get(fn)?.find(p => p.name === steps[0]);
        if (!param) return undefined;
        let type = param.type;
        for (const name of steps.slice(1)) type = partsOf(type).find(p => p.name === name)?.type ?? type;
        const carried = rel.flowItem && steps.length === 1 ? resolve(rel.flowItem, fn) : type;
        return { function: fn, parameter: param.name, path: steps.slice(1), type: carried, parameterType: steps.length === 1 ? carried : param.type };
    };
    for (const rel of model.relationships) {
        if (rel.type !== 'flow' || !params.has(rel.sourceId) || !params.has(rel.targetId)) continue;
        const source = end(rel, 'source'), target = end(rel, 'target');
        if (!source || !target) continue;
        links.push({ source, target, relationship: rel.id });
        written.add(`${target.function}|${target.parameter}`);
    }

    // ─── Links worked out from types ────────────────────────────────────────
    const unfed: FlowEnd[] = [];
    const ambiguous: DataFlow['ambiguous'] = [];
    const byContext = new Map<string, MemoElement[]>();
    for (const f of functions) byContext.set(contextOf(f), [...(byContext.get(contextOf(f)) ?? []), f]);
    for (const members of byContext.values()) {
        const outputs = members.flatMap(f => params.get(f.id)!.filter(p => p.direction === 'out').map(p => ({ f, p })));
        for (const consumer of members) for (const input of params.get(consumer.id)!.filter(p => p.direction === 'in')) {
            if (written.has(`${consumer.id}|${input.name}`) || input.type === UNTYPED) continue;
            const target: FlowEnd = { function: consumer.id, parameter: input.name, path: [], type: input.type, parameterType: input.type };
            const producers: FlowEnd[] = [];
            for (const { f, p } of outputs) {
                if (f.id === consumer.id) continue;
                for (const path of pathsTo(p.type, input.type)) producers.push({ function: f.id, parameter: p.name, path, type: input.type, parameterType: p.type });
            }
            if (producers.length === 1) links.push({ source: producers[0], target });
            else if (producers.length > 1) ambiguous.push({ input: target, producers });
            else unfed.push(target);
        }
    }

    const result: DataFlow = { links, unfed, ambiguous, partsOf, conforms, pathsTo, resolve };
    cache.set(model, result);
    return result;
}

/** The parts each function is allocated to. */
export function allocationsOf(model: MemoModel): Map<string, Set<string>> {
    const out = new Map<string, Set<string>>();
    for (const rel of model.relationships) {
        if (rel.type !== 'allocatedTo') continue;
        const set = out.get(rel.sourceId) ?? new Set<string>();
        set.add(rel.targetId);
        out.set(rel.sourceId, set);
    }
    return out;
}

/** The part a port belongs to, walking up its owners until one is allocated a function or is a part usage. */
function partOfPort(model: MemoModel, id: string): string[] {
    const chain: string[] = [];
    for (let el = model.elements.get(id); el; el = el.owner ? model.elements.get(el.owner) : undefined) chain.push(el.id);
    return chain;
}

/**
 * The links between two parts in one direction: interfaces and connections whose source end is in `from` (or
 * inside it) and whose target end is in `to`. What could carry a data link between functions on those parts.
 */
export function linksBetween(model: MemoModel, from: string, to: string): MemoRelationship[] {
    return model.relationships.filter(rel => (rel.type === 'interface' || rel.type === 'connection')
        && partOfPort(model, rel.sourceId).includes(from) && partOfPort(model, rel.targetId).includes(to));
}
