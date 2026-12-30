// Where a file of MEMO's `src/` belongs in the `memo::` tree.
//
// `src/` groups the files by package and names each folder for what it holds: `src/architecture/logical/viewpoints/…`
// is in the logical package. The SysML names, which models use, group them by subject: `memo_viewpoints_logical_…`.
// `subjectPath` gives the second from the first. scripts/lib/layout.mjs has the
// same rules; a test compares them.

const RULES: readonly (readonly [RegExp, string])[] = [
    // A folder that only groups packages.
    [/^foundation\//, ''],
    // What the folder of a layer or a discipline has in common with the others is grouped by kind.
    [/^(?:(?:architecture|assurance)\/\w+|clinical|core|diagrams|documents|standards)\/(rules|viewpoints|middleware)\//, '$1/'],
    [/^(?:(?:architecture|assurance)\/\w+|clinical|diagrams|documents|standards)\/(enumerations|relationships)\//, 'core/$1/'],
    [/^(?:(?:architecture|assurance)\/\w+|core|documents)\/(configuration_management)\//, 'artifacts/$1/'],
    // The modeling steps are what a methodology uses, whichever package declares them.
    [/^(?:(?:architecture|assurance)\/\w+|clinical|diagrams)\/(modeling_steps)\//, 'methodology/$1/'],
    // The clinical levels stand above the operational ones and are worked in the same layer.
    [/^clinical\/levels\//, 'architecture/operational/clinical/'],
    // Folders and files whose name in `src/` says more than the name in the namespace.
    [/^rules\/invariants\//, 'rules/ontology/'],
    [/^viewpoints\/clinical_evidence\//, 'viewpoints/clinical/'],
    [/^core\/rule_types\/rule_types\b/, 'core/consistency_rules/consistency_rules'],
    [/^documents\/artifacts\//, 'artifacts/core/'],
    [/^documents\/artifact_kinds\//, 'artifacts/definitions/'],
    [/^documents\/glossary\//, 'artifacts/glossary/'],
    [/^(?:documents\/standards_tracing|standards\/clauses)\//, 'artifacts/standards/'],
    [/^assurance\/risk\/documents\//, 'artifacts/documents/risk_management/'],
    [/^assurance\/risk\//, 'assurance/safety_risk/'],
    [/^assurance\/traceability\/clinical_evaluation\//, 'assurance/verification_validation/clinical_evaluation/'],
    [/^assurance\/verification\//, 'assurance/verification_validation/'],
    [/^(architecture\/)common\/|^(assurance\/)traceability\//, '$1$2'],
    [/^architecture\/implementation\/hardware\/elements\/memo_hardware_elements\b/, 'architecture/implementation/hardware/common/memo_hardware_common'],
    // The packages that are not below `memo::` have their own folders only.
    [/^ontology\/(?=memo_\w+\.sysml$)|^clinical\/(?=(?:procedures|instruments)\/|clinical_extension\.sysml$)|^anatomy\/(?:all\/|base\/|[^/]+\/(?=fma\/))/, ''],
];

/**
 * The path of a source in the `memo::` tree, from its path in `src/`. Layers and namespaces go by it.
 * A path from before MEMO 1.3 has the subject first already and stays as it is.
 */
export function subjectPath(path: string): string {
    return RULES.reduce((place: string, [pattern, subject]) => place.replace(pattern, subject), path);
}
