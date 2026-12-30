// ─── The steps of a method, from a stage 1 handoff ───────────────────────────
//
// A methodology's steps are the `ModelingStep` usages in the package that declares it, and in the packages of
// modeling steps that one imports publicly: each layer declares its own. Its role views are the `RoleView` usages in its own package. Read from the handoff, not from the built model: the default
// method is library content, which is never built into the model, and a family method's package is read
// the same way so there is one reader. Order is `first <step> then <step>;`. A dependency from a step to a
// rule def under `#DoneWhen` says what finishes its own work, one under `#LinkedWhen` what links it to
// another layer's. A step is read by its `@MemoIdentity` label. The rows of the method map are the
// `MethodLayer` usages there, in declaration order; a row holds the steps whose stage it names. A
// `MethodLayerExtension` adds to a row another package declares. The steps are listed level by level and row by
// row, and within a row a step comes after the ones it follows.
// ─────────────────────────────────────────────────────────────────────────────

import { UsageReader, importedPackage } from './project-from-api.js';
import { apiDefinitionFacts } from './build-from-api.js';
import type { ApiElement, ApiModel } from './api-model.js';
import { isModelingStepsPackage } from '../model/methodology-resolver.js';
import { humanizeIdentifier } from '../model/humanize.js';

export interface GuideStep {
    /** The step's qualified name. */
    id: string;
    name: string;
    label?: string;
    stage?: string;
    level?: string;
    role?: string;
    /** The viewpoint that opens the step, by the name it is written with. */
    guideViewpoint?: string;
    inputKinds: string[];
    outputKinds: string[];
    /** The rule defs that must have a subject and no finding, by name: the step's own work. */
    doneWhen: string[];
    /** The rule defs that link the step's work to another layer's, by name. */
    linkedWhen: string[];
    objective?: string;
    entryCriteria?: string;
    exitCriteria?: string;
    /** The steps that come first, by id. */
    predecessors: string[];
    /** The package that declares the methodology the step belongs to. */
    methodology: string;
}

export interface GuideLayerViewpoint {
    /** The viewpoint's qualified name, used when authoring a native view. */
    id: string;
    name: string;
    label: string;
    /** The standard SysML v2 view kind it resolves to by default (`general`, `interconnection`, …). */
    viewKind?: string;
}

export interface GuideWorkTask {
    id: string;
    label: string;
    kind: string;
    primary: boolean;
    subjectKind: string;
    referenceKind?: string;
    level?: string;
    workflowKind?: string;
    scenarioKind?: string;
    stepKind?: string;
    implementationKind?: string;
    allocationKinds?: string[];
    relationshipKind?: string;
    objective?: string;
    review?: string;
    viewpoint?: GuideLayerViewpoint;
}

/** A row of the method map: an architecture layer or an assurance discipline. */
export interface GuideLayer {
    /** The row's qualified name. */
    id: string;
    name: string;
    /** What the map calls it ("Logical"). */
    label: string;
    /** The question it answers, from its doc. */
    purpose?: string;
    axis?: string;
    /** The stages whose steps it holds. */
    stages: string[];
    workbench?: string;
    tasks?: GuideWorkTask[];
    /** Kinds worked in the layer, including specializations, independent of step completion. */
    elementKinds?: string[];
    /** The families it nests apart, each its own tree (Implementation: hardware, software); none means one tree. */
    treeKinds?: string[];
    /** The allocations that place its elements when nesting does not (Realization: deploys to); the target holds the source. */
    placedBy?: string[];
    /** The viewpoints its views are made in, in order: the name each is written with, its label and its view kind. */
    viewpoints: GuideLayerViewpoint[];
    standardReference?: string;
    linkDescription?: string;
    /** Its work is often imported from another tool. */
    importable: boolean;
    methodology: string;
}

export interface GuideRoleView {
    stakeholder: string;
    viewpoints: string[];
    methodology: string;
}

export interface GuideSources {
    steps: GuideStep[];
    layers: GuideLayer[];
    roleViews: GuideRoleView[];
}

const lastSegment = (name: string) => name.slice(name.lastIndexOf('::') + 2);

/** `stepSysRisk` as words: `Sys Risk`. */
const humanize = (name: string) => humanizeIdentifier(name, { stripPrefix: /^step/ });

/** Level by level and row by row, whichever package declares a step; within a row, after the steps it follows. */
function inWorkingOrder(steps: readonly GuideStep[], layers: readonly GuideLayer[]): GuideStep[] {
    const methodologies = [...new Set(steps.map(step => step.methodology))];
    const levels = ['systemOfSystems', 'system'];
    const row = (step: GuideStep) => { const index = layers.findIndex(layer => layer.stages.includes(step.stage ?? '')); return index < 0 ? layers.length : index; };
    const level = (step: GuideStep) => { const index = levels.indexOf(step.level ?? ''); return index < 0 ? levels.length : index; };
    const groups = new Map<string, GuideStep[]>();
    for (const step of steps) {
        const key = [methodologies.indexOf(step.methodology), level(step), row(step)].map(part => String(part).padStart(3, '0')).join();
        groups.set(key, [...groups.get(key) ?? [], step]);
    }
    return [...groups.keys()].sort().flatMap(key => {
        const waiting = groups.get(key)!;
        const ordered: GuideStep[] = [];
        while (waiting.length > 0) {
            const next = waiting.findIndex(step => !waiting.some(other => other !== step && step.predecessors.includes(other.id)));
            ordered.push(...waiting.splice(Math.max(0, next), 1));
        }
        return ordered;
    });
}

/**
 * The steps and role views of the methodologies declared in `packages`, base first, in declaration order.
 * A step's predecessors come from any succession in any of the packages, so a family step may follow a base's.
 */
export function readGuideSources(api: ApiModel, packages: readonly string[]): GuideSources {
    const reader = new UsageReader(api);
    const steps: GuideStep[] = [];
    const layers: GuideLayer[] = [];
    const roleViews: GuideRoleView[] = [];
    const byId = new Map<string, GuideStep>();
    const marked: { client: string; rules: string[]; marker: 'doneWhen' | 'linkedWhen' }[] = [];
    const successions: { from: string; to: string }[] = [];

    const typedBy = (usage: ApiElement, metaclass: string, definition: string) => {
        if (usage['@type'] !== metaclass) return false;
        const type = api.types(usage['@id'])[0];
        return !!type && (api.name(type['@id']) === definition
            || api.superclassifiers(type['@id']).some(s => api.name(s['@id']) === definition));
    };
    const isStep = (usage: ApiElement) => typedBy(usage, 'ActionUsage', 'ModelingStep');
    const isExtension = (usage: ApiElement) => typedBy(usage, 'PartUsage', 'MethodLayerExtension');
    const isLayer = (usage: ApiElement) => typedBy(usage, 'PartUsage', 'MethodLayer');
    const viewpointsOf = (layer: ApiElement): GuideLayerViewpoint[] => reader.refList(layer, 'layerViewpoints').map(qualified => {
        const viewpoint = api.resolve(qualified);
        const name = lastSegment(qualified);
        return {
            id: qualified,
            name, label: (viewpoint && apiDefinitionFacts(api, viewpoint).attributes.label) || name,
            viewKind: viewpoint ? reader.attr(viewpoint, 'defaultViewKind') : undefined,
        };
    });
    const tasksOf = (layer: ApiElement): GuideWorkTask[] => reader.refList(layer, 'workTasks').flatMap(id => {
        const task = api.resolve(id); if (!task) return [];
        const viewpointId = reader.refList(task, 'taskViewpoint')[0];
        const viewpoint = viewpointId ? api.resolve(viewpointId) : undefined;
        return [{ id, label: apiDefinitionFacts(api, task).attributes.label ?? lastSegment(id),
            kind: (reader.attr(task, 'taskKind') ?? '').split('::').at(-1) ?? '', primary: reader.attr(task, 'primary') === 'true',
            subjectKind: reader.attr(task, 'taskSubjectKind') ?? '', referenceKind: reader.attr(task, 'taskReferenceKind'),
            level: reader.attr(task, 'taskLevel'), workflowKind: reader.attr(task, 'taskWorkflowKind'), scenarioKind: reader.attr(task, 'taskScenarioKind'), stepKind: reader.attr(task, 'taskStepKind'),
            implementationKind: reader.attr(task, 'taskImplementationKind'), allocationKinds: reader.attrList(task, 'taskAllocationKinds'),
            relationshipKind: reader.attr(task, 'taskRelationshipKind'), objective: reader.attr(task, 'objectiveDescription'), review: reader.attr(task, 'reviewDescription'),
            viewpoint: viewpoint && viewpointId ? { id: viewpointId, name: lastSegment(viewpointId), label: apiDefinitionFacts(api, viewpoint).attributes.label ?? lastSegment(viewpointId), viewKind: reader.attr(viewpoint, 'defaultViewKind') } : undefined,
        }];
    });
    const extensions: { layer: string; tasks: GuideWorkTask[]; elementKinds: string[]; viewpoints: GuideLayerViewpoint[] }[] = [];
    const endsOf = (connector: ApiElement) => api.ownedMembers(connector['@id'])
        .filter(m => m.isEnd === true || api.ownedRelationships(m['@id']).some(r => r['@type'] === 'ReferenceSubsetting'));

    // A `#DoneWhen` or `#LinkedWhen` dependency stated beside a step or inside its body.
    const MARKERS = { DoneWhen: 'doneWhen', LinkedWhen: 'linkedWhen' } as const;
    const collectMarked = (dependency: ApiElement) => {
        const names = api.ownedRelationships(dependency['@id']).filter(r => r['@type'] === 'Annotation').map(annotation => {
            const metadata = api.ownedMembers(annotation['@id'])[0]
                ?? ((annotation.ownedRelatedElement as { '@id': string }[] | undefined) ?? []).map(x => api.element(x['@id'])).find(Boolean);
            const type = metadata ? api.types(metadata['@id'])[0] : undefined;
            return type ? api.name(type['@id']) : undefined;
        });
        const marker = names.map(name => MARKERS[name as keyof typeof MARKERS]).find(Boolean);
        if (!marker) return;
        const ids = (key: string) => ((dependency[key] as { '@id': string }[] | undefined) ?? []).map(r => api.element(r['@id'])).filter(Boolean) as ApiElement[];
        for (const client of ids('client')) {
            marked.push({ client: api.qualifiedName(client['@id']) ?? '', rules: ids('supplier').map(s => api.name(s['@id']) ?? '').filter(Boolean), marker });
        }
    };

    const read = new Set(packages);
    const sources = packages.flatMap(packageName => {
        const pkg = api.resolve(packageName);
        if (!pkg) return [];
        const imported = api.ownedRelationships(pkg['@id'])
            .flatMap(relationship => relationship.visibility === 'public' ? importedPackage(api, relationship) ?? [] : [])
            .filter(name => isModelingStepsPackage(name) && !read.has(name) && read.add(name))
            .flatMap(name => api.resolve(name) ?? []);
        return [...imported, pkg].map(source => ({ source, packageName }));
    });
    for (const { source, packageName } of sources) {
        for (const member of api.ownedMembers(source['@id'])) {
            const id = api.qualifiedName(member['@id']) ?? '';
            if (isStep(member)) {
                const name = api.declaredName(member['@id']) ?? lastSegment(id);
                const step: GuideStep = {
                    id, name,
                    label: apiDefinitionFacts(api, member).attributes.label ?? humanize(name),
                    stage: reader.attr(member, 'stage'), level: reader.attr(member, 'level'),
                    role: reader.refQualified(member, 'role') ? lastSegment(reader.refQualified(member, 'role')!) : undefined,
                    guideViewpoint: reader.refQualified(member, 'guideViewpoint') ? lastSegment(reader.refQualified(member, 'guideViewpoint')!) : undefined,
                    inputKinds: reader.attrList(member, 'inputKinds'), outputKinds: reader.attrList(member, 'outputKinds'),
                    doneWhen: [], linkedWhen: [], objective: reader.attr(member, 'objectiveDescription'),
                    entryCriteria: reader.attr(member, 'entryCriteria'), exitCriteria: reader.attr(member, 'exitCriteria'),
                    predecessors: [], methodology: packageName,
                };
                steps.push(step);
                byId.set(id, step);
                for (const inner of api.ownedMembers(member['@id'])) if (inner['@type'] === 'Dependency') collectMarked(inner);
            } else if (isLayer(member)) {
                const name = api.declaredName(member['@id']) ?? lastSegment(id);
                const facts = apiDefinitionFacts(api, member);
                layers.push({
                    id, name, label: facts.attributes.label ?? name, purpose: facts.doc,
                    axis: reader.attr(member, 'axis'), stages: reader.attrList(member, 'stages').map(lastSegment),
                    elementKinds: reader.attrList(member, 'elementKinds'),
                    treeKinds: reader.attrList(member, 'treeKinds'),
                    placedBy: reader.attrList(member, 'placedBy'),
                    viewpoints: viewpointsOf(member),
                    workbench: reader.attr(member, 'workbench'),
                    tasks: tasksOf(member),
                    standardReference: reader.attr(member, 'standardReference'),
                    linkDescription: reader.attr(member, 'linkDescription'), importable: reader.attr(member, 'importable') === 'true',
                    methodology: packageName,
                });
            } else if (isExtension(member)) {
                extensions.push({ layer: reader.refQualified(member, 'extendedLayer') ?? '', tasks: tasksOf(member), elementKinds: reader.attrList(member, 'elementKinds'), viewpoints: viewpointsOf(member) });
            } else if (member['@type'] === 'SuccessionAsUsage') {
                const [from, to] = endsOf(member).map(end => api.referenced(end['@id'])[0]).map(f => f ? api.qualifiedName(f['@id']) : undefined);
                if (from && to) successions.push({ from, to });
            } else if (member['@type'] === 'Dependency') {
                collectMarked(member);
            } else if (member['@type'] === 'PartUsage' && reader.typeName(member) === 'RoleView') {
                const stakeholder = reader.refQualified(member, 'forStakeholder');
                if (stakeholder) roleViews.push({
                    stakeholder: lastSegment(stakeholder),
                    viewpoints: reader.refList(member, 'shownViewpoint').map(lastSegment), methodology: packageName,
                });
            }
        }
    }
    for (const dependency of marked) byId.get(dependency.client)?.[dependency.marker].push(...dependency.rules);
    for (const { from, to } of successions) byId.get(to)?.predecessors.push(from);
    for (const { layer, tasks, elementKinds, viewpoints } of extensions) {
        const row = layers.find(candidate => candidate.id === layer);
        if (!row) continue;
        // The clinical work comes before the operational work that refines it.
        row.tasks = [...tasks, ...row.tasks ?? []];
        row.elementKinds = [...row.elementKinds ?? [], ...elementKinds];
        row.viewpoints.push(...viewpoints);
    }
    return { steps: inWorkingOrder(steps, layers), layers, roleViews };
}
