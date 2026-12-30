# Anatomy extension: attribution

The anatomy this package provides is derived from the **Foundational Model of Anatomy (FMA)**,
release 5.1.0, by the **Structural Informatics Group, University of Washington**
(<http://purl.org/sig/ont/fma.owl>; source repository <https://github.com/uw-sig/FMA>).

The FMA is licensed under the **Creative Commons Attribution 4.0 International** licence (CC BY 4.0,
<https://creativecommons.org/licenses/by/4.0/>); the licence text is in `LICENSES/CC-BY-4.0.txt`.

**Changes made:** the FMA's OWL classes, class hierarchy and `someValuesFrom` restrictions were
converted to SysML v2 — part definitions, specialization, and part and reference features — by
`scripts/build_fma_index.py` in the MEMO ontology repository. The result is
`scripts/anatomy/data/fma-index.json.gz` in that repository and
`memo_extension_anatomy_vocabulary.sysml` in `@memoarchitect/extension-anatomy-base`. The classes
were divided into packages by body system. A relation between two packages is stated by the class of
the later one, where needed by its opposite or by the wider relation it is a kind of.
`scripts/anatomy/generate-fma.mjs` writes the classes in `src/anatomy/musculoskeletal/fma/`, each file with the
same attribution. Classes other than organ systems, body parts, organs, arteries, veins, nerves and
their parts are declared without relations. Inverse relations, anonymous class expressions,
attribute and temporal entities, deprecated terms, synonyms and non-English names were not
converted.

**Additions:** a few structures the FMA has no class for were added by MEMO. They are listed in
`scripts/anatomy/data/additions.json`, and each has an id that starts with `memo` instead of
`fma`. They are not part of the FMA, and the University of Washington has not reviewed them.

The University of Washington does not endorse MEMO or this conversion. The rest of the extension is
MIT-licensed, like MEMO.
