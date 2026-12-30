import { describe, expect, it } from 'vitest';
import { indexKinds, kindConformsTo } from '../model/relationship-legality.js';
import { readGuideSources } from '../stage2/guide-from-api.js';
import { compilerConfigured, examplesPresent, withExample } from '../testing/compile-source.js';
import { FAMILY_METHOD } from '../testing/family-method.js';

// The steps of a method are read from the handoff, not from the built model: the default method is library
// content, which is never built, and a family's own method is read by the same reader.

describe.runIf(compilerConfigured && examplesPresent)('the steps of a method, from the handoff', () => {
    it('reads the default method\'s steps, their order, roles, viewpoints, done- and link-rules, and a family step that follows one', async () => {
        await withExample({ 'model/catalog/sos/family_method.sysml': FAMILY_METHOD }, project => {
            const { steps, layers, roleViews } = readGuideSources(project.api, ['memo_methodology_profiles', 'robot_cell_family_method']);
            const byName = new Map(steps.map(s => [s.name, s]));
            expect(steps.map(s => s.name).slice(0, 7)).toEqual([
                'stepSosContext', 'stepSosUsers', 'stepSosUseCases', 'stepSosOperational', 'stepSosFunctions', 'stepSosArchitecture', 'stepSosHazards',
            ]);
            expect(steps.at(-1)!.name).toBe('stepFamilyReview');
            expect(byName.get('stepSosHazards')).toMatchObject({
                label: 'Identify the hazards of the systems together',
                stage: 'risk', level: 'systemOfSystems', role: 'safetyEngineer', guideViewpoint: 'vpRiskChain',
                outputKinds: ['Hazard'], doneWhen: [], linkedWhen: ['HazardMitigationRule'],
                predecessors: ['memo_modeling_steps_logical::stepSosArchitecture'], methodology: 'memo_methodology_profiles',
            });
            // A step is read by its label, a verb phrase; one that has none falls back to its name in words.
            expect(byName.get('stepSysLogicalInterfaces')).toMatchObject({ label: 'Connect the components', stage: 'logical', outputKinds: ['LogicalPort'] });
            expect(byName.get('stepSysLogicalAllocation')).toMatchObject({ linkedWhen: ['LogicalFunctionAllocationRule'], outputKinds: [] });
            // Two steps follow the logical step.
            expect(['stepSysHardware', 'stepSysSoftware'].map(n => byName.get(n)!.predecessors)).toEqual([
                ['memo_modeling_steps_logical::stepSysLogical'], ['memo_modeling_steps_logical::stepSysLogical']]);
            // The rows of the method map, each side in declaration order; a row names stages, never steps.
            expect(layers.map(l => `${l.axis}:${l.label}`)).toEqual([
                'architecture:Context', 'architecture:Operational', 'architecture:Functional', 'architecture:Logical',
                'architecture:Implementation', 'architecture:Realization',
                'assurance:Requirements', 'assurance:Safety and risk', 'assurance:Cybersecurity', 'assurance:Human factors',
                'assurance:Verification and validation',
            ]);
            const registry = project.registries!.kindRegistry!.entries().map(kind => ({ ...kind, construct: kind.sysmlConstruct }));
            const hierarchy = indexKinds(registry);
            const mapped = layers.flatMap(layer => layer.elementKinds ?? []);
            // A quality gate reviews the work of every layer and discipline, so it is in no row.
            const architecturalKinds = registry.filter(kind => kind.name !== 'QualityGate' && ['architecture', 'assurance'].includes(kind.namespace?.[0] ?? '') && !['enum def', 'attribute def', 'metadata def'].includes(kind.construct));
            expect(architecturalKinds.length).toBeGreaterThan(100);
            // Every kind inherits what the root occurrence declares.
            expect(registry.find(kind => kind.name === 'MemoElement')?.attributeNames).toContain('status');
            expect(architecturalKinds.filter(kind => !mapped.some(base => kindConformsTo(kind.name, base, hierarchy))).map(kind => kind.name)).toEqual([]);
            // Full ontology accounting: every registered kind across all namespaces is accounted for as either
            // mapped to a guided layer row, a value/property/view/rule/metadata type, or declared method/core/compliance/artifact/extension infrastructure.
            const VALUE_OR_META_CONSTRUCTS = new Set(['enum def', 'attribute def', 'metadata def', 'calc def', 'constraint def', 'view def', 'viewpoint def', 'rendering def']);
            const INFRASTRUCTURE_NAMESPACES = new Set(['core', 'methodology', 'compliance', 'rules', 'viewpoints', 'artifacts', 'artifact', 'extensions', 'middleware', 'dimensions', 'stdlib',
                // The clinical package and the root of anatomy, which the ontology brings in.
                'procedures', 'instruments', 'vocabulary']);
            const unaccounted = registry.filter(kind => {
                if (kind.name === 'QualityGate') return false;
                if (mapped.some(base => kindConformsTo(kind.name, base, hierarchy))) return false;
                if (VALUE_OR_META_CONSTRUCTS.has(kind.construct)) return false;
                if (INFRASTRUCTURE_NAMESPACES.has(kind.namespace?.[0] ?? '')) return false;
                return true;
            });
            expect(unaccounted.map(kind => `${kind.namespace?.join('/') ?? 'root'}:${kind.name}`)).toEqual([]);
            expect(layers.find(l => l.name === 'layerFunctional')!.elementKinds).toEqual(expect.arrayContaining(['MemoFunction', 'ComponentFunction', 'FunctionalFlow']));
            expect(layers.find(l => l.name === 'layerFunctional')).toMatchObject({ workbench: 'functional', tasks: [
                { kind: 'decomposition', primary: true, subjectKind: 'SystemFunction', allocationKinds: ['System', 'SystemOfSystems', 'LogicalComponent'] },
                { kind: 'sequence', primary: true, subjectKind: 'FunctionalFlow', referenceKind: 'SystemFunction' },
                { kind: 'realization', primary: false, implementationKind: 'ComponentFunction', allocationKinds: ['SoftwareComponent', 'HardwareComponent'], relationshipKind: 'realizes' },
            ] });
            expect(layers.find(l => l.name === 'layerOperational')).toMatchObject({ workbench: 'operational', tasks: [
                { level: 'clinical', subjectKind: 'ClinicalUseCase', workflowKind: 'ClinicalWorkflow', scenarioKind: 'ClinicalScenario', stepKind: 'ClinicalStep' },
                { level: 'operational', subjectKind: 'OperationalUseCase', workflowKind: 'OperationalWorkflow', scenarioKind: 'OperativeScenario', stepKind: 'OperativeAction' },
            ] });
            expect(layers.find(l => l.name === 'layerOperational')!.elementKinds).toEqual(expect.arrayContaining(['ClinicalUseCase', 'OperationalUseCase', 'ClinicalWorkflow', 'OperationalWorkflow', 'ClinicalScenario', 'OperativeScenario']));
            expect(layers.find(l => l.name === 'layerLogical')).toMatchObject({
                purpose: 'How the system will work.', stages: ['logical'], workbench: 'architecture', treeKinds: [],
            });
            expect(layers.find(l => l.name === 'layerImplementation')).toMatchObject({ workbench: 'architecture', treeKinds: ['PhysicalElement', 'SoftwareElement'] });
            expect(layers.find(l => l.name === 'layerImplementation')!.placedBy).toEqual([]);
            expect(layers.find(l => l.name === 'layerRealization')).toMatchObject({ workbench: 'architecture', placedBy: ['deployedOn', 'packagedIn', 'runsOn'] });
            expect(layers.find(l => l.name === 'layerLogical')!.viewpoints).toEqual([
                { id: 'memo_viewpoints_catalog_logical::vpLogicalArchitecture', name: 'vpLogicalArchitecture', label: 'Logical architecture', viewKind: 'general' },
                { id: 'memo_viewpoints_catalog_logical::vpInternalInterconnection', name: 'vpInternalInterconnection', label: 'Internal interconnection', viewKind: 'interconnection' },
                { id: 'memo_viewpoints_catalog_logical::vpSequenceInteraction', name: 'vpSequenceInteraction', label: 'Sequence interaction', viewKind: 'sequence' },
                { id: 'memo_viewpoints_catalog_logical::vpStateMode', name: 'vpStateMode', label: 'State and mode', viewKind: 'statetransition' },
                { id: 'memo_viewpoints_logical_logical_viewpoint::logicalArchitectureViewpoint', name: 'logicalArchitectureViewpoint', label: 'Logical architecture views', viewKind: undefined },
            ]);
            expect(layers.find(l => l.name === 'disciplineSafetyRisk')).toMatchObject({ standardReference: 'ISO 14971', stages: ['risk'], importable: true });
            expect(layers.find(l => l.name === 'disciplineCybersecurity')!.importable).toBe(false);
            // Every step but the release is held by a row: the release belongs to the design history.
            const held = new Set(layers.flatMap(l => l.stages));
            expect(steps.filter(s => s.methodology === 'memo_methodology_profiles' && !held.has(s.stage!)).map(s => s.name)).toEqual(['stepSysRelease']);
            // A family step added by `first <base step> then <family step>`.
            expect(byName.get('stepFamilyReview')).toMatchObject({
                level: 'system', role: 'regulatoryEngineer', guideViewpoint: 'vpModelContent', outputKinds: ['ReleaseRecord'],
                doneWhen: ['NestedPartConnectedRule'], linkedWhen: [], predecessors: ['memo_modeling_steps_assurance::stepSysRelease'], methodology: 'robot_cell_family_method',
            });
            expect(roleViews).toEqual([{ stakeholder: 'safetyEngineer', viewpoints: ['vpRiskChain', 'vpEvidenceTraceability'], methodology: 'robot_cell_family_method' }]);
        });
    }, 120_000);

    it('reads only the packages it is given', async () => {
        await withExample({ 'model/catalog/sos/family_method.sysml': FAMILY_METHOD }, project => {
            expect(readGuideSources(project.api, ['robot_cell_family_method']).steps.map(s => s.name)).toEqual(['stepFamilyReview']);
            expect(readGuideSources(project.api, ['no_such_package'])).toEqual({ steps: [], layers: [], roleViews: [] });
        });
    }, 120_000);
});
