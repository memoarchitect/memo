---
ontology: major
extension-clinical: major
extension-risk-analysis: major
tools: major
---
Each layer and each discipline is a package of its own, and so are the diagram types, the documents and the standards. `@memoarchitect/ontology` brings them together and declares nothing itself. `import memo::*` still gives the whole ontology. See [The packages of MEMO](https://memoarchitect.com/memo/architecture/packages/).

Run `memo migrate-packages` to update a project from 1.x. It makes these changes, and names the lines you have to change yourself:

- **Clinical procedures are part of the ontology.** `import memo::*` brings them in. The clinical use case, workflow, scenario and step types are in the clinical package now.
- **The clinical package no longer brings anatomy in.** A project adds the anatomy packages it uses. `AnatomyEntity`, the root of all anatomy, is in the new `extension-anatomy-base` and comes with the ontology.
- **The risk analysis extension is part of the risk package.** `@memoarchitect/extension-risk-analysis` is deprecated and only passes that content on.
- **Some types are in another SysML package.** This matters to a file that imports a single package and not `memo::*`: `Motivates` is in `memo_assurance_requirements_needs`, `ErrorAtElement` in `memo_assurance_human_factors`, `ControlImplementedBy` and `RiskDriver` in `memo_assurance_safety_risk`, `DerivesCyberRequirement` and `CrossesTrustBoundary` in `memo_assurance_cybersecurity`, and `ADRArtifact` in `memo_architecture_decisions`.

A methodology of your own that selects `memo_architecture_operational::*` no longer selects the clinical types with it. Add `memo_extension_clinical::*`.

For tools that read MEMO: a viewpoint, a rule or a value list is reported with the package that declares it, such as `memo_viewpoints_catalog_logical::vpLogicalArchitecture`. Document templates are in the packages of their layers and disciplines. `contentFolders('src/artifacts/templates/dhf')` in `@memoarchitect/tools` gives every folder.
