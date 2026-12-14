// ─── A hand-built project for the standards report ──────────────────────────
//
// A model with no compiler behind it: the small project the standards report's
// tests read, in MEMO Tools and in Architect's document blocks alike.
// ─────────────────────────────────────────────────────────────────────────────

import { toElementIndex } from '../model/element-index.js';
import type { MemoElement, MemoModel, MemoRelationship } from '../model/semantic.js';
import { loadStandardsLibrary } from '../validator/standards-library.js';
import { computeStandardsReport, type StandardsReport } from '../validator/standards-report.js';

const library = loadStandardsLibrary();

export function element(id: string, kind: string, attributes: Record<string, string> = {}): MemoElement {
    return {
        id, name: id, kind, construct: 'part', layer: 'requirements',
        file: 'test.sysml', attributes,
    };
}

export function relationship(type: string, sourceId: string, targetId: string): MemoRelationship {
    return {
        id: `${type}-${sourceId}-${targetId}`, type, sourceId, targetId,
        sourceEnd: 'source', targetEnd: 'target', file: 'test.sysml',
    };
}

export function model(elements: MemoElement[], relationships: MemoRelationship[]): MemoModel {
    const byId = new Map(elements.map(e => [e.id, e]));
    const byKind = new Map<string, MemoElement[]>();
    for (const el of elements) {
        byKind.set(el.kind, [...(byKind.get(el.kind) ?? []), el]);
    }
    const byType = new Map<string, MemoRelationship[]>();
    const outgoing = new Map<string, MemoRelationship[]>();
    const incoming = new Map<string, MemoRelationship[]>();
    for (const rel of relationships) {
        byType.set(rel.type, [...(byType.get(rel.type) ?? []), rel]);
        outgoing.set(rel.sourceId, [...(outgoing.get(rel.sourceId) ?? []), rel]);
        incoming.set(rel.targetId, [...(incoming.get(rel.targetId) ?? []), rel]);
    }
    return {
        elements: toElementIndex(byId), relationships, errors: [], packages: [],
        elementsByKind: byKind, elementsByLayer: new Map(),
        relationshipsByType: byType, outgoing, incoming,
    };
}

/**
 * A requirement claiming IEC 62304 §5.2.2 with a verification case behind it,
 * a second claiming §5.3 with nothing behind it, and an approved document the
 * §5.2.2 clause traces to. Clause usage names come from the real pack, because
 * a ConformsTo edge addresses a clause by the name the library carries.
 */
export function sampleProject(): MemoModel {
    return model(
        [
            element('reqLogging', 'Requirement'),
            element('reqArch', 'SoftwareComponent'),
            element('vcLogging', 'MemoVerificationCase'),
            // Use ControlledArtifact directly: without a kind registry the
            // anchor closure is the anchor types themselves, not their subtypes.
            // MarkdownDocumentSource is a subtype that only resolves when a
            // registry widens the closure — the `evidenceResolvable` flag
            // documents exactly this degradation. Use the anchor kind here so
            // the test is honest about the no-registry path it runs on.
            element('docSrs', 'ControlledArtifact', {
                approvalStatus: 'approved', uri: 'dhf/documents/srs.md',
            }),
        ],
        [
            relationship('conformsTo', 'reqLogging', 'iec62304Clause5_2_2'),
            relationship('conformsTo', 'reqArch', 'iec62304Clause5_3'),
            relationship('verifiedBy', 'reqLogging', 'vcLogging'),
            relationship('tracesToDocument', 'iec62304Clause5_2_2', 'docSrs'),
        ],
    );
}

export const iec62304 = (report: StandardsReport) =>
    report.standards.find(s => s.designation === 'IEC 62304:2006+AMD1:2015')!;

export const clause = (report: StandardsReport, number: string) =>
    iec62304(report).clauses.find(c => c.clauseNumber === number)!;

export function reportFor(regimes: string[] = ['CE']): StandardsReport {
    return computeStandardsReport({ library, model: sampleProject(), regimes, regimeSource: 'project' });
}
