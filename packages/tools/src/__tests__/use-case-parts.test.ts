import { describe, expect, it } from 'vitest';
import { validateModel } from '../validator/rule-engine.js';
import { collectApiConstraints } from '../validator/constraint-loader-api.js';
import { compilerConfigured, examplesPresent, withExample } from '../testing/compile-source.js';

// What a use case declares as its own part is an element it owns, on a usage and on a definition. An actor is a role
// in the case: the person who fills it is the element, and the role is not a second one.
const SEED = `package seeded_use_case {
    private import memo::*;
    private import memo_core_elements::*;
    private import memo_core_elements::MemoIdentity;
    private import memo_core_enumerations::*;
    private import memo_architecture_operational_structure::*;
    private import memo_architecture_operational_use_cases::*;

    part seedTeam : OperationalEntity;
    use case seedCase : ClinicalUseCase {
        subject supportingSystem;
        part seedRoom : OperationalEntity;
        actor seedRole = seedTeam;
    }
    use case def SeedFamily :> ClinicalUseCase {
        part seedShared : OperationalEntity;
    }
}
`;

describe.runIf(compilerConfigured && examplesPresent)('the parts of a use case', () => {
    it('are elements the use case owns, and its actors are not', async () => {
        await withExample({ 'model/catalog/seeded_use_case.sysml': SEED }, project => {
            const seeded = [...project.model.elements.values()].filter(element => element.id.startsWith('seeded_use_case::') && element.owner);
            expect(seeded.map(element => [element.shortName, element.kind, element.owner, element.attributes.isReference])).toEqual([
                ['seedRoom', 'OperationalEntity', 'seeded_use_case::seedCase', undefined],
                ['seedShared', 'OperationalEntity', 'seeded_use_case::SeedFamily', undefined]]);
            expect(project.model.relationships.filter(edge => edge.type === 'composes' && edge.sourceId.startsWith('seeded_use_case::')).map(edge => edge.targetId))
                .toEqual(['seeded_use_case::seedCase::seedRoom', 'seeded_use_case::SeedFamily::seedShared']);
            expect(project.model.relationships.filter(edge => edge.type === 'participatesIn' && edge.targetId === 'seeded_use_case::seedCase').map(edge => edge.sourceId)).toEqual(['seeded_use_case::seedTeam']);
            const { violations } = validateModel(project.model, collectApiConstraints(project.api), project.registries!.kindRegistry);
            expect(violations.filter(item => ['CR-ONT-065', 'CR-ONT-066'].includes(item.ruleId))).toEqual([]);
        }, 'temperature-alarm');
    }, 180_000);
});
