// ─── One colour per kind, from the ontology ───────────────────────────────────
//
// Every view and every application draws a kind in the colour the ontology's
// `KindRendering` gives it, inherited along the specialization chain. A
// `KindRendering` that names no declared kind colours nothing and says nothing,
// so every name is checked here against the resolved registry.
// ─────────────────────────────────────────────────────────────────────────────

import { describe, it, expect } from 'vitest';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { compiledExample, compilerConfigured } from '../testing/compile-source.js';
import { resolveContentPackageRoot } from '../model/paths.js';
import { findSysmlFiles } from '../model/sysml-files.js';

// Each package colours its own kinds.
const RENDERING = findSysmlFiles(resolve(resolveContentPackageRoot(), 'src')).filter(file => /memo_rendering\w*\.sysml$/.test(file))
    .map(file => readFileSync(file, 'utf8')).join('\n');
const METADATA = ['src/foundation/core/elements/memo_elements.sysml', 'src/assurance/cybersecurity/memo_cybersecurity.sysml'];
const declared = [...RENDERING.matchAll(/kindName = "([^"]+)"; :>> kindColor = "([^"]+)"/g)].map(([, name, color]) => ({ name, color }));

describe.runIf(compilerConfigured)('kind colours', () => {
    it('name declared kinds, and each kind takes its nearest coloured supertype', async () => {
        const { registries = {} } = await compiledExample('ros-mobile-robot');
        const kinds = registries.kindRegistry!;
        expect(declared.filter(({ name }) => !kinds.getKind(name)).map(({ name }) => name)).toEqual([]);
        for (const { name, color } of declared) expect(kinds.colorOf(name)).toBe(color);
        // Inherited: a subsystem is a logical component, a ROS node a software element, a hazard a risk item.
        expect(kinds.colorOf('Subsystem')).toBe(kinds.colorOf('LogicalComponent'));
        expect(kinds.colorOf('RosNode')).toBe(kinds.colorOf('SoftwareElement'));
        expect(kinds.colorOf('Hazard')).toBe(kinds.colorOf('RiskItem'));
        // A risk descends from a requirement driver, but is drawn as what it is: a risk item.
        expect(kinds.colorOf('Risk')).toBe(kinds.colorOf('RiskItem'));
        // A component function has its own colour; a system function keeps the functional one.
        expect(kinds.colorOf('SystemFunction')).toBe(kinds.colorOf('MemoFunction'));
        expect(kinds.colorOf('ComponentFunction')).not.toBe(kinds.colorOf('SystemFunction'));
        // The client receives the resolved colour on every kind that has one.
        const dto = kinds.toDefinitionDTOs().find(kind => kind.name === 'Subsystem');
        expect(dto?.color).toBe(kinds.colorOf('LogicalComponent'));

        // What another format calls a kind names a declared kind too, and reaches the client on that kind.
        const terms = [...RENDERING.matchAll(/: ExchangeTerm \{.*kindName = "([^"]+)"/g)].map(([, name]) => name);
        expect(terms.filter(name => !kinds.getKind(name))).toEqual([]);
        expect(kinds.toDefinitionDTOs().flatMap(kind => kind.exchangeTerms ?? [])).toHaveLength(terms.length);
        expect(kinds.toDefinitionDTOs().find(kind => kind.name === 'ProcessingNode')?.exchangeTerms)
            .toContainEqual({ format: 'SPECTRA CSV 1.0 beta 1', column: 'Artifacts.Category', value: 'DSP', when: 'ProcessingNodeKind::DSP' });

        // A field of another format names MEMO features that exist, and is either filled or says why it is not.
        const fields = kinds.toDefinitionDTOs().find(kind => kind.name === 'ExchangeField')!.exchangeFields!;
        expect(fields.map(field => `${field.table}.${field.column}`)).toEqual([...RENDERING.matchAll(/: ExchangeField \{.*exchangeColumn = "([^"]+)"/g)].map(([, column]) => column));
        const relations = registries.relationshipRegistry!.toDefinitionDTOs();
        // A feature typed by any element (`ref exposedElement : MemoElement`) is not in the registry entry, so the declaration itself is read too.
        const texts = METADATA.map(path => readFileSync(resolve(resolveContentPackageRoot(), path), 'utf8')).join('\n');
        const declares = (kind: string, feature: string) => new RegExp(`\\b(?:attribute|ref|item|part) ${feature} :`)
            .test(new RegExp(` def (?:<\\w+> )?${kind} [^\\n]*\\{([\\s\\S]*?)\\n    \\}`).exec(texts)?.[1] ?? '');
        const states = (kind: string, feature: string): boolean => {
            const entry = kinds.getKind(kind);
            if (declares(kind, feature)) return true;
            if (!entry) return false;
            return [...(entry.attributeNames ?? []), ...(entry.items ?? []).map(item => item.name)].includes(feature)
                || [entry.superType, ...(entry.additionalSuperTypes ?? [])].some(parent => !!parent && states(parent.split('::').pop()!, feature));
        };
        expect(fields.flatMap(field => [...field.sources, ...(field.importedKind ? [field.importedKind] : [])]).filter(name => {
            const [kind, feature] = name.split('.');
            return feature ? !states(kind, feature) : !kinds.getKind(kind) && !relations.some(relation => relation.sysmlName === kind || relation.name.toLowerCase() === kind.toLowerCase());
        })).toEqual([]);
        expect(fields.filter(field => Boolean(field.blankReason) === Boolean(field.sources.length || field.derivation))).toEqual([]);
        // A reference that can name any element is a reference like the others.
        expect(kinds.getKind('AttackSurface')?.items).toContainEqual(expect.objectContaining({ name: 'exposedElement', isReference: true }));
        // A word that several kinds share says at most once which of them an import makes of it.
        const words = kinds.toDefinitionDTOs().flatMap(kind => kind.exchangeTerms ?? []).filter(term => term.importDefault).map(term => `${term.column} ${term.value}`);
        expect(words.length).toBeGreaterThan(0);
        expect(new Set(words).size).toBe(words.length);
        // Every word of a format is for a column the format has, and that the mapping fills.
        const columns = new Set(fields.filter(field => !field.blankReason).map(field => `${field.table}.${field.column}`));
        for (const need of ['Confidentiality', 'Integrity', 'Availability']) expect(columns).toContain(`Datatypes.${need}`);
        expect(kinds.toDefinitionDTOs().flatMap(kind => kind.exchangeTerms ?? []).map(term => term.column).filter(column => !columns.has(column) && column !== 'Datatypes.ImpactLevel')).toEqual([]);
    }, 240_000);
});
