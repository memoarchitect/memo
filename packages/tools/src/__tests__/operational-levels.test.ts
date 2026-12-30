import { describe, expect, it } from 'vitest';
import { validateModel } from '../validator/rule-engine.js';
import { collectApiConstraints } from '../validator/constraint-loader-api.js';
import type { ProjectModel } from '../toolchain/project-model.js';
import { modelToDTO } from '../model/semantic.js';
import { functionalFlowSteps, functionalScenarios } from '../model/functional-work.js';
import { operationalTree } from '../model/operational-work.js';
import { operationalLevels } from '../model/operational-level.js';
import { compilerConfigured, examplesPresent, withExample } from '../testing/compile-source.js';

// Operational levels (plan memo-operational-levels): a use case and a workflow are at a level by their
// declared type, and the rules CR-ONT-093..103 and 138..141 judge what each level may say. Each rule has a passing and a failing
// fixture, seeded into temperature-alarm, whose own model has no use case subject and no currency,
// so the rules find nothing in it before the seed.

const RULES = ['CR-ONT-075', 'CR-ONT-093', 'CR-ONT-094', 'CR-ONT-095', 'CR-ONT-096', 'CR-ONT-097', 'CR-ONT-098', 'CR-ONT-099', 'CR-ONT-100', 'CR-ONT-101', 'CR-ONT-103', 'CR-ONT-138', 'CR-ONT-139', 'CR-ONT-140', 'CR-ONT-141'];

const IMPORTS = `
    private import ScalarValues::*;
    private import ModelingMetadata::*;
    private import memo_core_elements::*;
    private import memo_core_elements::MemoIdentity;
    private import memo_core_enumerations::*;
    private import memo_core_stdlib_quantities::*;
    private import memo_core_stdlib_money::*;
    private import memo_architecture_operational_structure::*;
    private import memo_architecture_operational_context_actors::*;
    private import memo_architecture_operational_use_cases::*;
    private import memo_architecture_operational_activities::*;
    private import memo_architecture_operational_workflows::*;
    private import memo_architecture_operational_scenarios::*;
    private import memo_extension_clinical::*;
    private import memo_architecture_logical_structure::*;
    private import memo_architecture_functional_functions::*;
    private import memo_core_stdlib_analysis::*;`;

/**
 * Level 1 (the care team) and level 2 (one platform), well formed: the level-1 step carries no
 * number, the level-2 activity refines it and carries them, the platform performs the activity and
 * the activity performs the function. `edit` is applied to the text to make one rule fail.
 */
const levels = (edit: (text: string) => string = text => text): string => edit(`package seeded_levels {${IMPORTS}
    part careTeam : OperationalEntity;
    part def PlatformX :> System;
    part platformX : PlatformX {
        perform actPouchX;
    }
    action fnStaple : SystemFunction;

    action stepPouch : ClinicalStep;
    action actPouchX : OperativeAction {
        attribute :>> expectedDuration = 30 [min];
        attribute :>> plannedSuccessProbability = 0.9 [one];
        perform fnStaple;
    }

    use case ucL1 : ClinicalUseCase {
        subject :>> supportingSystem = careTeam;
    }
    use case ucL2 : OperationalUseCase {
        subject :>> supportingSystem = platformX;
    }
    part wfL1 : ClinicalWorkflow {
        action scL1 : ClinicalScenario { perform stepPouch; }
    }
    part wfL2 : OperationalWorkflow {
        action scL2 : OperativeScenario { perform actPouchX; }
    }
    connection : RealizesUseCase connect realizingWorkflow ::> wfL1 to realizedUseCase ::> ucL1;
    connection : RealizesUseCase connect realizingWorkflow ::> wfL2 to realizedUseCase ::> ucL2;
    #refinement dependency actPouchX to stepPouch;
    attribute <EUR> euro : CurrencyUnit;
}`);

/** Which rule fires, as `rule:element name`. */
function findings(project: ProjectModel): string[] {
    const result = validateModel(project.model, collectApiConstraints(project.api), project.registries!.kindRegistry);
    return result.violations.filter(v => RULES.includes(v.ruleId)).map(v => `${v.ruleId}:${v.elementName}`).sort();
}

const seeded = (text: string) => ({ 'model/catalog/seeded_levels.sysml': text });

describe.runIf(compilerConfigured && examplesPresent)('operational level rules (CR-ONT-093..103)', () => {
    it('are rules in the rule set', async () => {
        await withExample({}, project => {
            const ids = collectApiConstraints(project.api).map(c => c.id);
            for (const rule of RULES) expect(ids).toContain(rule);
        });
    }, 180_000);

    it('find nothing wrong with two well formed levels', async () => {
        await withExample(seeded(levels()), project => expect(findings(project)).toEqual([]));
    }, 180_000);

    it('reads each element\'s level from its type, and a step\'s from its workflow', async () => {
        await withExample(seeded(levels()), project => {
            const byName = (name: string) => [...project.model.elements.values()].find(e => e.name === name)!.id;
            const found = operationalLevels(project.model, project.registries!.kindRegistry!);
            expect(found[byName('ucL1')]).toBe('clinical');
            expect(found[byName('wfL1')]).toBe('clinical');
            expect(found[byName('stepPouch')]).toBe('clinical');
            expect(found[byName('ucL2')]).toBe('operational');
            expect(found[byName('scL2')]).toBe('operational');
            expect(found[byName('actPouchX')]).toBe('operational');
            expect(found[byName('careTeam')]).toBeUndefined();
            expect(found[byName('platformX')]).toBeUndefined();
        });
    }, 180_000);

    it('puts a step definition at the level of the scenario that uses it', async () => {
        const text = levels(t => t.replace('action scL1 : ClinicalScenario { perform stepPouch; }', 'action scL1 : ClinicalScenario { perform stepPouch; action typedStep : TypedStepDef; }')
            .replace('action stepPouch : ClinicalStep;', 'action stepPouch : ClinicalStep;\n    action def TypedStepDef :> ClinicalStep;'));
        await withExample(seeded(text), project => {
            const byName = (name: string) => [...project.model.elements.values()].find(e => e.name === name)!.id;
            const found = operationalLevels(project.model, project.registries!.kindRegistry!);
            expect(found[byName('TypedStepDef')]).toBe('clinical');
        });
    }, 180_000);

    it('093 flags a clinical use case whose subject is at neither level', async () => {
        const text = levels(t => t.replace('subject :>> supportingSystem = careTeam;', 'subject :>> supportingSystem = surgeon;')
            .replace('part careTeam : OperationalEntity;', 'part careTeam : OperationalEntity;\n    part surgeon : User;'));
        await withExample(seeded(text), project => expect(findings(project)).toEqual(['CR-ONT-093:ucL1']));
    }, 180_000);

    it('093 flags a use case whose declared type disagrees with its subject', async () => {
        const text = levels(t => t.replace('use case ucL2 : OperationalUseCase', 'use case ucL2 : ClinicalUseCase'));
        await withExample(seeded(text), project => expect(findings(project)).toContain('CR-ONT-093:ucL2'));
    }, 180_000);

    it('093 flags a use case of neither level', async () => {
        const text = levels(t => t.replace('use case ucL1 : ClinicalUseCase', 'use case ucL1 : UseCase'));
        await withExample(seeded(text), project => expect(findings(project)).toContain('CR-ONT-093:ucL1'));
    }, 180_000);

    it('103 flags a workflow that realizes a use case of the other level', async () => {
        const text = levels(t => t.replace('part wfL2 : OperationalWorkflow {', 'part wfL2 : ClinicalWorkflow {'));
        await withExample(seeded(text), project => expect(findings(project)).toContain('CR-ONT-103:wfL2'));
    }, 180_000);

    it('103 flags a workflow of neither level', async () => {
        const text = levels(t => t.replace('part wfL1 : ClinicalWorkflow {', 'part wfL1 : Workflow {'));
        await withExample(seeded(text), project => expect(findings(project)).toContain('CR-ONT-103:wfL1'));
    }, 180_000);

    it('094 flags a level-1 step that carries a success probability, and lets it state time and difficulty', async () => {
        const step = (body: string) => levels(t => t.replace('action stepPouch : ClinicalStep;', `action stepPouch : ClinicalStep { ${body} }`));
        const measured = levels(t => t.replace('action stepPouch : ClinicalStep;', 'action stepPouch : OperativeAction { attribute :>> plannedSuccessProbability = 0.9 [one]; }'));
        await withExample(seeded(measured), project =>
            expect(findings(project)).toEqual(['CR-ONT-094:stepPouch', 'CR-ONT-139:stepPouch']));
        await withExample(seeded(step('attribute :>> expectedDuration = 30 [min]; attribute :>> expectedDifficulty = DemandLevelKind::high;')), project => {
            expect(findings(project)).toEqual([]);
            const found = [...project.model.elements.values()].find(e => e.name === 'stepPouch')!;
            expect(found.attributes.expectedDifficulty).toBe('DemandLevelKind::high');
        });
    }, 180_000);

    it('reads what a step uses from its `instruments`: resources, not the people and systems that perform it', async () => {
        const text = levels(t => t.replace('action stepPouch : ClinicalStep;', `part surgeon : User;
    part def Stapler :> WorkflowResource;
    part stapler : Stapler;
    part trocar : WorkflowResource;
    action stepPouch : ClinicalStep { ref :>> instruments = (surgeon, platformX, stapler, trocar); }`));
        await withExample(seeded(text), project => {
            const uses = project.model.relationships.filter(r => r.type === 'uses' && r.sourceId.endsWith('::stepPouch'));
            expect(uses.map(r => [r.sourceEnd, r.targetId.split('::').pop(), r.targetEnd]).sort()).toEqual([
                ['usingStep', 'stapler', 'usedResource'], ['usingStep', 'trocar', 'usedResource'],
            ]);
            expect(findings(project)).toEqual([]);
        });
    }, 180_000);

    it('095 flags a level-1 step refined by something that is not level 2', async () => {
        const text = levels(t => t.replace('#refinement dependency actPouchX to stepPouch;',
            '#refinement dependency actPouchX to stepPouch;\n    action actOrphan : OperativeAction;\n    #refinement dependency actOrphan to stepPouch;'));
        await withExample(seeded(text), project => expect(findings(project)).toEqual(['CR-ONT-095:actOrphan']));
    }, 180_000);

    it('096 flags an activity an internal system performs that performs no function', async () => {
        const text = levels(t => t.replace('        perform fnStaple;\n', ''));
        await withExample(seeded(text), project => expect(findings(project)).toEqual(['CR-ONT-096:actPouchX']));
    }, 180_000);

    it('096 asks nothing of an external system', async () => {
        const text = levels(t => t.replace('        perform fnStaple;\n', '').replace('part platformX : PlatformX {', 'part platformX : PlatformX {\n        attribute :>> origin = SystemOriginKind::external;'));
        await withExample(seeded(text), project => expect(findings(project)).toEqual([]));
    }, 180_000);

    it('097 flags a function performed from a level-1 step', async () => {
        const text = levels(t => t.replace('action stepPouch : ClinicalStep;', 'action stepPouch : ClinicalStep { perform fnStaple; }'));
        await withExample(seeded(text), project => expect(findings(project)).toEqual(['CR-ONT-097:fnStaple']));
    }, 180_000);

    it('096 accepts a functional flow, and 097 flags one performed from a level-1 step', async () => {
        const flow = '    action flowStaple : FunctionalFlow { perform fnStaple; }\n    attribute <EUR> euro : CurrencyUnit;';
        const withFlow = (t: string) => t.replace('    attribute <EUR> euro : CurrencyUnit;', flow).replace('        perform fnStaple;\n', '        perform flowStaple;\n');
        await withExample(seeded(levels(withFlow)), project => expect(findings(project)).toEqual([]));
        const fromClinical = levels(t => withFlow(t).replace('action stepPouch : ClinicalStep;', 'action stepPouch : ClinicalStep { perform flowStaple; }'));
        await withExample(seeded(fromClinical), project => expect(findings(project)).toEqual(['CR-ONT-097:flowStaple', 'CR-ONT-097:fnStaple']));
    }, 180_000);

    it('097 sees a variant of a level-1 step as part of the step', async () => {
        const text = levels(t => t.replace('action stepPouch : ClinicalStep;', 'action stepPouch : ClinicalStep { variation action how : ClinicalStep { variant action stapled : ClinicalStep { perform fnStaple; } } }'));
        await withExample(seeded(text), project => expect(findings(project)).toEqual(['CR-ONT-097:fnStaple']));
    }, 180_000);

    it('098 flags a project that declares two currencies', async () => {
        const text = levels(t => t.replace('attribute <EUR> euro : CurrencyUnit;', 'attribute <EUR> euro : CurrencyUnit;\n    attribute <USD> dollar : CurrencyUnit;'));
        await withExample(seeded(text), project => expect(findings(project).map(f => f.split(':')[0])).toEqual(['CR-ONT-098']));
    }, 180_000);

    it('099 flags a level-1 scenario that carries a likelihood', async () => {
        const text = levels(t => t.replace('action scL1 : ClinicalScenario { perform stepPouch; }', 'action scL1 : OperativeScenario { attribute :>> likelihood = 0.1 [one]; perform stepPouch; }'));
        await withExample(seeded(text), project => expect(findings(project)).toEqual(['CR-ONT-099:scL1', 'CR-ONT-139:scL1', 'CR-ONT-139:stepPouch']));
    }, 180_000);

    it('139 flags a scenario or a step in work of the other level', async () => {
        const operative = levels(t => t.replace('action scL2 : OperativeScenario { perform actPouchX; }', 'action scL2 : OperativeScenario { perform actPouchX; action owned : ClinicalStep; }'));
        await withExample(seeded(operative), project => expect(findings(project)).toEqual(['CR-ONT-139:owned']));
        const clinical = levels(t => t.replace('action scL1 : ClinicalScenario { perform stepPouch; }', 'action scL1 : ClinicalScenario { perform stepPouch; }\n        action scWrong : OperativeScenario;'));
        await withExample(seeded(clinical), project => expect(findings(project)).toEqual(['CR-ONT-139:scWrong']));
        const operational = levels(t => t.replace('action scL2 : OperativeScenario { perform actPouchX; }', 'action scL2 : OperativeScenario { perform actPouchX; }\n        action scWrong : ClinicalScenario;'));
        await withExample(seeded(operational), project => expect(findings(project)).toEqual(['CR-ONT-139:scWrong']));
    }, 180_000);

    it('140 accepts an operational workflow that refines a clinical step, and flags one that refines a clinical workflow', async () => {
        const refines = (target: string) => levels(t => t.replace('#refinement dependency actPouchX to stepPouch;', `#refinement dependency wfL2 to ${target};`));
        await withExample(seeded(refines('stepPouch')), project => {
            expect(findings(project)).toEqual([]);
            const byName = (name: string) => [...project.model.elements.values()].find(e => e.name === name)!.id;
            const dto = modelToDTO(project.model, { registries: { kinds: project.registries!.kindRegistry!.toDefinitionDTOs(), relationships: [] } });
            expect(operationalTree(dto, { level: 'clinical', workspace: null }).children.get(byName('stepPouch'))).toEqual([byName('wfL2')]);
        });
        await withExample(seeded(refines('wfL1')), project => expect(findings(project)).toEqual(['CR-ONT-140:wfL2']));
    }, 180_000);

    it('141 reads the steps of a functional flow from its nominal scenario, and flags a functional step the flow owns itself', async () => {
        const steps = 'action check : FunctionalStep { perform fnStaple; } action fire : FunctionalStep { perform fnStaple; } first check then fire;';
        const flow = (body: string) => levels(t => t.replace('    attribute <EUR> euro : CurrencyUnit;', `    action flowStaple : FunctionalFlow { ${body} }\n    attribute <EUR> euro : CurrencyUnit;`));
        const nominal = `action stopped[0..1] : FunctionalScenario { attribute :>> scenarioKind = ScenarioKind::alternate; action halt : FunctionalStep { perform fnStaple; } } action nominal[0..1] : FunctionalScenario { ${steps} action log : ComponentFunction; first fire then log; }`;
        await withExample(seeded(flow(nominal)), project => {
            expect(findings(project)).toEqual([]);
            const byName = (name: string) => [...project.model.elements.values()].find(e => e.name === name)!.id;
            const dto = modelToDTO(project.model, { registries: { kinds: project.registries!.kindRegistry!.toDefinitionDTOs(), relationships: [] } });
            expect(functionalScenarios(dto, byName('flowStaple')).map(scenario => scenario.name)).toEqual(['nominal', 'stopped']);
            expect(functionalFlowSteps(dto, byName('flowStaple')).steps.map(({ step }) => step.id)).toEqual([byName('check'), byName('fire'), byName('log')]);
            expect(functionalFlowSteps(dto, byName('stopped')).steps.map(({ step }) => step.id)).toEqual([byName('halt')]);
        });
        await withExample(seeded(flow(steps)), project => expect(findings(project)).toEqual(['CR-ONT-141:check', 'CR-ONT-141:fire']));
    }, 180_000);

    it('138 accepts conditions on the workflow, on an alternate and on a scenario outside a workflow', async () => {
        const conditions = ['trigger', 'preCondition', 'expectedResult', 'postCondition'].map(key => `attribute :>> ${key} = "stated";`).join(' ');
        const scenario = 'action scL1 : ClinicalScenario { perform stepPouch; }';
        const text = levels(t => t.replace(scenario, `${conditions}
        ${scenario}
        action scStop : ClinicalScenario { attribute :>> scenarioKind = ScenarioKind::alternate; attribute :>> trigger = "the team stops"; attribute :>> postCondition = "patient safe"; perform stepPouch; }`)
            .replace('part wfL1 :', `action scOutside : OperativeScenario { ${conditions} }\n    part wfL1 :`));
        await withExample(seeded(text), project => expect(findings(project)).toEqual([]));
    }, 180_000);

    it('138 flags a condition on the nominal scenario of a workflow', async () => {
        const nominal = levels(t => t.replace('action scL1 : ClinicalScenario {', 'action scL1 : ClinicalScenario { attribute :>> trigger = "the case begins";'));
        await withExample(seeded(nominal), project => expect(findings(project)).toEqual(['CR-ONT-138:scL1']));
    }, 180_000);

    it('100 flags a level-1 workflow that carries a per-procedure cost', async () => {
        const text = levels(t => t.replace('part wfL1 : ClinicalWorkflow {', 'part wfL1 : ClinicalWorkflow {\n        attribute :>> perProcedureCost = 100 [EUR];'));
        await withExample(seeded(text), project => expect(findings(project)).toEqual(['CR-ONT-100:wfL1']));
    }, 180_000);

    /** A trade study over two level-2 workflows; `second` is what the second one holds. */
    const study = (secondRefines: boolean) => levels(t => t.replace('    attribute <EUR> euro : CurrencyUnit;', `    action actPouchY : OperativeAction;
    part wfL2b : Workflow {
        action scL2b : OperativeScenario { perform actPouchY; }
    }
    ${secondRefines ? '#refinement dependency actPouchY to stepPouch;' : ''}
    analysis study : TradeStudy {
        subject : Workflow = (wfL2, wfL2b);
        objective : MinimizeObjective;
        calc :>> evaluationFunction {
            in part aWorkflow :>> alternative : Workflow;
            return :>> result : Real = 1.0;
        }
        return part :>> selectedAlternative : Workflow;
    }
    attribute <EUR> euro : CurrencyUnit;`));

    it('101 finds nothing wrong when every alternative refines the same step', async () => {
        await withExample(seeded(study(true)), project => expect(findings(project).filter(f => f.startsWith('CR-ONT-101'))).toEqual([]));
    }, 180_000);

    it('101 flags an alternative that leaves out a step another one refines', async () => {
        await withExample(seeded(study(false)), project => expect(findings(project).filter(f => f.startsWith('CR-ONT-101'))).toEqual(['CR-ONT-101:wfL2b']));
    }, 180_000);
});
