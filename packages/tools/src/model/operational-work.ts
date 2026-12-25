import type { MemoModelDTO } from './semantic.js';
import { indexKinds, kindConformsTo, type KindDefinitionDTO } from './relationship-legality.js';
export type OperationalWorkLevel = 'clinical' | 'operational';
export interface OperationalWriteContext {
    operation: 'context' | 'use-case' | 'workflow' | 'scenario' | 'step' | 'reuse-step' | 'sequence' | 'include' | 'link-workflow' | 'refine' | 'realize-flow' | 'perform-function' | 'performer' | 'fields' | 'actor' | 'unlink' | 'resource' | 'uses' | 'flow';
    level: OperationalWorkLevel;
    workspace?: string | null;
    homeId?: string;
    subjectId?: string;
    useCaseId?: string;
    workflowId?: string;
    scenarioId?: string;
    parentStepId?: string;
    sourceId?: string;
    targetId?: string;
    performerId?: string;
    /** For `flow`: optional item definition or data item transported between two operational steps. */
    itemId?: string;
    scenarioKind?: 'nominal' | 'alternate';
    fields?: Record<string, string>;
    /** For `resource`: the kind to create, one of `usableKinds`. A plain workflow resource when it is not given. */
    resourceType?: string;
    stepIds?: string[];
    /** For `unlink`: which link to remove, a use case's actor or included use case, or a resource a step uses. */
    relation?: 'participatesIn' | 'includesStep' | 'uses';
    relatedSourceHashes?: Record<string, string>;
}
const kindIndexes = new WeakMap<MemoModelDTO, ReturnType<typeof indexKinds>>();
function kindsOf(model: MemoModelDTO) { let index = kindIndexes.get(model); if (!index) { index = indexKinds(model.registries?.kinds ?? []); kindIndexes.set(model, index); } return index; }
export function operationalConforms(model: MemoModelDTO, id: string, kind: string): boolean {
    return !!model.elements[id] && kindConformsTo(model.elements[id].kind, kind, kindsOf(model));
}
/**
 * The types a step can use, each under the type it specializes: the ontology's workflow resource and everything
 * the extensions and the project specialize from it. A product that is also a system is created in the
 * architecture, so it is not one of them.
 */
export function usableKinds(model: MemoModelDTO): { kind: KindDefinitionDTO; depth: number }[] {
    const index = kindsOf(model);
    const offered = new Map((model.registries?.kinds ?? []).filter(kind => !kind.isAbstract
        && kindConformsTo(kind.name, 'WorkflowResource', index) && !kindConformsTo(kind.name, 'System', index)).map(kind => [kind.name, kind]));
    const parentOf = (kind: KindDefinitionDTO) => [kind.superType, ...kind.additionalSuperTypes ?? []].find(name => name && offered.has(name));
    const under = (parent: string | undefined, depth: number): { kind: KindDefinitionDTO; depth: number }[] => [...offered.values()]
        .filter(kind => parentOf(kind) === parent).sort((a, b) => a.label.localeCompare(b.label))
        .flatMap(kind => [{ kind, depth }, ...under(kind.name, depth + 1)]);
    return under(undefined, 0);
}
/**
 * Whether a step can list an element in its `instruments`: a workflow resource, where it is declared rather than
 * where another part refers to it. A clinical step names no product, so it cannot list one that is a system.
 */
export function usableByStep(model: MemoModelDTO, stepId: string, id: string): boolean {
    const element = model.elements[id];
    return !!element && !element.isDefinition && element.attributes?.isReference !== 'true' && operationalConforms(model, id, 'WorkflowResource')
        && !(operationalConforms(model, id, 'System') && operationalWorkLevel(model, stepId) === 'clinical');
}
/** The types that declare a level, as the ontology names them. A project's specialization of one is at its level. */
export const LEVEL_TYPES: readonly [string, OperationalWorkLevel][] = [
    ['ClinicalUseCase', 'clinical'], ['ClinicalWorkflow', 'clinical'], ['ClinicalScenario', 'clinical'], ['ClinicalStep', 'clinical'],
    ['OperationalUseCase', 'operational'], ['OperationalWorkflow', 'operational'], ['OperativeScenario', 'operational'], ['OperativeAction', 'operational'],
];
export function operationalWorkLevel(model: MemoModelDTO, id: string): OperationalWorkLevel | undefined {
    const declared = model.operationalLevels?.[id]; if (declared) return declared;
    const seen = new Set<string>(); let at: string | undefined = id;
    while (at && !seen.has(at)) {
        seen.add(at);
        for (const [type, level] of LEVEL_TYPES) if (operationalConforms(model, at, type)) return level;
        const element: MemoModelDTO['elements'][string] | undefined = model.elements[at];
        at = element?.owner ?? element?.parentAction;
    }
    // A package-level activity declared outside any workflow still has an operational level
    // when authored facts place it: performing a system function (or performed by a system)
    // puts it at the operational level; being refined by an operational step puts it at clinical.
    if (operationalConforms(model, id, 'OperationalActivity') || operationalConforms(model, id, 'ScenarioStep')) {
        const performsSystemFn = model.relationships.some(edge =>
            edge.type === 'performs' && edge.sourceId === id && operationalConforms(model, edge.targetId, 'MemoFunction'));
        if (performsSystemFn) return 'operational';
        const performedBySystem = model.relationships.some(edge =>
            edge.type === 'performs' && edge.targetId === id
            && (operationalConforms(model, edge.sourceId, 'System') || operationalConforms(model, edge.sourceId, 'SystemOfSystems')));
        if (performedBySystem) return 'operational';
        const refinedByOperational = model.relationships.some(edge =>
            (edge.type === 'refines' || edge.type === 'realizes') && edge.targetId === id
            && model.operationalLevels?.[edge.sourceId] === 'operational');
        if (refinedByOperational) return 'clinical';
    }
    return undefined;
}
export function operationalCatalog(model: MemoModelDTO, kind: string, workspace: string | null = null) {
    const registry = kindsOf(model);
    return Object.values(model.elements).filter(element => !element.isDefinition && kindConformsTo(element.kind, kind, registry)
        && (!workspace || model.workspaceMembership?.membership[element.id]?.includes(workspace)));
}
export function operationalChildren(model: MemoModelDTO, id: string) {
    return Object.values(model.elements).filter(element => (element.owner ?? element.parentAction) === id);
}
export function includedUseCases(model: MemoModelDTO, id: string) {
    return model.relationships.filter(edge => edge.type === 'includesStep' && edge.sourceId === id)
        .flatMap(edge => operationalConforms(model, edge.targetId, 'UseCase') ? [model.elements[edge.targetId]] : []);
}
/** The use cases a list nests under one: those it includes, and those that are a kind of it. */
export function useCasesUnder(model: MemoModelDTO, id: string) {
    const kindsOfIt = model.relationships.filter(edge => edge.type === 'specialization' && edge.targetId === id)
        .flatMap(edge => operationalConforms(model, edge.sourceId, 'UseCase') ? [model.elements[edge.sourceId]] : []);
    return [...new Map([...includedUseCases(model, id), ...kindsOfIt].map(item => [item.id, item])).values()];
}
const caseRelations = new WeakMap<object, ReadonlySet<string>>();
/** The relations that lead from a use case to its workflow, such as the one a clinical procedure states: any whose ends the ontology declares so. */
function hasWorkflowRelations(model: MemoModelDTO): ReadonlySet<string> {
    const declared = model.registries?.relationships;
    if (!declared) return new Set();
    let found = caseRelations.get(declared);
    if (!found) {
        const index = kindsOf(model), ends = (type: string | undefined, kind: string) => !!type && kindConformsTo(type, kind, index);
        found = new Set(declared.filter(item => ends(item.sourceEnd?.type, 'UseCase') && ends(item.targetEnd?.type, 'Workflow')).map(item => item.name));
        caseRelations.set(declared, found);
    }
    return found;
}
/**
 * Each workflow with a use case it carries out. The model says so on the workflow (`RealizesUseCase`), or on a use
 * case whose kind has a workflow of its own.
 */
export function workflowCaseLinks(model: MemoModelDTO): { workflowId: string; useCaseId: string }[] {
    const has = hasWorkflowRelations(model);
    return model.relationships.flatMap(({ type, sourceId, targetId }) => type === 'realizesUseCase' ? [{ workflowId: sourceId, useCaseId: targetId }]
        : has.has(type) ? [{ workflowId: targetId, useCaseId: sourceId }] : []);
}
export function workflowCases(model: MemoModelDTO, id: string) {
    return [...new Set(workflowCaseLinks(model).filter(link => link.workflowId === id).map(link => link.useCaseId))];
}
export function wouldIncludeCycle(model: MemoModelDTO, parent: string, child: string): boolean {
    const seen = new Set<string>(); const queue = [child];
    while (queue.length) { const id = queue.pop()!; if (id === parent) return true; if (seen.has(id)) continue; seen.add(id); queue.push(...includedUseCases(model, id).map(useCase => useCase.id)); }
    return false;
}

// ─── The use-case tree ───────────────────────────────────────────────────────
//
// What a page lists of one level's operational work, and how it nests: a use case holds the use cases it includes, its kinds
// and the workflows that realize it; a workflow holds its scenarios (nominal first); a step holds its sub-steps; and
// clinical work holds the operational work that realizes it. Clinical work belongs to no system, so it is listed
// whatever the workspace; operational work is listed when the chosen workspace holds it. `level` undefined lists the
// work no level is declared for. Guided Pathways and the Use Cases explorer both list from this, so they agree.
// ─────────────────────────────────────────────────────────────────────────────

export interface OperationalTreeKinds { subjectKind?: string; workflowKind?: string; scenarioKind?: string }
export interface OperationalTree {
    /** Each element's children, in order. */
    children: Map<string, string[]>;
    /** The use cases nested under no listed one. */
    roots: string[];
    /** Workflows that realize no use case. */
    unlinked: string[];
    /** Scenarios no workflow holds. */
    unplaced: string[];
    /** Everything reachable from the three lists above. */
    visible: Set<string>;
}

const CONTROL_NODE = /Fork|Join|Decision|Merge|InitialNode|FinalNode/;

export function operationalTree(model: MemoModelDTO, options: { level: OperationalWorkLevel | undefined; workspace: string | null; kinds?: OperationalTreeKinds }): OperationalTree {
    const { level, workspace, kinds = {} } = options;
    const scope = level === 'clinical' ? null : workspace;
    const atLevel = (id: string) => operationalWorkLevel(model, id) === level;
    const defaults = level === 'clinical' ? { subject: 'ClinicalUseCase', workflow: 'ClinicalWorkflow' }
        : level === 'operational' ? { subject: 'OperationalUseCase', workflow: 'OperationalWorkflow' } : { subject: 'UseCase', workflow: 'Workflow' };
    const useCases = operationalCatalog(model, kinds.subjectKind ?? defaults.subject, scope).filter(element => kinds.subjectKind || atLevel(element.id));
    const workflows = operationalCatalog(model, kinds.workflowKind ?? defaults.workflow, scope).filter(element => kinds.workflowKind || atLevel(element.id));
    const allWorkflows = operationalCatalog(model, 'Workflow');
    const nominalFirst = (a: string, b: string) => {
        const rank = (id: string) => (model.elements[id]?.attributes.scenarioKind ?? 'nominal') === 'nominal' ? 0 : 1;
        return rank(a) - rank(b) || (model.elements[a]?.name ?? a).localeCompare(model.elements[b]?.name ?? b);
    };
    const owned = new Map<string, MemoModelDTO['elements'][string][]>();
    for (const element of Object.values(model.elements)) {
        const owner = element.owner ?? element.parentAction;
        if (owner) { if (!owned.has(owner)) owned.set(owner, []); owned.get(owner)!.push(element); }
    }
    const children = new Map<string, string[]>();
    for (const element of Object.values(model.elements)) {
        let ids: string[] = [];
        if (operationalConforms(model, element.id, 'UseCase')) ids = [...useCasesUnder(model, element.id).map(child => child.id),
            ...allWorkflows.filter(workflow => workflowCases(model, workflow.id).includes(element.id)).map(workflow => workflow.id)];
        else if (operationalConforms(model, element.id, 'Workflow')) ids = (owned.get(element.id) ?? [])
            .filter(child => operationalConforms(model, child.id, 'Scenario')).map(child => child.id).sort(nominalFirst);
        else if (element.construct === 'action') ids = (owned.get(element.id) ?? [])
            .filter(child => child.construct === 'action' && !CONTROL_NODE.test(child.kind)).map(child => child.id);
        if (operationalWorkLevel(model, element.id) === 'clinical') ids.push(...model.relationships.filter(edge => edge.type === 'realizes'
            && edge.targetId === element.id && operationalWorkLevel(model, edge.sourceId) === 'operational'
            // The levels join at the use case and at the step: a clinical step holds the operational workflows that refine it.
            && [['UseCase', 'UseCase'], ['ScenarioStep', 'Workflow'], ['ScenarioStep', 'ScenarioStep']].some(([to, from]) => operationalConforms(model, element.id, to) && operationalConforms(model, edge.sourceId, from)))
            .map(edge => edge.sourceId));
        children.set(element.id, [...new Set(ids)]);
    }
    const own = new Set(useCases.map(useCase => useCase.id));
    const included = new Set(useCases.flatMap(useCase => useCasesUnder(model, useCase.id).filter(child => own.has(child.id)).map(child => child.id)));
    const roots = useCases.filter(useCase => !included.has(useCase.id)).map(useCase => useCase.id);
    if (!roots.length && useCases.length) roots.push(...own);
    const unlinked = workflows.filter(workflow => !workflowCases(model, workflow.id).length).map(workflow => workflow.id);
    const unplaced = operationalCatalog(model, kinds.scenarioKind ?? 'Scenario', scope)
        .filter(scenario => !operationalConforms(model, scenario.owner ?? scenario.parentAction ?? '', 'Workflow'))
        .filter(scenario => level === undefined ? !operationalWorkLevel(model, scenario.id) : !operationalWorkLevel(model, scenario.id) || atLevel(scenario.id))
        .map(scenario => scenario.id);
    const visible = new Set<string>();
    const queue = [...roots, ...unlinked, ...unplaced];
    while (queue.length) { const id = queue.pop()!; if (visible.has(id)) continue; visible.add(id); queue.push(...children.get(id) ?? []); }
    return { children, roots, unlinked, unplaced, visible };
}
