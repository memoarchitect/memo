// ─── Glossary and abbreviations ontology definitions ─────────────────────────
//
// Verifies GlossaryTerm and Abbreviation compile cleanly under sysml-toolkit.
// ─────────────────────────────────────────────────────────────────────────────

import { describe, expect, it } from 'vitest';
import { rulesCompilers, validateWithFixture } from './helpers/rule-fixture.js';

const FIXTURE = `package fixture_glossary {
    private import memo::*;

    part termHazard : GlossaryTerm {
        @MemoIdentity { :>> providedId = "GLS-001"; :>> label = "Hazard"; }
        attribute :>> term = "Hazard";
        attribute :>> definition = "Potential source of harm.";
        attribute :>> category = "Risk";
        attribute :>> sourceReference = "ISO 14971:2019 §3.4";
        attribute :>> aliases = ("hazards",);
    }

    part abbrDhf : Abbreviation {
        @MemoIdentity { :>> providedId = "ABB-001"; :>> label = "DHF"; }
        attribute :>> shortForm = "DHF";
        attribute :>> expansion = "Design History File";
        attribute :>> category = "Regulatory";
        attribute :>> sourceReference = "21 CFR 820";
    }
}
`;

for (const { name, flags } of rulesCompilers) {
    describe(`Glossary & abbreviations ontology, through ${name}`, () => {
        it('compiles GlossaryTerm and Abbreviation cleanly with zero errors', () => {
            const report = validateWithFixture('fixture_glossary', FIXTURE, flags);
            expect(report.summary?.errors ?? 0).toBe(0);
        }, 240_000);
    });
}
