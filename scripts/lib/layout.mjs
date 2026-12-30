// Where a file of `src/` belongs in the `memo::` tree.
//
// `src/` groups the sources by package: `src/architecture/logical/viewpoints/…` is in the logical package. Its SysML
// name groups them by subject: `memo_viewpoints_logical_…`. This gives the second from the first, so
// `viewpoints/…`. MEMO Tools has the same rule in packages/tools/src/model/subject-path.ts; a test compares them.

const SHARED = '(?=(?:core|rules|viewpoints|artifacts|middleware)/)';
const RULES = [
    [new RegExp(`^(?:architecture/(?:common|operational|functional|logical|implementation|realization)|assurance/(?:common|requirements|safety_risk|cybersecurity|human_factors|verification_validation))/${SHARED}`), ''],
    [/^(architecture|assurance)\/common\//, '$1/'],
    [/^core\/(?:base|diagrams|documents|standards)\/(?=(?:rules|viewpoints|artifacts)\/)/, ''],
    [/^core\/(?:base|diagrams|documents|standards)\//, 'core/'],
    [/^(?:ontology|clinical|assurance\/risk_analysis|anatomy\/[^/]+)\//, ''],
];

/** The path of a source in the `memo::` tree, from its path in `src/`. */
export function subjectPath(path) {
    const rule = RULES.find(([pattern]) => pattern.test(path));
    return rule ? path.replace(rule[0], rule[1]) : path;
}
