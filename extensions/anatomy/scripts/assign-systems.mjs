// Give every class of the FMA index its body system, which is the package it is published in.
//
//     node extensions/anatomy/scripts/assign-systems.mjs    (after scripts/build_fma_index.py)
//
// Sysand takes archives of 1 MiB at most, and a model of the heart needs no skeleton, so anatomy is published by
// body system. FMA's own hierarchy sorts classes by what they are (a surface, a cavity, a layer) and not by where
// they belong, so the system comes from, in this order: the kind it is (a tooth is with Tooth); its name; the organ
// system FMA files it under; the class it is of (`SurfaceOfStomach`) or a part of; its parent.
//
// The packages must not depend on each other in a circle. A class whose parent or part is in a later package (SYSTEMS
// in fma.mjs) moves there, or brings that down where it moves less. Any other relation moves nothing: the later class
// states it (OPPOSITE in fma.mjs). The result is stored in the index, so that a class stays in its package from one
// release to the next.
import { writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { gzipSync } from 'node:zlib';
import { SYSTEMS, children, classes, featuresOfClasses, idOf, ids, index, root } from './fma.mjs';

const owned = featuresOfClasses(false);
const rank = new Map(SYSTEMS.map(({ system }, at) => [system, at]));
/** The organ system and body region FMA files a class under, by the start of its home. */
const HOMES = [
    ['cardiovascular', 'cardiovascular'], ['nervous', 'nervous'], ['musculoskeletal', 'musculoskeletal'], ['fascial', 'musculoskeletal'],
    ['alimentary', 'digestive'], ['respiratory', 'respiratory'], ['urinary', 'urinary'], ['genital', 'reproductive'], ['integumentary', 'integumentary'],
    ['head', 'body_regions'], ['limb', 'body_regions'], ['body_proper', 'body_regions'], ['left_half', 'body_regions'], ['right_half', 'body_regions'],
    ['lower_part', 'body_regions'], ['upper_part', 'body_regions'],
];
/** What a name says, the surest first: a vessel or a nerve of an organ is a vessel or a nerve, a tooth is no bone. */
const NAMES = [
    ['nervous', /Nerve|Gangli|NeuralNetwork|Sympathetic|Splanchnic|Third(?=Ventricle)|Fourth(?=Ventricle)|Lateral(?=Ventricle)|VentricleOfBrain/],
    ['integumentary', /^(Skin|Integument|(Left|Right)?SuperficialFascia)Of|SuperficialFascia$/],
    ['cardiovascular', /Arter(y|ies|ial|iole)|Vein|Venous|Venule|Vasculature|Vascular(Tree|Network|Bed|System)|Capillar|Lymph|Aort|VenaCava|VenaeCavae|Heart|Cardiac|[a-z]card(ium|ial)|PapillaryMuscle|Pectinate|(?<!Alveolar)Atri(um|al|a)(?=[A-Z]|$)|Atrioventricular|Interventricular(?!Foramen)|Ventricle|Mitral|Tricuspid|Pulmonary(Valve|Trunk)|PulmonoVentricular/],
    ['musculoskeletal', /ToothSocket|ToothBonySocket/],
    ['digestive', /Tooth|Teeth|Dent(al|ition|in\b|inOf)|dental(?=[A-Z]|$)|Enamel|Gingiv|Cementum|Periodont|Incisor|Molar|CanineT|Jaw|Periton|LesserSac|GreaterSac|Omentum|Mesenter|Meso(colon|appendix|rectum)|(Gastro|Spleno|Hepato|Phreno)[a-z]+(Ligament|Fold)|Mouth|Palate/],
    ['nervous', /Lens(?=[A-Z]|$)|Vitreous|Conjunctiva|Cornea|Iris|Pupillae|Choroid|Ciliary|Sclera|Lacrimal|Nasolacrimal|Eyeball|Retina/],
    ['body_regions', /(?<!Ethmoidal)Labyrinth|Cochlea|Semicircular|MiddleEar|InternalEar|Tympan|Malleus|Incus|Stapes|Utricle|Saccule|(Pelvic|Pectoral)Girdle|UrogenitalDiaphragm|PerinealMembrane|(Content|Viscera)Of|Compartment/],
    ['endocrine', /[Tt]hyroid(?!Cartilage|Muscle|Membrane|Fascia|Lig)|Adren|Suprarenal|Pituit|[Hh]ypophys|Pineal|Endocrine(System|Gland)/],
    ['urinary', /Urethra/],
    ['reproductive', /Uter(us|ine)|Ovar|Ovum|Oocyt|Testi[sc]|Sperm|Prostat|Vagin|Vulva|Clitor|Epididym|Deferen|SeminalV|Seminif|Ejaculatory|Lactifer|MammaryG|Placent|CorpusLuteum|Endometri|Myometri|ThecaFoll|Theca(Ex|In)|ZonaPell|Cumulus|GenitalDuct|EfferentDuctule|VestibularGland|Hymen|Penis|Penile|Pudend|[Ss]crot|Labi(um|a)M|Breast|Prepu/],
    ['musculoskeletal', /Bone(?!Marrow)|Bony|Osseous|Vertebra|Joint|Tendon|Mandib|Maxill(a|ary)(?=[A-Z]|$)|Skelet|Muscle(?!Layer|Coat|Tissue|Cell|Fiber)|Musculature|Femur|Tibia|Fibula|Humerus|Radius|Ulna|Scapula|Clavic|Sternum|Phalanx|Phalanges|Metacarpal|Metatarsal|Cartilage(?!OfLaryn|OfTrach|OfBronch)|Rib(?=[A-Z]|$)/],
    ['urinary', /Kidney|(?<!Peri|Para)Renal|Neph|Ureter|Urin|Glomerul|MinorCaly|MajorCaly/],
    ['respiratory', /Lung|Bronch|Pulmon|Trache|Laryn|Glott|[Ee]piglott|Pleur|Alveolar(Duct|Sac)|NasalC(avity|onduit)|InternalNose|RespiratoryTract/],
    ['digestive', /Gastr(?!ocnem)|Stomach|Intestin|Colon|Colic|Rect(um|al)|Anal(?=[A-Z])|Duoden|Jejun|Ile(um|al)|Esophag|Liver|Hepat|Pancrea|Bili|Bile|PortalT|PortalL|Gallbladder|Pharyn|Tongue|Lingual|Saliv|Parotid|Tonsil|Appendix|Submandibular|Sublingual/],
    ['cardiovascular', /Spleen|Splenic|Thym(us|ic)|Blood|Hemat/],
    ['nervous', /Neur|Brain|Gyrus|Sulcus|Spinal(Cord|D|P)|Cereb|[Tt]halam|WhiteMatter|GrayMatter|Axon|Dendrit|Pons(?=[A-Z]|$)|Tectum|Lemnisc|Synap|[Mm]ening|(Dura|Pia)Mater|Arachnoid|MedullaOblong/],
    ['integumentary', /Skin|Hair|Derm|Nail|Sebaceous|Sweat|Integument/],
];
/** Muscles and fascicles of an organ, which are not with the muscles of the skeleton. */
const ITS_OWN = /CardiacMuscle|Myocard|OfHeart$|Iris|Pupillae|Ciliary(Muscle|Body)|^SkinOf|SuperficialFasciaOf/;
/** Words that say less, for a class with nothing better. */
const HINTS = [
    ['nervous', /Cortex|Cortical|Nucleus|Nuclei|Fasciculus|Tract\b/],
    ['cardiovascular', /Valve|Sinusoid/],
    ['respiratory', /Arytenoid/],
    ['reproductive', /Uterotubal|Bartholin/],
    ['musculoskeletal', /Muscl|Myotendin|Intercostal|Gluteal|Iliac|Inguinal|Sciatic|Obturator|Coraco|Ligament|Cartilag|Costal|Aponeuros|Fascia|Phalan|Carpal|Tarsal|Cranial|Skull|Synovi|Bursa|Interverteb|Acetab|Osteo|Chondr|Foramen|Spinous|Sutur/],
];
const said = (words, name) => words.find(([, pattern]) => pattern.test(name))?.[0];
const named = name => said(NAMES, name);

const system = new Map();
/** A class with every class below it. */
function below(...names) {
    const found = names.map(name => idOf.get(name));
    for (const id of found) found.push(...(children.get(id) ?? []));
    return found;
}
// A body region (the hand, the shoulder) holds bones, vessels and nerves alike. FMA counts the mouth, the breast and the
// external genitals as regions too, and names them in the system they belong to.
const regions = below('CardinalBodyPart', 'SubdivisionOfCardinalBodyPart');
for (const id of regions) {
    const own = [['digestive', /Mouth|Lip(?=[A-Z]|$)|Vermilion|Cheek|Philtrum|Chin(?=[A-Z]|$)/], ['reproductive', /Penis|[Ss]crot|MonsPubis|Clitor|Labi(um|a)M|Vulva|Breast|Nipple|Areola|Pudend|Hymen|Prepu/]];
    system.set(id, said(own, classes[id][0]) ?? 'body_regions');
}
// The kinds of a structure are of its system: every tooth is with Tooth.
for (const id of below(classes[index.root][0])) {
    if (system.has(id)) continue;
    const above = system.get(classes[id][1]);
    const own = above && above !== 'body_regions' && !ITS_OWN.test(classes[id][0]) ? above : named(classes[id][0]);
    if (own) system.set(id, own);
}
for (const id of ids) {
    const home = system.has(id) ? undefined : HOMES.find(([start]) => classes[id][2].startsWith(start))?.[1];
    // FMA files the liver under the trunk, so a region is the last thing to go by.
    if (home && home !== 'body_regions') system.set(id, home);
}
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
        const whole = system.get(wholeOf(name));
        if (whole) { system.set(id, whole === 'body_regions' ? said(HINTS, name) ?? whole : whole); continue; }
        const votes = [...(wholes.get(id) ?? [])].sort((a, b) => b[1] - a[1]);
        if (votes.length && votes[0][1] >= 0.8 * votes.reduce((sum, [, n]) => sum + n, 0) && /Left|Right|Of/.test(name)) system.set(id, votes[0][0]);
    }
}
for (const id of ids) {
    if (system.has(id)) continue;
    const own = said(HINTS, classes[id][0]) ?? HOMES.find(([start]) => classes[id][2].startsWith(start))?.[1];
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
    const filed = [id, ...pair].map(each => system.get(each)).find((each, i, all) => each !== 'general' && each !== 'body_regions' && all.filter(other => other === each).length * 2 >= all.length)
        ?? [id, ...pair].map(each => system.get(each)).find(each => each !== 'general' && each !== 'body_regions') ?? system.get(id);
    if (system.get(id) !== 'body_regions' || !regions.includes(id)) for (const each of [id, ...pair]) system.set(each, filed);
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
for (const id of below('Organ')) if (!['general', 'body_regions'].includes(system.get(id))) fixed.add(id);
for (const id of regions) if (system.get(id) === 'body_regions') fixed.add(id);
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
// A kind that an earlier package has one of is shared by both: Nerve, for the nerves of the heart, is a general type.
for (const id of ids) if (children.has(id) && !classes[id][0].includes('Of') && at.get(id) < rank.get(system.get(id))) bring(id, 0, 100);
let moved = 0;
/** What names a class of a later package goes there. */
function lift(...queue) {
    while (queue.length) {
        const id = queue.pop();
        for (const next of neededBy.get(id)) if (at.get(next) < at.get(id)) { at.set(next, at.get(id)); queue.push(next); moved++; }
    }
}
lift(...ids);
for (const id of ids) for (const target of needs.get(id)) if (at.get(target) > at.get(id)) throw new Error(`${classes[id][0]} names ${classes[target][0]} of a later package`);

for (const id of ids) classes[id][5] = SYSTEMS[at.get(id)].system;
writeFileSync(join(root, 'data', 'fma-index.json.gz'), gzipSync(JSON.stringify(index), { level: 9 }));
const counts = SYSTEMS.map((entry, i) => `${entry.system} ${[...at.values()].filter(value => value === i).length}`);
console.log(`${ids.length} classes: ${counts.join(', ')} (${brought} brought down, ${moved} moved up)`);
