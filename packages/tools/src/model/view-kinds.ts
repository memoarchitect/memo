// ─── SysML v2 View Kinds ─────────────────────────────────────────────────────
//
// The SysML v2 specification defines eight standard view kinds. Every diagram
// in MEMO resolves to exactly one of them (Epic KK). The ontology mirrors this
// as `enum def DiagramViewKind` in memo::core::enumerations, declared on
// DiagramView as `attribute viewKind : DiagramViewKind`.
//
// Legacy `diagramType` keys (v1-flavored: bdd/ibd/ucd/...) remain the storage
// and wire format; this module is the single source of truth for mapping them
// onto the spec taxonomy.
// ─────────────────────────────────────────────────────────────────────────────

/** The MEMO drawing families, independent of the OMG view taxonomy. */
export enum DiagramKind {
    Context = 'context',
    Activity = 'activity',
    Tree = 'tree',
    InternalBlock = 'internalBlock',
    Sequence = 'sequence',
    StateMachine = 'stateMachine',
    General = 'general',
}

/** The public route key is a projection of the typed MEMO view. */
export const CONTEXT_VIEW = {
    definition: 'MemoContextView',
    presentation: 'contextDiagram',
    diagramType: 'context',
    viewKind: 'general',
    viewpoint: 'contextViewpoint',
    relation: 'InteractsInContext',
} as const;

export enum ContextSide {
    Actor = 'actor',
    ExternalSystem = 'externalSystem',
    Environment = 'environment',
    Constraint = 'constraint',
}

/** The eight standard SysML v2 view kinds. */
export const VIEW_KINDS = [
    'general',
    'interconnection',
    'actionflow',
    'statetransition',
    'sequence',
    'grid',
    'browser',
    'geometry',
] as const;

export type ViewKind = (typeof VIEW_KINDS)[number];

/** Compact identifier prefix used by views of each standard SysML view kind. */
export const VIEW_KIND_SHORT_ID_PREFIX: Record<ViewKind, string> = {
    general: 'GEN',
    interconnection: 'INT',
    actionflow: 'ACT',
    statetransition: 'STM',
    sequence: 'SEQ',
    grid: 'GRID',
    browser: 'BRW',
    geometry: 'GEO',
};

const VIEW_KIND_SET: ReadonlySet<string> = new Set(VIEW_KINDS);

export function isViewKind(value: string): value is ViewKind {
    return VIEW_KIND_SET.has(value);
}

/** Wire keys are stable links. A user-defined view inherits the nearest named notation. */
export interface DiagramNotation {
    diagramType: DiagramKey;
    definition: string;
    qualifiedName?: string;
    viewKind: ViewKind;
    diagramKind?: DiagramKind;
    /** Drawn from the element the view names, each time: the view exposes nothing else and stores no layout. */
    fromSubject?: boolean;
    /** What the view definition says it may select: relationships by name, and layers whose every relationship it may. */
    permittedRelationshipKinds?: readonly string[];
    permittedRelationshipLayers?: readonly string[];
}

const builtins = [
    { diagramType: 'general', definition: 'MemoGeneralView', viewKind: 'general', diagramKind: DiagramKind.General },
    { diagramType: 'tree', definition: 'MemoTreeView', viewKind: 'general', diagramKind: DiagramKind.Tree },
    { diagramType: 'act', definition: 'MemoActivityView', viewKind: 'actionflow', diagramKind: DiagramKind.Activity },
    { diagramType: 'ibd', definition: 'MemoInternalBlockView', viewKind: 'interconnection', diagramKind: DiagramKind.InternalBlock },
    { diagramType: 'nested', definition: 'MemoNestedSystemView', viewKind: 'interconnection', diagramKind: DiagramKind.InternalBlock, fromSubject: true },
    { diagramType: 'containment', definition: 'MemoContainmentView', viewKind: 'interconnection', diagramKind: DiagramKind.InternalBlock },
    { diagramType: 'context', definition: 'MemoContextView', viewKind: 'general', diagramKind: DiagramKind.Context },
    { diagramType: 'bdd', definition: 'MemoBlockDefinitionView', viewKind: 'general', diagramKind: DiagramKind.Tree },
    { diagramType: 'ftd', definition: 'MemoFunctionalTreeView', viewKind: 'general', diagramKind: DiagramKind.Tree },
    { diagramType: 'pkg', definition: 'MemoPackageView', viewKind: 'general', diagramKind: DiagramKind.Tree },
    { diagramType: 'afd', definition: 'MemoActionFlowView', viewKind: 'actionflow', diagramKind: DiagramKind.Activity },
    { diagramType: 'ofd', definition: 'MemoOperationalFlowView', viewKind: 'actionflow', diagramKind: DiagramKind.Activity },
    { diagramType: 'ffd', definition: 'MemoFunctionalFlowView', viewKind: 'actionflow', diagramKind: DiagramKind.Activity },
    { diagramType: 'par', definition: 'MemoParametricView', viewKind: 'interconnection', diagramKind: DiagramKind.InternalBlock },
    { diagramType: 'req', definition: 'MemoRequirementsView', viewKind: 'general', diagramKind: DiagramKind.General },
    { diagramType: 'ucd', definition: 'MemoUseCaseView', viewKind: 'general', diagramKind: DiagramKind.General },
    { diagramType: 'risk', definition: 'MemoRiskView', viewKind: 'general', diagramKind: DiagramKind.General },
    { diagramType: 'threat-model', definition: 'MemoThreatModelView', viewKind: 'general', diagramKind: DiagramKind.General },
    { diagramType: 'seq', definition: 'MemoSequenceView', viewKind: 'sequence', diagramKind: DiagramKind.Sequence },
    { diagramType: 'stm', definition: 'MemoStateTransitionView', viewKind: 'statetransition', diagramKind: DiagramKind.StateMachine },
    { diagramType: 'btree', definition: 'MemoBehaviorTreeView', viewKind: 'general', diagramKind: DiagramKind.Tree, fromSubject: true },
    { diagramType: 'geometry', definition: 'MemoScreenLayoutView', viewKind: 'geometry' },
    { diagramType: 'grid', definition: 'MemoGridView', viewKind: 'grid' },
    { diagramType: 'trace', definition: 'MemoRequirementsTraceView', viewKind: 'grid' },
    { diagramType: 'alloc', definition: 'MemoAllocationView', viewKind: 'grid' },
    { diagramType: 'fmea', definition: 'MemoFmeaView', viewKind: 'grid' },
    { diagramType: 'browser', definition: 'MemoBrowserView', viewKind: 'browser' },
] as const;

export type DiagramKey = typeof builtins[number]['diagramType'];
export const DIAGRAM_NOTATIONS: readonly DiagramNotation[] = builtins;
const notationByDefinition = new Map(DIAGRAM_NOTATIONS.map(entry => [entry.definition, entry]));

const listOf = (value: string | undefined) => value?.split(',').map(entry => entry.trim()).filter(Boolean);

/** An extension inherits its closest notation, including its renderer and validation. */
export function diagramNotation(definition: string, registry?: import('./kind-registry.js').KindRegistry): DiagramNotation | undefined {
    for (const name of registry?.viewLineage(definition) ?? [definition]) {
        const base = notationByDefinition.get(name);
        if (!base) continue;
        const stated = registry?.getViewDefaults(definition);
        const kinds = listOf(stated?.permittedRelationshipKinds), layers = listOf(stated?.permittedRelationshipLayers);
        if (name === definition && !kinds && !layers) return base;
        return {
            ...base, definition,
            ...(kinds && { permittedRelationshipKinds: kinds }), ...(layers && { permittedRelationshipLayers: layers }),
        };
    }
    return undefined;
}

export function diagramNotations(registry?: import('./kind-registry.js').KindRegistry): DiagramNotation[] {
    const result = DIAGRAM_NOTATIONS.map(entry => diagramNotation(entry.definition, registry) ?? entry);
    for (const name of registry?.viewDefinitionNames() ?? []) {
        if (notationByDefinition.has(name)) continue;
        const extension = diagramNotation(name, registry);
        if (extension) result.push({ ...extension, qualifiedName: registry?.projectViewName(name) });
    }
    return result;
}

export const DIAGRAM_TYPE_TO_VIEW_KIND: Record<string, ViewKind> = Object.fromEntries(
    DIAGRAM_NOTATIONS.map(({ diagramType, viewKind }) => [diagramType, viewKind]),
);

/**
 * Normalize a declared viewKind attribute value to a spec view kind.
 * Enum references arrive from the parser as qualified names
 * ("DiagramViewKind::general") — strip the qualifier and validate.
 * Returns undefined for absent or non-taxonomy values (e.g. the
 * DocumentViewKind values that DocumentView declares under the same
 * attribute name).
 */
export function normalizeViewKind(raw: string | undefined): ViewKind | undefined {
    if (!raw) return undefined;
    const unqualified = raw.split('::').pop()!.trim();
    return isViewKind(unqualified) ? unqualified : undefined;
}

/**
 * Resolve the view kind for a view element: an explicitly declared
 * `viewKind` wins; otherwise the legacy `diagramType` key is mapped.
 * Views with neither (document-backed views) resolve to `browser`,
 * the hierarchical membership kind.
 */
export function resolveViewKind(
    declaredViewKind: string | undefined,
    diagramType: string | undefined
): ViewKind {
    const declared = normalizeViewKind(declaredViewKind);
    if (declared) return declared;
    if (diagramType) return DIAGRAM_TYPE_TO_VIEW_KIND[diagramType] ?? 'general';
    return 'browser';
}
