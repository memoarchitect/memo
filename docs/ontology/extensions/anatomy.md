# Anatomy extension

Use the Anatomy extension when an action must identify the anatomical structure on which it acts. It supplies an abstract vocabulary and selectors for a project anatomy library. It does not declare the complete FMA anatomy as part of every model.

[Element reference and diagram](#element-reference)

## Import the extension

Use the public package `memo_extension_anatomy`. Its source is in `extensions/anatomy/src/`. Make the base ontology and this source available to your SysML compiler. It declares no dependency on another extension.

## Select anatomy for a project

`AnatomySelector.fmaSeeds` contains one or more FMA identifiers. `partDepth` controls how many levels of anatomical parts to include; its default is two. The supplied `upperGastrointestinal` selector chooses the esophagus, stomach, duodenum and jejunum, with a depth of three.

[![Both seeds use a depth of two. The number of parts shown is illustrative.](../../assets/modeling/selector-depth.svg){ .memo-presentation-graphic }](../../assets/modeling/selector-depth.svg)

```sysml
package selected_anatomy {
    public import memo_extension_anatomy::*;
    part selectedStructures : AnatomySelector {
        attribute :>> fmaSeeds = ("fma7148", "fma7206");
        attribute :>> partDepth = 2;
    }
}
```

This declares the selection. It does not declare stomach or duodenum parts. The project anatomy library generated from that selection contains concrete definitions that specialize `AnatomyEntity`. Use those definitions to type anatomical parts, then reference the parts from an `OperativeAction.targets` feature. Run `memo-architect anatomy generate` (see the [MEMO Architect CLI Reference](https://memoarchitect.com/memo-architect/cli/commands/)).

## Understand the anatomy vocabulary

`AnatomyEntity` is abstract. Its part features represent anatomical composition; its reference features represent relationships such as adjacency, location and connection. The generated library preserves the selected FMA specializations and supported relationships. See its [feature table](../../sysml-api/extensions/anatomy/src/vocabulary/memo_extension_anatomy_vocabulary.md#anatomyentity) for the exact names.

The vocabulary derives from the Foundational Model of Anatomy 5.1.0, University of Washington Structural Informatics Group. It is licensed under CC BY 4.0. The conversion includes classes, their hierarchy and supported restrictions; it excludes inverse relations, anonymous class expressions, attribute and temporal entities, deprecated terms, synonyms and non-English names. MEMO adds a few classes FMA lacks, such as the cavotricuspid isthmus. They have `memo` identifiers in place of `fma` ones, are listed in `extensions/anatomy/data/additions.json`, and are selected and generated in the same way. Keep the attribution supplied in generated files. See the repository's [attribution notice](https://github.com/memoarchitect/memo/blob/main/extensions/anatomy/NOTICE.md).

<!-- element-reference:start -->
## Element reference

<!-- layer-element-overview:start -->
[![All definitions in the anatomy extension, grouped by purpose, with their SysML kinds and parent types.](../../assets/ontology/elements-extension-anatomy.svg){ .memo-presentation-graphic }](../../assets/ontology/elements-extension-anatomy.svg)

[How to read the diagrams](../foundations/index.md#how-to-read-the-figures). Dashed cards show parent types defined outside the group. Each card names its direct parents.

[Open the diagram](../../assets/ontology/elements-extension-anatomy.svg) · [Download the editable diagrams](../../assets/ontology/extension-element-overviews.drawio)
<!-- layer-element-overview:end -->

### Anatomy definitions and selection

| Element | Description | Declaration |
| --- | --- | --- |
| <span id="anatomyentity"></span>[`AnatomyEntity`](#anatomyentity) | Abstract parent for anatomical structures in a generated anatomy library. It supplies the common anatomical part and reference features. | [API](../../sysml-api/extensions/anatomy/src/vocabulary/memo_extension_anatomy_vocabulary.md#anatomyentity) |
| <span id="anatomyselector"></span>[`AnatomySelector`](#anatomyselector) | A selection of FMA identifiers and a depth for including their anatomical parts in a project library. | [API](../../sysml-api/extensions/anatomy/src/selector/memo_extension_anatomy_selector.md#anatomyselector) |

The [SysML reference](../../sysml-api/index.md) lists each definition’s direct and inherited features, including its parent types.
<!-- element-reference:end -->
