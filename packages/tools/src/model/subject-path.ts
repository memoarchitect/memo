// Where a file of MEMO's `src/` belongs in the `memo::` tree.

const SHARED = '(?=(?:core|rules|viewpoints|artifacts|middleware)/)';
const SUBJECT_RULES: readonly (readonly [RegExp, string])[] = [
    [new RegExp(`^(?:architecture/(?:common|operational|functional|logical|implementation|realization)|assurance/(?:common|requirements|safety_risk|cybersecurity|human_factors|verification_validation))/${SHARED}`), ''],
    [/^(architecture|assurance)\/common\//, '$1/'],
    [/^core\/(?:base|diagrams|documents|standards)\/(?=(?:rules|viewpoints|artifacts)\/)/, ''],
    [/^core\/(?:base|diagrams|documents|standards)\//, 'core/'],
    [/^ontology\/(?=memo_\w+\.sysml$)|^assurance\/risk_analysis\/|^clinical\/(?=(?:core|rules|viewpoints|procedures|instruments)\/|clinical_extension\.sysml$)|^anatomy\/(?:all\/|base\/|[^/]+\/(?=fma\/))/, ''],
];

/**
 * From 1.3 MEMO's `src/` groups its files by package, `src/architecture/logical/viewpoints/…`. Layers and namespaces go
 * by subject, as the SysML names do: `viewpoints/…`. This gives the second from the first, for a path below `src/`.
 * A path from before 1.3 has the subject first already and stays as it is. scripts/lib/layout.mjs has the same rule.
 */
export function subjectPath(path: string): string {
    const rule = SUBJECT_RULES.find(([pattern]) => pattern.test(path));
    return rule ? path.replace(rule[0], rule[1]) : path;
}
