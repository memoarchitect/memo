// The worked example of docs/ontology/implementation.md: a SOUP function traced to the requirement it
// satisfies, the item that provides it, its API calls, their version, their unit tests and its own test case.

import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { compilerConfigured, EXAMPLES, examplesPresent, withExample } from '../testing/compile-source.js';
import { collectApiConstraints } from '../validator/constraint-loader-api.js';
import { validateModel } from '../validator/rule-engine.js';

const SOURCE = join(dirname(EXAMPLES), 'docs/assets/modeling/soup-trace.sysml');

describe.runIf(examplesPresent && compilerConfigured)('the SOUP trace example', () => {
    it('reaches the API calls and their tests from the function, and no rule about the chain complains', async () => {
        await withExample({ 'model/catalog/soup_trace.sysml': readFileSync(SOURCE, 'utf8') }, project => {
            const name = (id: string) => project.model.elements.get(id)?.shortName ?? id;
            const links = [...project.model.relationships.values()].map(r => `${name(r.sourceId)} ${r.type} ${name(r.targetId)}`);
            expect(links).toEqual(expect.arrayContaining([
                'matrixSupport satisfiedBy performMatrixOperations',
                'performMatrixOperations allocatedTo numericsLibrary',
                'performMatrixOperations performs apiMatmul',
                'performMatrixOperations performs apiInverse',
                'apiMatmul callsVersion numericsLibrary_2_1',
                'apiMatmul verifiedBy testMatmul',
                'apiInverse verifiedBy testInverse',
                'performMatrixOperations verifiedBy testMatrixOperations',
                'matrixSupport verifiedBy testMatrixOperations',
                'testMatrixOperations performs testMatmul',
                'testMatrixOperations performs testInverse',
            ]));
            const misfits = project.model.errors.filter(e => e.code === 'relationship-end-kind').map(e => e.message);
            expect(misfits).toEqual([]);
            const { violations } = validateModel(project.model, collectApiConstraints(project.api), project.registries!.kindRegistry);
            // What the example leaves out (who uses the function, the item's risk) is reported; the chain itself is not.
            const chain = ['CR-MED-017', 'CR-MED-030', 'CR-MED-031', 'CR-MED-117', 'CR-ONT-061', 'CR-ONT-062', 'CR-ONT-063', 'CR-ONT-064', 'CR-ONT-068', 'CR-ONT-074'];
            const own = violations.filter(v => v.elementId?.startsWith('soup_trace_example::') || v.elementId === '__model__');
            expect(own.filter(v => chain.includes(v.ruleId)).map(v => `${v.ruleId} ${name(v.elementId!)}`)).toEqual([]);
        });
    }, 600_000);
});
