---
ontology: minor
core: minor
diagrams: minor
documents: minor
standards: minor
operational: minor
functional: minor
logical: minor
implementation: minor
realization: minor
architecture: minor
requirements: minor
risk: minor
cybersecurity: minor
human-factors: minor
verification: minor
assurance: minor
extension-clinical: minor
extension-risk-analysis: minor
tools: minor
---
Each layer and each discipline is a package of its own, and so are the diagram types, the documents and the standards. `@memoarchitect/ontology` brings them together and declares nothing itself. `import memo::*` still gives the whole ontology. See [The packages of MEMO](https://memoarchitect.com/memo/architecture/packages/).

**Almost every model made with 1.2 works as it is.** Every SysML package gives the names it gave before. Three cases need a change, and `memo upgrade` makes it, or `memo migrate` without MEMO Architect:

- An editor or program that reads folders needs the folders of the new packages. The command adds them to a `syside.toml`.
- The clinical package no longer installs the anatomy structures. A project that uses them lists the packages of their body systems, such as `@memoarchitect/extension-anatomy-digestive`. `memo validate` names a package that is missing from the list.
- A logical port that sets an attribute of AADL, such as `Latency`, names `AADL::Feature` itself. The command adds it.

A project that stays on 1.2 keeps working with a newer MEMO Tools. MEMO Architect always uses the ontology it comes with. An ontology from before 1.3 beside the clinical package of 1.3, or the other way round, is an error that names both versions. `memo upgrade` moves the whole project to one release.

What is new:

- **Clinical procedures are part of the ontology.** `import memo::*` brings them in.
- **The content of the risk analysis extension is part of the risk package.** `@memoarchitect/extension-risk-analysis` is deprecated and only passes that content on.
- **`CriticalTask` and `HazardRelatedUseScenario`** hold the attributes that only a critical task or a hazard-related scenario needs. Those attributes are deprecated on every other step and scenario, and removed in 2.0. [What is deprecated](https://memoarchitect.com/memo/reference/stability/#what-is-deprecated) lists the names and their replacements.
- **The package holds one folder less.** `profile/medical-modeling-profile` was an empty placeholder and is no longer part of `@memoarchitect/ontology`.
- **The source of each package is in `src/`**, in the same folder as in the repository, such as `src/architecture/logical/` in `@memoarchitect/logical`. Imports do not change.
- **The migration of a project from before 1.2** adds the packages of the body systems it uses, not the whole anatomy.
- **The rules CR-ONT-153 and CR-ONT-154** check that `errorAtElement` starts at a use error and `controlImplementedBy` at a risk control. The compiler reported this before.

For tools that read MEMO: a viewpoint, a rule or a value list is reported with the package that declares it, such as `memo_viewpoints_catalog_logical::vpLogicalArchitecture`. Document templates are in the packages of their layers and disciplines. `contentFolders('src/artifacts/templates/dhf')` in `@memoarchitect/tools` gives every folder.
