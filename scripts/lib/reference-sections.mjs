// Reader-facing order shared by the reference indexes and source navigation.
const section = (area, title, prefix, guide, description) => ({ area, title, prefix, guide, description });
export const referenceSections = [
  ...[
    ['Operational', 'operational', 'People, goals, workflows and actions.'],
    ['Functional', 'functional', 'Functions the system must perform and the flows between them.'],
    ['Logical', 'logical', 'Systems, logical components and their interfaces.'],
    ['Implementation', 'implementation', 'Hardware and software definitions used to implement the design.'],
    ['Realization', 'realization', 'Physical equipment, deployment and connections.'],
  ].map(([title, slug, description]) => section('Architecture', title, `architecture/${slug}/`, `ontology/${slug}.md`, description)),
  section('Architecture', 'Architecture description', 'architecture/description/', 'reference/areas/architecture.md', 'Stakeholders, concerns and the architecture description that answers them.'),
  section('Architecture', 'Design decisions', 'architecture/decisions/', 'ontology/logical.md', 'Decisions and alternatives considered during design.'),
  section('Architecture', 'Variability', 'architecture/variability/', 'reference/areas/architecture.md', 'Features and choices shared across product variants.'),
  ...[
    ['Requirements', 'requirements'], ['Safety and risk', 'risk'],
    ['Cybersecurity', 'cybersecurity'], ['Human factors', 'human_factors'],
    ['Verification and validation', 'verification_validation'],
    ['Quality gates', 'quality_gates'],
  ].map(([title, slug]) => section('Assurance', title, `assurance/${slug}/`, slug === 'quality_gates' ? 'reference/areas/assurance.md' : `ontology/${{ risk: 'safety-risk' }[slug] ?? slug.replaceAll('_', '-')}.md`, `Definitions for ${title.toLowerCase()}.`)),
  ...[
    ['Core', 'core'], ['Artifacts', 'artifacts'], ['Viewpoints', 'viewpoints'],
    ['Methodology', 'methodology'], ['Rules', 'rules'],
  ].map(([title, slug]) => section('Foundations', title, `${slug}/`, `reference/areas/${slug}.md`, `Shared ${title.toLowerCase()} definitions.`)),
  section('Foundations', 'One import', 'memo.sysml', 'reference/index.md', 'Public imports of the base ontology.'),
  ...['messaging', 'ros'].map((slug) => section('Middleware', { ros: 'ROS 2' }[slug] ?? slug[0].toUpperCase() + slug.slice(1), `middleware/${slug}/`, `ontology/middleware/${slug}.md`, 'Opt-in middleware definitions inside the ontology.')),
  ...[['Clinical', 'clinical'], ['Anatomy', 'anatomy']]
    .map(([title, slug]) => section('Extensions', title, `extensions/${slug}`, `ontology/extensions/${slug.replaceAll('_', '-')}.md`, 'Optional domain definitions that specialize the base ontology.')),
];
export function sectionFor(record) {
  const found = referenceSections.find(({ prefix }) => record.relativeSource.startsWith(prefix));
  if (!found) throw new Error(`No reference section for ${record.sourcePath}`);
  return found;
}
