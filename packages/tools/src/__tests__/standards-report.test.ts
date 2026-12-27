// The clause coverage report: required, claimed, evidenced.
//
// What these tests hold: a clause nobody claims must show up as a row, not as
// an absence. The hand-written matrix this work replaces could go empty and
// still read as a clean audit; the whole point of generating it is that an
// unclaimed clause is visible. Several tests below exist only to pin that.

import { describe, it, expect } from 'vitest';
import { loadStandardsLibrary } from '../validator/standards-library.js';
import {
    computeStandardsReport, filterStandardsReport, readDeclaredRegimes, byClauseNumber,
} from '../validator/standards-report.js';
import { standardsFixture } from '../testing/index.js';

const { element, relationship, model, sampleProject, iec62304, clause, reportFor } = standardsFixture;
const library = loadStandardsLibrary();

// ─── required / claimed / evidenced ───────────────────────────────────────────

describe('the three sets', () => {
    it('requires every clause of a standard the declared regimes reach', () => {
        const report = reportFor(['CE']);
        expect(iec62304(report).required).toBe(true);
        expect(iec62304(report).totals.clauses).toBeGreaterThan(10);
    });

    it('renders an unclaimed clause as a gap row rather than omitting it', () => {
        // The Phase 4 decision, pinned. An unclaimed clause is the evidence an
        // auditor came for; a report that drops it makes an unstarted project
        // and a finished one look the same.
        const report = reportFor();
        const unclaimed = iec62304(report).clauses.filter(c => c.status === 'gap');
        expect(unclaimed.length).toBeGreaterThan(0);
        expect(iec62304(report).clauses).toHaveLength(iec62304(report).totals.clauses);
    });

    it('counts a ConformsTo edge as a claim', () => {
        expect(clause(reportFor(), '5.3').claimants.map(c => c.elementId)).toEqual(['reqArch']);
    });

    it('counts a claim with no evidence as claimed, not evidenced', () => {
        expect(clause(reportFor(), '5.3').status).toBe('claimed');
        expect(clause(reportFor(), '5.3').evidence).toEqual([]);
    });

    it('counts verification and approval reached from the claim as evidence', () => {
        const row = clause(reportFor(), '5.2.2');
        expect(row.status).toBe('evidenced');
        expect(row.evidence.map(e => e.category).sort()).toEqual(['approval', 'verification']);
    });

    it('does not count an unapproved controlled document as approval evidence', () => {
        // Evidence that has not been approved is exactly what an auditor is
        // looking for the absence of, so a draft must not read as evidenced.
        const draft = model(
            [
                element('reqLogging', 'Requirement'),
                element('docSrs', 'MarkdownDocumentSource', { approvalStatus: 'draft' }),
            ],
            [
                relationship('conformsTo', 'reqLogging', 'iec62304Clause5_2_2'),
                relationship('tracesToDocument', 'iec62304Clause5_2_2', 'docSrs'),
            ],
        );
        const report = computeStandardsReport({ library, model: draft, regimes: ['CE'] });
        expect(clause(report, '5.2.2').status).toBe('claimed');
    });

    it('counts the clauses a caller supplies as claimed', () => {
        // MEMO Tools reads no documents; a caller that does (Architect, its DHF
        // documents) passes the clauses they cite, and each is a claim.
        const report = computeStandardsReport({
            library, model: sampleProject(), regimes: ['CE'], documentClauses: [{
                documentId: 'DOC-RMP-001', documentTitle: 'Risk Management Plan',
                designation: 'ISO 14971:2019', clauseNumber: '4.4',
            }],
        });
        const iso14971 = report.standards.find(s => s.designation === 'ISO 14971:2019')!;
        expect(iso14971.clauses.find(c => c.clauseNumber === '4.4')?.status).toBe('claimed');
    });

    it('reports every clause as a gap when the project has no model', () => {
        const report = computeStandardsReport({ library, regimes: ['CE'] });
        expect(report.totals.claimed).toBe(0);
        expect(report.totals.gaps).toBe(report.totals.clauses);
    });
});

// ─── Regime scoping ───────────────────────────────────────────────────────────

describe('regime scoping', () => {
    it('pulls 21 CFR Part 820 into a 510(k) report and leaves it out of a CE one', () => {
        const ce = computeStandardsReport({ library, regimes: ['CE'] });
        const fda = computeStandardsReport({ library, regimes: ['FDA_510k'] });
        expect(ce.standards.map(s => s.designation)).not.toContain('21 CFR Part 820');
        expect(fda.standards.map(s => s.designation)).toContain('21 CFR Part 820');
        // Part 820 applies ISO 13485 by reference, so an FDA report holds both.
        expect(fda.standards.map(s => s.designation)).toContain('ISO 13485:2016');
    });

    it('puts a standard no regime mandates outside the required set', () => {
        const report = computeStandardsReport({ library, regimes: ['CE'] });
        expect(report.unrequired.map(s => s.designation)).toContain('IEC 60812:2018');
        // …and never counts its clauses as gaps the project owes.
        expect(report.standards.map(s => s.designation)).not.toContain('IEC 60812:2018');
    });

    it('reports every regime-bearing standard when no regime is declared', () => {
        const report = computeStandardsReport({ library, regimes: [] });
        expect(report.regimeSource).toBe('none');
        expect(report.standards.length).toBe(library.standards.size - report.unrequired.length);
    });

    it('reads a device\'s jurisdiction only in its qualified spelling', () => {
        const declared = readDeclaredRegimes(model(
            [
                element('a', 'RegulatedDevice', { jurisdiction: 'RegulatoryRegimeKind::CE' }),
                element('b', 'RegulatedDevice', { jurisdiction: 'MDR' }),
                element('c', 'RegulatedDevice', { jurisdiction: 'RegulatoryRegimeKind::FDA_510k' }),
            ],
            [],
        ));
        // `MDR` unqualified is not a synonym — one spelling, and the rejected
        // entry is reported rather than silently matched or silently dropped.
        expect(declared.regimes).toEqual(['CE', 'FDA_510k']);
        expect(declared.rejected).toEqual(['MDR']);
    });
});

// ─── Filtering ────────────────────────────────────────────────────────────────

describe('filtering', () => {
    it('makes the totals the totals of what it shows', () => {
        const gapsOnly = filterStandardsReport(reportFor(), { gapsOnly: true });
        expect(gapsOnly.totals.claimed).toBe(0);
        expect(gapsOnly.totals.clauses).toBe(gapsOnly.totals.gaps);
        for (const row of gapsOnly.standards) {
            expect(row.clauses.every(c => c.status === 'gap')).toBe(true);
        }
    });

    it('narrows to one standard by designation substring', () => {
        const narrowed = filterStandardsReport(reportFor(), { standard: '62304' });
        expect(narrowed.standards.map(s => s.designation)).toEqual(['IEC 62304:2006+AMD1:2015']);
    });
});

describe('a citation the library does not have', () => {
    it('is reported, and claims nothing', () => {
        const cite = { documentId: 'DOC-1', documentTitle: 'Plan', designation: 'ISO 14971:2019', clauseNumber: '44' };
        const report = computeStandardsReport({ library: loadStandardsLibrary(), documentClauses: [cite] });
        expect(report.unknownCitations).toEqual([cite]);
        expect(report.totals.claimed).toBe(0);
    });
});

// ─── Clause ordering ──────────────────────────────────────────────────────────

describe('clause ordering', () => {
    it('puts §8 before §14', () => {
        // localeCompare ordered a rendered conformance matrix 10, 11, 14, 8, 9,
        // which reads as broken long before a reader works out why.
        const sorted = ['14', '8', '9', '10', '5.2.2', '5.2']
            .map(clauseNumber => ({ clauseNumber }))
            .sort(byClauseNumber)
            .map(c => c.clauseNumber);
        expect(sorted).toEqual(['5.2', '5.2.2', '8', '9', '10', '14']);
    });

    it('falls back to a string compare on a non-numeric segment', () => {
        const sorted = ['820.10(c)', '820.35', '820.10']
            .map(clauseNumber => ({ clauseNumber }))
            .sort(byClauseNumber)
            .map(c => c.clauseNumber);
        expect(sorted).toEqual(['820.10', '820.10(c)', '820.35']);
    });
});

// ─── The memo-standards block ─────────────────────────────────────────────────
