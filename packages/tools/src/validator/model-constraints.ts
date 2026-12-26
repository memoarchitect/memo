// ─── The constraints a model declares, evaluated ─────────────────────────────
//
// `require constraint { rtControlLoop.wcetMs <= 10 [milli*s] }` in a requirement and
// `assert constraint { … }` in a verification case are native SysML, and the builder records each as an
// element carrying its expression as text. This reads the names in that text against the model and
// evaluates it with the same evaluator the rules use, so a quantity compares as a quantity.
//
// A name is resolved from the constraint's own scope outward: an attribute of the element that owns the
// constraint, then an element declared in its package, then an element whose short name is unique in the
// model; what follows a dot is an attribute of that element. In a function, a name may be one of its item
// parameters, read as the item's definition. An attribute is read from the element or, on a definition, from
// the definitions it specializes. A constraint that names something this cannot resolve, names an attribute
// the model declares without a value (`<Integer>`), or is not a boolean expression over such names, is
// reported as not evaluated, not passed.
//
// A constraint typed by a `constraint def` (`assert constraint dimensions : ValidSize { in w = columns; }`)
// carries no expression of its own: it is the definition's, with each input replaced by what the usage binds it
// to, read from the usage's scope. Item constraints are written this way, once on the item.
// ─────────────────────────────────────────────────────────────────────────────

import type { MemoElement, MemoModel } from '../model/semantic.js';
import { evaluateClosedExpression } from './constraint-eval.js';
import type { Violation } from './types.js';

/** The rule id a violated or unevaluable model constraint is reported under. */
export const MODEL_CONSTRAINT_RULE_ID = 'MC-001';

const KEYWORDS = new Set(['and', 'or', 'not', 'xor', 'implies', 'true', 'false', 'if', 'then', 'else']);

const QUANTITY_LITERAL = /(?<![\w.])([-+]?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?)\s*\[([^\]]+)\]/g;

/** An attribute declared with a type and no value: the builder writes it as the type in angle brackets. */
const UNBOUND = /^<[^<>]+>$/;
const PLAIN_NUMBER = /^[-+]?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?$/;

/** The definition a type name refers to, preferring one declared in `pkg`. */
function definitionNamed(model: MemoModel, type: string, pkg: string | undefined): MemoElement | undefined {
    const exact = model.elements.get(type);
    if (exact?.isDefinition) return exact;
    const short = type.split('::').pop()!;
    const local = pkg ? model.elements.get(`${pkg}::${short}`) : undefined;
    if (local?.isDefinition) return local;
    const named = definitionsByName(model).get(short) ?? [];
    return named.length === 1 ? named[0] : undefined;
}

/**
 * The definition a definition specializes: the project supertype it names (`specializes`), else the one its
 * kind names. `kind` keeps only the nearest MEMO kind, so a form of a project definition is reached through
 * `specializes`.
 */
function parentOf(model: MemoModel, el: MemoElement): MemoElement | undefined {
    for (const name of el.specializes ?? []) {
        const parent = definitionNamed(model, name, el.package);
        if (parent && parent.id !== el.id) return parent;
    }
    return definitionNamed(model, el.kind, el.package);
}

const byName = new WeakMap<MemoModel, Map<string, MemoElement[]>>();
/** Definitions by declared name, built once per model. */
function definitionsByName(model: MemoModel): Map<string, MemoElement[]> {
    let index = byName.get(model);
    if (!index) {
        index = new Map();
        for (const e of model.elements.values()) {
            if (!e.isDefinition) continue;
            const name = e.shortName ?? e.id.split('::').pop()!;
            const list = index.get(name);
            if (list) list.push(e); else index.set(name, [e]);
        }
        byName.set(model, index);
    }
    return index;
}

const children = new WeakMap<MemoModel, Map<string, MemoElement[]>>();
/** Definition id → the definitions that directly specialize it, built once per model. */
function directSpecializations(model: MemoModel): Map<string, MemoElement[]> {
    let index = children.get(model);
    if (!index) {
        index = new Map();
        for (const e of model.elements.values()) {
            if (!e.isDefinition) continue;
            const base = parentOf(model, e);
            if (!base || base.id === e.id) continue;
            const list = index.get(base.id);
            if (list) list.push(e); else index.set(base.id, [e]);
        }
        children.set(model, index);
    }
    return index;
}

/**
 * An element's value for a name: a field of the record, else an attribute, else, on a definition, the attribute
 * of a definition it specializes (its `kind`), so an item's form reads what its parent item declares.
 */
function valueOf(element: MemoElement, name: string, model?: MemoModel): string | undefined {
    const seen = new Set<string>();
    for (let el: MemoElement | undefined = element; el && !seen.has(el.id); ) {
        seen.add(el.id);
        const attribute = el.attributes?.[name];
        if (attribute !== undefined) return attribute;
        const field = (el as unknown as Record<string, unknown>)[name];
        if (typeof field === 'string' || typeof field === 'number' || typeof field === 'boolean') return String(field);
        el = model && el.isDefinition ? parentOf(model, el) : undefined;
    }
    return undefined;
}

function resolveFirst(model: MemoModel, constraint: MemoElement, name: string, as?: MemoElement): MemoElement | string | undefined {
    const owner = as ?? (constraint.owner ? model.elements.get(constraint.owner) : undefined);
    if (owner) {
        // A parameter of the function the constraint is in relates the items of one run of it. The model holds no
        // such values, and reading the item's definition instead would compare a default with itself and pass.
        if (owner.parameters?.some(p => p.name === name)) {
            throw new Error(`"${name}" is a parameter of ${owner.name}: its values come from a run, not from the model`);
        }
        const own = valueOf(owner, name, model);
        if (own !== undefined) return own;
    }
    const inPackage = constraint.package ? model.elements.get(`${constraint.package}::${name}`) : undefined;
    if (inPackage) return inPackage;
    const named = [...model.elements.values()].filter(e => e.shortName === name || e.id === name);
    return named.length === 1 ? named[0] : undefined;
}

/** Resolve a dotted reference chain (`a.b.c`) to an element or string value. */
function resolveChain(
    model: MemoModel,
    constraint: MemoElement,
    chain: string,
    as?: MemoElement,
    selfValue?: string,
): MemoElement | string | undefined {
    const [head, ...rest] = chain.split('.');
    let current: MemoElement | string | undefined = head === 'self' && selfValue !== undefined
        ? selfValue
        : resolveFirst(model, constraint, head, as);
    for (const segment of rest) {
        if (current === undefined || typeof current === 'string') throw new Error(`"${chain}": "${segment}" follows a value, not an element`);
        current = valueOf(current, segment, model);
    }
    return current;
}

/** Count the items in a resolved sequence/list value or element. */
function sequenceSize(model: MemoModel, value: MemoElement | string | undefined): number {
    if (value === undefined) return 0;
    if (typeof value === 'string') {
        const trimmed = value.trim();
        if (!trimmed || trimmed === '()') return 0;
        const inner = trimmed.startsWith('(') && trimmed.endsWith(')') ? trimmed.slice(1, -1).trim() : trimmed;
        if (!inner) return 0;
        return inner.split(',').map(s => s.trim()).filter(Boolean).length;
    }
    const owned = [...model.elements.values()].filter(e => e.owner === value.id).length;
    return owned > 0 ? owned : 1;
}

/** Evaluate a single library function argument as a plain number. */
function numericArg(
    model: MemoModel,
    constraint: MemoElement,
    arg: string,
    as?: MemoElement,
    selfValue?: string,
): number {
    const trimmed = arg.trim();
    if (PLAIN_NUMBER.test(trimmed)) return Number(trimmed);
    const resolved = resolveChain(model, constraint, trimmed, as, selfValue);
    if (typeof resolved !== 'string' || !PLAIN_NUMBER.test(resolved.trim())) {
        throw new Error(`"${trimmed}" is not a number`);
    }
    return Number(resolved.trim());
}

/** The text of an expression with every name replaced by its value as a string literal. */
function substitute(model: MemoModel, constraint: MemoElement, expression: string, as?: MemoElement, selfValue?: string): string {
    // String literals and quantity literals first, so what is inside them is not read as a name.
    const literals: string[] = [];
    const hold = (text: string) => { literals.push(text); return `\u0000${literals.length - 1}\u0000`; };
    let work = expression.replace(/"[^"]*"/g, hold).replace(QUANTITY_LITERAL, (_m, n: string, unit: string) => hold(JSON.stringify(`${n} [${unit}]`)));

    // Standard KerML/SysML library function calls (e.g. `SequenceFunctions::size(data)`,
    // `NumericalFunctions::abs(x)`, `NumericalFunctions::min(a, b)`).
    work = work.replace(/(?:[A-Za-z_]\w*::)+([A-Za-z_]\w*)\s*\(([^()]*)\)/g, (call, fn: string, rawArgs: string) => {
        const args = rawArgs.trim() ? rawArgs.split(',').map(a => a.trim()) : [];
        if (fn === 'size' || fn === 'isEmpty' || fn === 'notEmpty') {
            if (args.length !== 1) throw new Error(`${call} expects 1 argument`);
            const target = args[0];
            const val = PLAIN_NUMBER.test(target) || target.startsWith('\u0000')
                ? target
                : resolveChain(model, constraint, target, as, selfValue);
            const count = sequenceSize(model, val);
            if (fn === 'size') return hold(String(count));
            return hold(fn === 'isEmpty' ? String(count === 0) : String(count > 0));
        }
        if (fn === 'abs') {
            if (args.length !== 1) throw new Error(`${call} expects 1 argument`);
            return hold(String(Math.abs(numericArg(model, constraint, args[0], as, selfValue))));
        }
        if (fn === 'min' || fn === 'max') {
            if (args.length < 2) throw new Error(`${call} expects at least 2 arguments`);
            const nums = args.map(a => numericArg(model, constraint, a, as, selfValue));
            return hold(String(fn === 'min' ? Math.min(...nums) : Math.max(...nums)));
        }
        throw new Error(`library function "${call}" is not supported`);
    });

    work = work.replace(/[A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*/g, chain => {
        if (KEYWORDS.has(chain)) return chain;
        const current = resolveChain(model, constraint, chain, as, selfValue);
        if (current === undefined) throw new Error(`"${chain}" names nothing the model declares`);
        if (typeof current !== 'string') throw new Error(`"${chain}" is an element, not a value`);
        if (UNBOUND.test(current)) throw new Error(`"${chain}" has no value in the model`);
        // A plain number is a number: as a string literal, 640 <= 1920 compares as text and fails.
        if (PLAIN_NUMBER.test(current.trim())) return hold(current.trim());
        return hold(JSON.stringify(current));
    });
    return work.replace(/\u0000(\d+)\u0000/g, (_m, i: string) => literals[Number(i)]);
}

/**
 * The expression of a constraint typed by a definition: the definition's, each input name replaced by the
 * usage's binding for it. Undefined when the usage is not typed by a definition with an expression.
 */
function typedExpression(model: MemoModel, constraint: MemoElement): string | undefined {
    const typed = constraint.constraintDefinition;
    const body = typed ? model.elements.get(typed.id)?.attributes?.expression : undefined;
    if (!typed || !body) return undefined;
    // Names after a dot are features, not inputs; string literals are left alone.
    return body.replace(/"[^"]*"|(?<![\w.])[A-Za-z_]\w*/g, token =>
        Object.hasOwn(typed.inputs, token) ? `(${typed.inputs[token]})` : token);
}

/**
 * Evaluate every constraint element the model declares. A violated constraint is an error against the element
 * that owns it; one that cannot be evaluated is an info finding saying why, so it never reads as passed.
 */
export function validateModelConstraints(model: MemoModel): Violation[] {
    const violations: Violation[] = [];
    // Pass 1: evaluate `assume` constraints first (SysML v2 requirement preconditions).
    // An owner whose `assume constraint` evaluates to false is *not applicable* in the
    // current operating envelope — never an error — so its `require` constraints are skipped.
    const inapplicableOwners = new Set<string>();
    for (const element of model.elements.values()) {
        if (element.construct !== 'constraint' || element.isDefinition) continue;
        if (element.provenance?.declaration.origin === 'dependency') continue;
        const role = element.attributes.constraintRole ?? 'constraint';
        if (role !== 'assume') continue;
        const expression = element.attributes?.expression ?? typedExpression(model, element);
        if (!expression) continue;
        const owner = (element.owner ? model.elements.get(element.owner) : undefined) ?? element;
        try {
            if (!evaluateClosedExpression(substitute(model, element, expression), model)) {
                inapplicableOwners.add(owner.id);
            }
        } catch {
            // Unresolved assume constraint: do not falsely mark inapplicable; let require report info/error.
        }
    }

    // Pass 2: evaluate `require`, `assert`, and general constraints.
    for (const element of model.elements.values()) {
        if (element.construct !== 'constraint' || element.isDefinition) continue;
        if (element.provenance?.declaration.origin === 'dependency') continue;
        const expression = element.attributes?.expression ?? typedExpression(model, element);
        if (!expression) continue;
        const owner = (element.owner ? model.elements.get(element.owner) : undefined) ?? element;
        const finding = (severity: Violation['severity'], description: string): Violation => ({
            ruleId: MODEL_CONSTRAINT_RULE_ID, severity, description,
            elementId: owner.id, elementKind: owner.kind, elementName: owner.name, layer: owner.layer,
        });
        const role = element.attributes.constraintRole ?? 'constraint';
        if (role === 'assume') continue;
        if (role === 'require' && inapplicableOwners.has(owner.id)) continue;
        const names = namesRead(expression);
        // An `assert constraint` on an `attribute def` that references `self` constrains
        // each bound usage of that attribute def, not the definition itself.
        if (owner.isDefinition && owner.construct === 'attribute' && names.has('self')) {
            const ownerShort = owner.shortName ?? owner.id.split('::').pop()!;
            for (const candidate of model.elements.values()) {
                if (candidate.isDefinition || candidate.provenance?.declaration.origin === 'dependency') continue;
                const usageType = candidate.attributes?.usageType;
                const typedByOwner = candidate.kind === ownerShort || candidate.kind === owner.id
                    || usageType === ownerShort || usageType === owner.id;
                if (!typedByOwner) continue;
                const boundValue = candidate.attributes?.value ?? candidate.attributes?.defaultValue;
                if (boundValue === undefined || UNBOUND.test(boundValue)) continue;
                const againstUsage = (severity: Violation['severity'], description: string): Violation => ({
                    ruleId: MODEL_CONSTRAINT_RULE_ID, severity, description,
                    elementId: candidate.id, elementKind: candidate.kind, elementName: candidate.name, layer: candidate.layer,
                });
                try {
                    if (!evaluateClosedExpression(substitute(model, element, expression, candidate, boundValue), model)) {
                        violations.push(againstUsage('error', `${role} ${element.name} on ${owner.name} does not hold for ${candidate.name} (${boundValue}): ${expression}`));
                    }
                } catch (e) {
                    violations.push(againstUsage('info', `${role} ${element.name} on ${owner.name} was not evaluated for ${candidate.name}: ${e instanceof Error ? e.message : String(e)}`));
                }
            }
            continue;
        }
        try {
            if (!evaluateClosedExpression(substitute(model, element, expression), model)) {
                violations.push(finding('error', `${role} ${element.name} does not hold: ${expression}`));
            }
        } catch (e) {
            violations.push(finding('info', `${role} ${element.name} was not evaluated: ${e instanceof Error ? e.message : String(e)}`));
        }
        // What is asserted on a definition holds for every definition that specializes it. A form that gives a
        // value of its own to a name the constraint reads is judged with that value, against the form.
        if (!owner.isDefinition || owner === element) continue;
        for (const form of specializations(model, owner)) {
            if (!redefines(model, form, owner, names)) continue;
            const against = (severity: Violation['severity'], description: string): Violation => ({
                ruleId: MODEL_CONSTRAINT_RULE_ID, severity, description,
                elementId: form.id, elementKind: form.kind, elementName: form.name, layer: form.layer,
            });
            try {
                if (!evaluateClosedExpression(substitute(model, element, expression, form), model)) {
                    violations.push(against('error', `${role} ${element.name}, inherited from ${owner.name}, does not hold: ${expression}`));
                }
            } catch (e) {
                violations.push(against('info', `${role} ${element.name}, inherited from ${owner.name}, was not evaluated: ${e instanceof Error ? e.message : String(e)}`));
            }
        }
    }
    return violations;
}

/** The names an expression starts a reference with: what it reads from its owner's scope. */
function namesRead(expression: string): Set<string> {
    const names = new Set<string>();
    for (const m of expression.replace(/"[^"]*"/g, '').matchAll(/(?<![\w.])[A-Za-z_]\w*/g)) if (!KEYWORDS.has(m[0])) names.add(m[0]);
    return names;
}

/** Every definition that specializes `parent`, directly or through others. */
function specializations(model: MemoModel, parent: MemoElement): MemoElement[] {
    const index = directSpecializations(model);
    const found: MemoElement[] = [];
    const seen = new Set([parent.id]);
    for (let frontier = [parent]; frontier.length; ) {
        frontier = frontier.flatMap(f => index.get(f.id) ?? []).filter(el => !seen.has(el.id) && seen.add(el.id));
        found.push(...frontier);
    }
    return found;
}

/** Whether `form`, or a definition between it and `parent`, gives its own value to one of `names`. */
function redefines(model: MemoModel, form: MemoElement, parent: MemoElement, names: Set<string>): boolean {
    const seen = new Set<string>();
    for (let el: MemoElement | undefined = form; el && el.id !== parent.id && !seen.has(el.id); el = parentOf(model, el)) {
        seen.add(el.id);
        for (const name of names) {
            const value = el.attributes?.[name];
            if (value !== undefined && !UNBOUND.test(value)) return true;
        }
    }
    return false;
}
