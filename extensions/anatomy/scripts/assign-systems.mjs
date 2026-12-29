// Give every class of the FMA index its body system, which is the package it is published in.
//
//     node extensions/anatomy/scripts/assign-systems.mjs    (after scripts/build_fma_index.py)
//
// Sysand takes archives of 1 MiB at most, and a model of the heart needs no skeleton, so anatomy is published by
// body system. FMA's own hierarchy sorts classes by what they are (a surface, a cavity, a layer) and not by where
// they belong, so the system comes from, in this order: the organ system FMA files the class under; the class it is
// of (`SurfaceOfStomach`) or a part of; its name; its parent.
//
// The packages must not depend on each other in a circle. A class whose parent or part is in a later package (SYSTEMS
// in fma.mjs) moves there, or brings that down where it moves less. For a place or a supply only a few small classes
// move; what is left the later class states (OPPOSITE in fma.mjs). The result is stored in the index, so that a class
// stays in its package from one release to the next.
import { writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { gzipSync } from 'node:zlib';
import { SYSTEMS, children, classes, featuresOfClasses, idOf, ids, index, root } from './fma.mjs';

const owned = featuresOfClasses(false);
const rank = new Map(SYSTEMS.map(({ system }, at) => [system, at]));
/** The organ system and body region FMA files a class under, by the start of its home. */
const HOMES = [
    ['cardiovascular', 'cardiovascular'], ['nervous', 'nervous'], ['musculoskeletal', 'musculoskeletal'], ['fascial', 'musculoskeletal'],
    ['alimentary', 'organs'], ['respiratory', 'organs'], ['urinary', 'organs'], ['genital', 'organs'], ['integumentary', 'organs'],
    ['head', 'region'], ['limb', 'region'], ['body_proper', 'region'], ['left_half', 'region'], ['right_half', 'region'],
    ['lower_part', 'region'], ['upper_part', 'region'],
];
const NAMES = [
    ['nervous', /Nerve|Neur|Gangli|Brain|Cortex|Cortical|Gyrus|Sulcus|Nucle(us|i)|Spinal|Cereb|Thalam|NervePlexus|WhiteMatter|GrayMatter|Axon|Dendrit|Fasciculus|Tract\b|Medulla|Pons|Retina|Eye|Cochlea|Tectum|Lemnisc|Synap/],
    ['cardiovascular', /Arter|Vein|Venous|Venule|Vascul|Capillar|Lymph|Aort|Heart|[Cc]ardi|Atri(um|al)|Ventric|VenaCava|Mitral|Tricuspid|Valve|Sinusoid|Spleen|Splenic|Thymus|Blood|Hemat|Trunk/],
    ['musculoskeletal', /Muscl|Bone|Bony|Joint|Ligament|Tendon|Cartilag|Vertebra|Rib\b|Rib[A-Z]|Costal|Skelet|Aponeuros|Fascia|Phalan|Metacarp|Metatars|Carpal|Tarsal|Femur|Tibia|Fibula|Humer|Radius|Ulna|Scapula|Clavic|Pelvi|Cranial|Skull|Mandib|Maxill|Synovi|Bursa|Interverteb|Sternum|Acetab|Osteo|Chondr|Myo|Foramen|Spinous|Lamina|Sutur/],
    ['organs', /Gastr|Stomach|Intestin|Colon|Colic|Rect|Anal|Duoden|Jejun|Ile(um|al)|Esophag|Liver|Hepat|Pancrea|Bili|Gallbladder|Lung|Bronch|Pulmon|Trache|Laryn|Pharyn|Nasal|Kidney|Renal|Neph|Ureter|Urin|Urethr|Bladder|Uter(us|ine)|Ovar|Testi|Prostat|Vagin|Penis|Penile|Skin|Hair|Derm|Tooth|Teeth|Dental|Molar|Incisor|Premolar|Canine|Gingiv|Tongue|Lingual|Saliv|Parotid|Gland|Tonsil|Vulva|Clitor|Scrot|Epididym|Deferen|Seminal|Mammary|Breast|Placent|Periton|Mesenter|Pleur|Thyroid|Adren|Pituit|Omentum|Nail|Lip\b|Mucosa/],
];

const named = name => NAMES.find(([, words]) => words.test(name))?.[0];

const system = new Map();
for (const id of ids) {
    const home = HOMES.find(([start]) => classes[id][2].startsWith(start));
    // A region holds what has no system of its own: FMA files the liver under the trunk.
    if (home) system.set(id, home[1] === 'region' ? named(classes[id][0]) ?? 'region' : home[1]);
}
/** A class with every class below it. */
function below(...names) {
    const found = names.map(name => idOf.get(name));
    for (const id of found) found.push(...(children.get(id) ?? []));
    return found;
}
// A body region (the hand, the shoulder) holds bones, vessels and nerves alike.
const regions = below('CardinalBodyPart', 'SubdivisionOfCardinalBodyPart');
for (const id of regions) system.set(id, 'region');
/** The class `XOfY` is of. */
const wholeOf = name => {
    for (const { index: at } of name.matchAll(/Of(?=[A-Z])/g)) if (idOf.has(name.slice(at + 2))) return idOf.get(name.slice(at + 2));
    return undefined;
};
for (let before = -1; before !== system.size;) {
    before = system.size;
    const wholes = new Map();
    for (const id of ids) {
        if (!system.has(id)) continue;
        for (const { kind, target } of owned.get(id)) {
            if (kind !== 'part' || system.has(target)) continue;
            const votes = wholes.get(target) ?? wholes.set(target, new Map()).get(target);
            votes.set(system.get(id), (votes.get(system.get(id)) ?? 0) + 1);
        }
    }
    for (const id of ids) {
        if (system.has(id)) continue;
        const name = classes[id][0];
        const whole = wholeOf(name);
        if (whole && system.has(whole)) { system.set(id, system.get(whole)); continue; }
        const votes = [...(wholes.get(id) ?? [])].sort((a, b) => b[1] - a[1]);
        if (votes.length && votes[0][1] >= 0.8 * votes.reduce((sum, [, n]) => sum + n, 0) && /Left|Right|Of/.test(name)) system.set(id, votes[0][0]);
    }
}
for (const id of ids) {
    const own = !system.has(id) && named(classes[id][0]);
    if (own) system.set(id, own);
}
const inherited = id => {
    if (!system.has(id)) system.set(id, id === index.root ? 'general' : inherited(classes[id][1]));
    return system.get(id);
};
ids.forEach(inherited);
// The left and the right one are in the system of the structure they are a side of, which may be known from them only.
const sides = new Map();
for (const id of ids) {
    const parent = classes[id][1];
    if (parent && classes[id][0].replace(/Left|Right/, '') === classes[parent][0]) sides.set(parent, [...(sides.get(parent) ?? []), id]);
}
for (const [id, pair] of sides) {
    const filed = [id, ...pair].map(each => system.get(each)).find((each, i, all) => each !== 'general' && each !== 'region' && all.filter(other => other === each).length * 2 >= all.length)
        ?? [id, ...pair].map(each => system.get(each)).find(each => each !== 'general' && each !== 'region') ?? system.get(id);
    for (const each of [id, ...pair]) system.set(each, filed);
}
// A class whose subclasses belong to several systems is general, and so is all above it.
for (const id of ids) {
    let parent = classes[id][1];
    if (!parent || system.get(parent) === system.get(id)) continue;
    for (; parent && system.get(parent) !== 'general'; parent = classes[parent][1]) system.set(parent, 'general');
}

const needs = new Map(ids.map(id => [id, [...new Set([...(classes[id][1] ? [classes[id][1]] : []), ...owned.get(id).filter(({ kind }) => kind === 'part').map(({ target }) => target)])]]));
const neededBy = new Map(ids.map(id => [id, []]));
for (const [id, targets] of needs) for (const target of targets) neededBy.get(target).push(id);

/** Every class reached from `start` along `edges` that `keep` accepts, up to `limit` of them. */
function reach(start, edges, keep, limit = Infinity) {
    const seen = new Set([start]);
    const queue = [start];
    while (queue.length && seen.size <= limit) for (const next of edges.get(queue.pop())) if (!seen.has(next) && keep(next)) { seen.add(next); queue.push(next); }
    return seen;
}
const at = new Map(ids.map(id => [id, rank.get(system.get(id))]));
let brought = 0;
/** An organ with a system of its own stays in it: what is made of it goes to it. */
const fixed = new Set();
for (const id of below('Organ')) if (!['general', 'region'].includes(system.get(id))) fixed.add(id);
for (const id of regions) if (system.get(id) === 'region') fixed.add(id);
/** Bring a class down to `low`, with all it names that is above. */
function bring(target, low, limit) {
    const down = reach(target, needs, next => at.get(next) > low, limit);
    if (down.size > limit || [...down].some(each => fixed.has(each))) return false;
    for (const each of down) { at.set(each, low); brought++; }
    return true;
}
// The part of an organ is with the organ: down to where the last of its wholes is.
for (let changed = true; changed;) {
    changed = false;
    for (const id of ids) {
        const users = neededBy.get(id).filter(user => classes[user][1] !== id);
        if (users.length === 0) continue;
        const highest = Math.max(...users.map(user => at.get(user)));
        if (highest < at.get(id) && bring(id, highest, 500)) changed = true;
    }
}
for (const id of ids) {
    for (const target of needs.get(id)) {
        const low = at.get(id);
        if (at.get(target) <= low) continue;
        // Down when that moves fewer classes than would go up.
        bring(target, low, reach(id, neededBy, next => at.get(next) < at.get(target), 2000).size);
    }
}
let moved = 0;
/** What names a class of a later package goes there. */
function lift(...queue) {
    while (queue.length) {
        const id = queue.pop();
        for (const next of neededBy.get(id)) if (at.get(next) < at.get(id)) { at.set(next, at.get(id)); queue.push(next); moved++; }
    }
}
lift(...ids);
// A place or a supply is no reason to move an organ, but a few small classes move for it.
const FEW = 40;
for (let changed = true, pass = 0; changed && pass < 20; pass++) {
    changed = false;
    for (const id of ids) for (const { target } of owned.get(id)) {
        if (at.get(target) <= at.get(id)) continue;
        if (bring(target, at.get(id), FEW)) { changed = true; continue; }
        const up = reach(id, neededBy, next => at.get(next) < at.get(target), FEW);
        if (up.size > FEW || [...up].some(each => fixed.has(each))) continue;
        at.set(id, at.get(target)); lift(id); changed = true;
    }
}
for (const id of ids) for (const target of needs.get(id)) if (at.get(target) > at.get(id)) throw new Error(`${classes[id][0]} names ${classes[target][0]} of a later package`);

for (const id of ids) classes[id][5] = SYSTEMS[at.get(id)].system;
writeFileSync(join(root, 'data', 'fma-index.json.gz'), gzipSync(JSON.stringify(index), { level: 9 }));
const counts = SYSTEMS.map((entry, i) => `${entry.system} ${[...at.values()].filter(value => value === i).length}`);
console.log(`${ids.length} classes: ${counts.join(', ')} (${brought} brought down, ${moved} moved up)`);
