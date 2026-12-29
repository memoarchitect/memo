import { describe, expect, it } from 'vitest';
import { compilerConfigured, examplesPresent, withExample } from '../testing/compile-source.js';

// A methodology's standards and viewpoints are references to the elements
// that declare them, so naming one that does not exist is a reference error
// from a compiler that resolves names (SysIDE, in `memo build`), not a
// selection that silently matches nothing.

const SEEDED_METHOD = `package seeded_typed_scope_method {
    private import memo::*;
    private import memo_methodology::*;

    part seededMethod : MethodologyDefinition {
        ref :>> includedStandard = (iso14971, iec62304);
        ref :>> includedViewpoint = (contextViewpoint, logicalArchitectureViewpoint, riskViewpoint);
    }
}
`;

describe.runIf(compilerConfigured && examplesPresent)('a methodology selects standards and viewpoints by reference', () => {
    it('reads them as the elements they name', async () => {
        await withExample({ 'model/methodology/seeded_method.sysml': SEEDED_METHOD }, project => {
            const method = [...(project.resolution?.methodologies.values() ?? [])]
                .find(m => m.includedStandards.length > 0);
            expect(method).toBeDefined();
            expect(method!.includedStandards.map(s => s.split('::').pop())).toEqual(['iso14971', 'iec62304']);
            expect(method!.includedViewpoints.map(v => v.split('::').pop())).toEqual(
                ['contextViewpoint', 'logicalArchitectureViewpoint', 'riskViewpoint']);
        });
    }, 120_000);
});
