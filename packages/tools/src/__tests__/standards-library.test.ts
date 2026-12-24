// The standards library: one file per standard in the ontology, read here.
// Adding a standard is one file and zero TypeScript; these tests hold the
// library, its regimes and the clause reference grammar to that. That every
// shipped document template's citation resolves against it is Architect's
// test, where the templates are.

import { describe, it, expect } from 'vitest';
import { loadStandardsLibrary, parseClauseReference, resolveClause } from '../validator/standards-library.js';

const library = loadStandardsLibrary();

describe('standards library', () => {
    it('is reachable from the installed ontology', () => {
        expect(library.sourceDir).not.toBeNull();
        expect(library.standards.size).toBeGreaterThan(0);
    });

    it('has no clause that composes into no standard', () => {
        // A clause with no containment link resolves to nothing and reports in
        // no coverage total — it is present in the file and absent from the
        // library, which is the silent-empty failure mode in miniature.
        expect(library.orphanClauses.map(c => c.name)).toEqual([]);
    });

    it('carries a clause number on every clause', () => {
        for (const std of library.standards.values()) {
            for (const [number, clause] of std.clauses) {
                expect(number, `${std.designation} ${clause.name}`).not.toBe('');
            }
        }
    });
});

describe('the regulatory regime axis', () => {
    it('reads the regime vocabulary from the ontology enum, not from TypeScript', () => {
        // If this list ever needs editing here, the axis has stopped being
        // ontology data. Adding UKCA must be one enum member and no TS change.
        expect(library.regimeVocabulary).toEqual(['CE', 'MDR', 'UKCA', 'FDA_510k', 'FDA_PMA']);
    });

    it('accepts only the qualified spelling of a regime', () => {
        expect(library.unknownRegimes).toEqual([]);
    });

    it('names exactly the standards no regime mandates', () => {
        // Empty `appliesToRegime` is an authored value meaning "no submission
        // regime requires this" — a method or reference standard. Because it
        // is meaningful, it must not also be able to mean "the author forgot",
        // so the regime-free set is pinned here. A pack that loses its regimes
        // fails this test instead of quietly dropping out of required().
        const regimeFree = [...library.standards.values()]
            .filter(s => s.regimes.length === 0)
            .map(s => s.designation)
            .sort();
        expect(regimeFree).toEqual([
            'IEC 60812:2018',
            'IEC 61025:2006',
            'IEC/TR 80002-1:2009',
            'ISO 14155:2026',
            'ISO/IEC/IEEE 42010:2022',
            'ISO/TR 20416:2020',
            'ISO/TR 24971:2020',
        ]);
    });

    it('cites only members the enum declares', () => {
        for (const std of library.standards.values()) {
            for (const regime of std.regimes) {
                expect(library.regimeVocabulary, std.designation).toContain(regime);
            }
        }
    });

    it('scopes 21 CFR Part 820 to the FDA regimes only', () => {
        // The axis is worth nothing if every standard applies everywhere. This
        // is the case that makes a CE-only project's report shorter than a
        // 510(k) project's.
        expect(library.standards.get('21 CFR Part 820')?.regimes).toEqual(['FDA_510k', 'FDA_PMA']);
        expect(library.standards.get('ISO 13485:2016')?.regimes).toEqual(['CE', 'MDR', 'UKCA', 'FDA_510k', 'FDA_PMA']);
    });

    it('scopes the EU MDR and the FDA labeling rule to their own market', () => {
        expect(library.standards.get('Regulation (EU) 2017/745')?.regimes).toEqual(['CE', 'MDR']);
        expect(library.standards.get('21 CFR Part 801')?.regimes).toEqual(['FDA_510k', 'FDA_PMA']);
    });
});

describe('clause reference grammar', () => {
    it('reads a bare entry against the document own standard', () => {
        const ref = parseClauseReference('5.4', 'IEC 62366-1:2015+AMD1:2020');
        expect(ref).toMatchObject({
            designation: 'IEC 62366-1:2015+AMD1:2020', clauseNumber: '5.4', qualified: false,
        });
    });

    it('reads a qualified entry against the designation it names', () => {
        const ref = parseClauseReference('ISO 14971:2019 §7', 'IEC 60812:2018');
        expect(ref).toMatchObject({
            designation: 'ISO 14971:2019', clauseNumber: '7', qualified: true,
        });
    });

    it('reads an annex section, which holds a section sign itself', () => {
        const result = resolveClause(library, 'Regulation (EU) 2017/745 §Annex I §23.4(j)');
        expect(result).toMatchObject({ ok: true, clause: { clauseNumber: 'Annex I §23.4(j)' } });
    });

    it('keeps amendments in the designation it matches on', () => {
        // Dropping "+AMD1:2020" is a CE/MDR regression, so the amended and
        // unamended designations must not be the same key.
        const ref = parseClauseReference('IEC 62366-1:2015 §5.4');
        expect(library.standards.has(ref.designation)).toBe(false);
        expect(library.standards.has('IEC 62366-1:2015+AMD1:2020')).toBe(true);
    });

    it('reports a designation the library does not carry', () => {
        const result = resolveClause(library, 'ISO 99999:2030 §1');
        expect(result.ok).toBe(false);
        expect(result.ok === false && result.reason).toBe('unknown-standard');
    });

    it('reports a clause the standard does not declare', () => {
        const result = resolveClause(library, 'IEC 62304:2006+AMD1:2015 §99.99');
        expect(result.ok).toBe(false);
        expect(result.ok === false && result.reason).toBe('unknown-clause');
    });
});
