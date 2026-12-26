import { describe, expect, it } from 'vitest';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { compilerConfigured, examplesPresent, EXAMPLES, withExample } from '../testing/compile-source.js';
import { modelToDTO } from '../model/semantic.js';
import { usableKinds } from '../model/operational-work.js';
import type { ProjectModel } from '../toolchain/project-model.js';

// A clinical procedure has a workflow, and a step opens into a flow at the next level. The seed adds a second
// procedure to the gastric bypass example that shares its workflow's steps and picks its own alternatives.
const SEED = `package seeded_procedure {
    private import memo::*;
    private import ScalarValues::*;
    private import ModelingMetadata::*;
    private import memo_extension_clinical::*;
    private import memo_examples_gastric_bypass_variants::*;

    part wfSeed : ClinicalWorkflow {
        action scSeed : ClinicalScenario {
            action divide : ClinicalStep {
                attribute :>> criticality = CriticalityKind::high;
                ref :>> instruments = (seedStapler, seedProduct);
                variation action divideMethod : ClinicalStep {
                    variant action divideByStapler : ClinicalStep;
                    variant action divideByEnergy : ClinicalStep;
                }
            }
            action check : ClinicalStep;
            action seedClose : ClinicalStep;
            decide seedMet;
            first divide then check;
            first check then seedMet;
            succession first seedMet if true then seedClose;
            succession first seedMet if false then divide;
        }
    }
    part wfSeedOwn : ClinicalWorkflow {
        action scSeedOwn : ClinicalScenario {
            perform wfSeed.scSeed.divide;
            perform wfSeed.scSeed.divide.divideMethod.divideByStapler;
            perform wfSeed.scSeed.check;
        }
    }
    part def SeedLinearStapler specializes ClinicalStapler;
    part def SeedPoweredStapler specializes SeedLinearStapler;
    part def SeedProductSystem specializes System, SeedPoweredStapler;
    part seedStapler : SeedPoweredStapler;
    part seedProduct : SeedProductSystem;
    part seedCondition : ClinicalIndication;
    use case seedGeneral : ClinicalProcedure;
    use case seedProcedure : ClinicalProcedure :> seedGeneral {
        ref :>> indications = seedCondition;
        ref :>> targetAnatomy = stomach;
        ref :>> workflow = wfSeedOwn;
        part seedEndpoint : ClinicalEndpoint :> endpoints { attribute :>> criterion = "checked"; }
        part seedChallenge : ClinicalChallenge :> challenges;
        part seedOpportunity : ClinicalOpportunity :> opportunities;
    }
    connection : ClinicalChecksEndpoint connect wfSeed.scSeed.check to seedProcedure.seedEndpoint;
    requirement seedNeed : Need { ref :>> arisesIn = wfSeed.scSeed.divide; }
    connection : ClinicalLeadsToNeed connect seedProcedure.seedChallenge to seedNeed;
    item seedHazard : Hazard;
    connection : HazardArisesIn connect seedHazard to wfSeed.scSeed.divide.divideMethod.divideByEnergy;

    action seedFlow : FunctionalFlow { perform action one : SystemFunction; }
    part wfSeedL2 : OperationalWorkflow {
        action scSeedL2 : OperativeScenario {
            action divideWithSystem : OperativeAction {
                action position : OperativeAction;
                action fire : OperativeAction { perform seedFlow; }
                first position then fire;
            }
        }
    }
    #refinement dependency wfSeedL2::scSeedL2::divideWithSystem to wfSeed::scSeed::divide;
}
`;

const edges = (project: ProjectModel, ...types: string[]) => {
    const name = (id: string) => project.model.elements.get(id)?.shortName ?? id;
    return project.model.relationships.filter(r => types.includes(r.type))
        .map(r => `${r.type}: ${name(r.sourceId)} -> ${name(r.targetId)}`).filter(text => /seed|divide|check\b|fire/i.test(text)).sort();
};

describe.runIf(compilerConfigured && examplesPresent)('a clinical procedure and the flows its steps open into', () => {
    it('builds every link from the references and connections the model states', async () => {
        // Imported from the entrypoint, so its own types are kinds of the project.
        const entrypoint = 'model/methodology/project.sysml';
        const project = readFileSync(join(EXAMPLES, 'gastric-bypass-variants', entrypoint), 'utf8')
            .replace('    private import memo::*;', '    private import memo::*;\n    private import seeded_procedure::*;');
        await withExample({ 'model/catalog/seeded_procedure.sysml': SEED, [entrypoint]: project }, project => {
            expect(edges(project, 'clinicalTreatsIndication', 'clinicalTargetsAnatomy', 'clinicalHasWorkflow')).toEqual([
                'clinicalHasWorkflow: seedProcedure -> wfSeedOwn', 'clinicalTargetsAnatomy: seedProcedure -> stomach', 'clinicalTreatsIndication: seedProcedure -> seedCondition']);
            expect(edges(project, 'clinicalChecksEndpoint', 'clinicalLeadsToNeed')).toEqual(['clinicalChecksEndpoint: check -> seedEndpoint', 'clinicalLeadsToNeed: seedChallenge -> seedNeed']);
            expect(edges(project, 'arisesIn', 'hazardArisesIn')).toEqual(['arisesIn: seedNeed -> divide', 'hazardArisesIn: seedHazard -> divideByEnergy']);
            const procedure = project.registries?.kindRegistry?.getKind('ClinicalProcedure');
            expect(procedure?.items?.map(item => item.name)).toEqual(['indications', 'targetAnatomy', 'workflow']);
            expect(procedure?.parts).toEqual([{ name: 'endpoints', type: 'ClinicalEndpoint' }, { name: 'challenges', type: 'ClinicalChallenge' }, { name: 'opportunities', type: 'ClinicalOpportunity' }]);
            expect(edges(project, 'uses').filter(text => /: divide /.test(text))).toEqual(['uses: divide -> seedProduct', 'uses: divide -> seedStapler']);
            const offered = usableKinds(modelToDTO(project.model, { registries: { kinds: project.registries!.kindRegistry!.toDefinitionDTOs(), relationships: [] } })).filter(({ kind }) => /Instrument|Stapler|^SeedProduct/.test(kind.name));
            expect(offered.map(({ kind, depth }) => `${depth} ${kind.name}`)).toEqual(['1 ClinicalInstrument', '2 ClinicalStapler', '3 SeedLinearStapler', '4 SeedPoweredStapler']);
            expect(edges(project, 'variant')).toEqual(['variant: divideMethod -> divideByEnergy', 'variant: divideMethod -> divideByStapler']);
            expect(edges(project, 'realizes')).toEqual(['realizes: divideWithSystem -> divide']);
            expect(edges(project, 'performs').filter(text => /: (scSeedOwn|fire) /.test(text))).toEqual([
                'performs: fire -> seedFlow', 'performs: scSeedOwn -> check', 'performs: scSeedOwn -> divide', 'performs: scSeedOwn -> divideByStapler']);
            expect(edges(project, 'succession').filter(text => text.includes('seedMet'))).toEqual([
                'succession: check -> seedMet', 'succession: seedMet -> divide', 'succession: seedMet -> seedClose']);
        }, 'gastric-bypass-variants');
    }, 180_000);
});
