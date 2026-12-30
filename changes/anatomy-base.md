---
extension-anatomy: minor
extension-anatomy-base: minor
extension-anatomy-general: minor
extension-anatomy-cardiovascular: minor
extension-anatomy-nervous: minor
extension-anatomy-musculoskeletal: minor
extension-anatomy-endocrine: minor
extension-anatomy-integumentary: minor
extension-anatomy-digestive: minor
extension-anatomy-urinary: minor
extension-anatomy-reproductive: minor
extension-anatomy-respiratory: minor
extension-anatomy-body-regions: minor
---
The anatomy packages depend on `extension-anatomy-base` and not on the whole ontology. `AnatomyEntity` and the anatomical relations moved there from `extension-anatomy-general`. The structures are the same, and they work with an ontology from before 1.3 too. Every anatomy package has the version 1.3.0, because `memo upgrade` of MEMO Architect 1.2 and earlier expects them to have the version of the ontology.
