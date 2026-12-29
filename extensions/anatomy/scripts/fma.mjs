// The FMA index, and the features each class declares. Shared by assign-systems.mjs and generate-fma.mjs.
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { gunzipSync } from 'node:zlib';

/**
 * The anatomy packages, in the order they depend on each other: the body system, and the package's folder. A class
 * names only classes of its own package and of those before it.
 */
export const SYSTEMS = [
    { system: 'general', folder: 'anatomy_general' },
    { system: 'cardiovascular', folder: 'anatomy_cardiovascular' },
    { system: 'nervous', folder: 'anatomy_nervous' },
    { system: 'musculoskeletal', folder: 'anatomy_musculoskeletal' },
    { system: 'integumentary', folder: 'anatomy_integumentary' },
    { system: 'endocrine', folder: 'anatomy_endocrine' },
    { system: 'digestive', folder: 'anatomy_digestive' },
    { system: 'respiratory', folder: 'anatomy_respiratory' },
    { system: 'urinary', folder: 'anatomy_urinary' },
    { system: 'reproductive', folder: 'anatomy_reproductive' },
    { system: 'body_regions', folder: 'anatomy_body_regions' },
];
/** The classes declared with their relations, with every class below them and every part of those. */
const WITH_RELATIONS = ['OrganSystem', 'CardinalBodyPart', 'Organ', 'Artery', 'Vein', 'Nerve'];

export const root = dirname(dirname(fileURLToPath(import.meta.url)));
export const index = JSON.parse(gunzipSync(readFileSync(join(root, 'data', 'fma-index.json.gz'))).toString('utf8'));
/** @type {Record<string, [string, string | null, string, string | null, [string, string][], string]>} name, parent, home, definition, relations, body system */
export const classes = index.classes;
const { relations, source } = index;
export const ids = Object.keys(classes);

export const children = new Map();
for (const id of ids) {
    const parent = classes[id][1];
    if (parent) children.set(parent, [...(children.get(parent) ?? []), id]);
}
export const idOf = new Map(ids.map(id => [classes[id][0], id]));

export const detailed = new Set();
const queue = WITH_RELATIONS.map(name => {
    if (!idOf.has(name)) throw new Error(`The index has no class ${name}`);
    return idOf.get(name);
});
const below = new Set();
while (queue.length) {
    const id = queue.pop();
    if (below.has(id)) continue;
    below.add(id);
    queue.push(...(children.get(id) ?? []));
}
queue.push(...below);
while (queue.length) {
    const id = queue.pop();
    if (detailed.has(id)) continue;
    detailed.add(id);
    for (const [relation, target] of classes[id][4]) if (relations[relation]?.composite) queue.push(target);
}

// Names a feature may not have. Only a composite feature is named after its class alone, in camel case.
const KEYWORDS = new Set(['end', 'part', 'port', 'state', 'item', 'view', 'case', 'use', 'first', 'then', 'ref', 'in', 'out', 'all', 'do', 'if', 'or', 'and', 'not', 'action', 'flow', 'language', 'event', 'individual', 'occurrence', 'return', 'member', 'connection', 'interface']);
const camel = name => name.charAt(0).toLowerCase() + name.slice(1);

/**
 * How a relation is stated from its other end. A class names nothing of a later package, so where FMA states a relation
 * that way (the adrenal gland is anterior to the diaphragm), the later class states it (the diaphragm is posterior to
 * the adrenal gland).
 */
const OPPOSITE = {
    anterior_to: 'posterior_to', superior_to: 'inferior_to', direct_left_of: 'direct_right_of', medial_to: 'lateral_to',
    proximal_to: 'distal_to', anteroinferior_to: 'posterosuperior_to', anterosuperior_to: 'posteroinferior_to',
    anterolateral_to: 'posteromedial_to', anteromedial_to: 'posterolateral_to', superolateral_to: 'inferomedial_to', superomedial_to: 'inferolateral_to',
    bounded_by: 'is_boundary_of', contained_in: 'contains', surrounded_by: 'surrounds', nerve_supply: 'nerve_supply_of', attaches_to: 'receives_attachment_of',
};
for (const [relation, opposite] of Object.entries(OPPOSITE)) OPPOSITE[opposite] = relation;
for (const both of ['adjacent_to', 'articulates_with', 'connected_to', 'continuous_with']) OPPOSITE[both] = both;
// These have no opposite, and are stated as the wider relation they are a kind of.
Object.assign(OPPOSITE, { has_insertion: 'receives_attachment_of', lymphatic_drainage: 'connected_to', continuous_distally_with: 'continuous_with', left_lateral_to: 'medial_to', right_lateral_to: 'medial_to' });
/** The package a class is in, as its place in SYSTEMS; 0 for all before assign-systems.mjs has run. */
export const place = id => Math.max(0, SYSTEMS.findIndex(({ system }) => system === classes[id][5]));

/** Each class's relations, stated by the class of the later package where the two are apart. */
function relationsByPackage() {
    const stated = new Map([...detailed].map(id => [id, classes[id][4].filter(([relation]) => relations[relation])]));
    for (const [id, own] of [...stated]) {
        const later = own.filter(([relation, target]) => !relations[relation].composite && place(target) > place(id));
        if (later.length === 0) continue;
        stated.set(id, stated.get(id).filter(each => !later.includes(each)));
        for (const [relation, target] of later) {
            const opposite = OPPOSITE[relation];
            if (!opposite) throw new Error(`${classes[id][0]} states ${relation} of ${classes[target][0]}, which is in a later package`);
            const theirs = stated.get(target) ?? [];
            if (!theirs.some(([r, t]) => r === opposite && t === id)) stated.set(target, [...theirs, [opposite, id]]);
        }
    }
    return stated;
}

/** The features each class declares, named and resolved against what it inherits; `byPackage` false states them as FMA does. */
export function featuresOfClasses(byPackage = true) {
    const stated = byPackage ? relationsByPackage() : new Map([...detailed].map(id => [id, classes[id][4].filter(([relation]) => relations[relation])]));
    const owned = new Map();
    const visible = new Map();
    function featuresOf(id) {
        if (visible.has(id)) return visible.get(id);
        const parent = classes[id][1];
        const inherited = new Map(parent && id !== index.root ? featuresOf(parent) : []);
        const mine = [];
        if (stated.has(id)) {
            const own = stated.get(id);
            const baseName = ([relation, target]) => {
                const { composite, prefix } = relations[relation];
                const name = composite ? camel(classes[target][0]) : prefix + classes[target][0];
                return KEYWORDS.has(name) ? `${name}_` : name;
            };
            const counts = new Map();
            for (const rel of own) counts.set(baseName(rel), (counts.get(baseName(rel)) ?? 0) + 1);
            const taken = new Set();
            for (const rel of own) {
                const [relation, target] = rel;
                const kind = relations[relation].composite ? 'part' : 'ref part';
                let name = baseName(rel);
                if (counts.get(name) > 1) name = `${name}As${relations[relation].suffix}`;
                const prior = inherited.get(name);
                if (prior && prior.relation === relation && prior.target === target) continue;
                let redefines = false;
                if (prior) {
                    if (prior.kind === kind) redefines = true;
                    else name = `${name}As${relations[relation].suffix}`;
                }
                if (taken.has(name)) continue;
                taken.add(name);
                mine.push({ name, kind, redefines, target, relation });
            }
        }
        owned.set(id, mine);
        for (const feature of mine) inherited.set(feature.name, feature);
        visible.set(id, inherited);
        return inherited;
    }
    for (const id of ids) featuresOf(id);
    return owned;
}
