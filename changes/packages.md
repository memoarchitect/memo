---
ontology: major
core: major
diagrams: major
documents: major
standards: major
operational: major
functional: major
logical: major
implementation: major
realization: major
architecture: major
requirements: major
risk: major
cybersecurity: major
human-factors: major
verification: major
assurance: major
extension-clinical: major
methodology-default: major
tools: major
extension-anatomy: major
extension-anatomy-base: major
extension-anatomy-general: major
extension-anatomy-cardiovascular: major
extension-anatomy-nervous: major
extension-anatomy-musculoskeletal: major
extension-anatomy-endocrine: major
extension-anatomy-integumentary: major
extension-anatomy-digestive: major
extension-anatomy-urinary: major
extension-anatomy-reproductive: major
extension-anatomy-respiratory: major
extension-anatomy-body-regions: major
---
MEMO 2.0 is organized as its architecture and assurance V-model, and has one name and one way for each thing. `import memo::*` still gives the whole ontology.

**Run `memo upgrade` in your project**, or `memo migrate` without MEMO Architect. It brings a model of any 1.x version to 2.0 and lists each change. [Moving to 2.0](https://memoarchitect.com/memo/reference/stability/#moving-to-20) has the list of names that changed. A model that uses the one import and the common types needs no change.

What is different:

- **Each layer and each discipline is a package of its own.** Install one alone, or extend one without the others. `@memoarchitect/ontology` brings them together and declares nothing itself. The [map of the packages](https://memoarchitect.com/memo/architecture/packages/) follows the V-model.
- **Less to learn.** 152 definitions are gone: 100 keywords that repeated a relationship type, pairs of types for one thing, and records that nothing read.
- **Elements have only the attributes that are about them.** A risk no longer has a part number, and only a `CriticalTask` has a potential harm.
- **Clinical procedures are part of the ontology**, and so is what was the risk analysis extension. The package `@memoarchitect/extension-risk-analysis` is no longer published.
- **The body systems of the anatomy stay outside.** A project that uses them lists their packages, such as `@memoarchitect/extension-anatomy-digestive`.
- **Residual risk is checked.** The three rules on residual risk now also look at a `Risk` that states its residual estimate itself, so a model can have new findings.
- **AADL is in the implementation layer**, unmodified. A logical port that sets an attribute of AADL names `AADL::Feature` itself.
- **The method map** places critical tasks and hazard-related use scenarios under human factors, and essential performance, adverse events and clinical study hazards under risk.

A project that stays on 1.2 keeps working with a newer MEMO Tools. MEMO Architect always uses the ontology it comes with. An ontology 1.2 beside the clinical package of 2.0, or the other way round, is an error that names both versions.

For tools that read MEMO: a viewpoint, a rule or a value list is reported with the package that declares it, such as `memo_viewpoints_catalog_logical::vpLogicalArchitecture`. The layer of the risk discipline keeps the id `safety_risk`. Document templates are in the packages of their layers and disciplines, and `contentFolders('src/artifacts/templates/dhf')` in `@memoarchitect/tools` gives every folder.
