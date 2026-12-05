# Anatomy extension

Use the Anatomy extension when an action must identify the anatomical structure on which it acts. It supplies an abstract vocabulary and selectors for a project anatomy library. It does not declare the complete FMA anatomy as part of every model.

## Elements added by this extension

### Parts

| Definition | Parent | What it represents |
| --- | --- | --- |
| <span id="anatomyselector"></span>[`AnatomySelector`](../../sysml-api/extensions/anatomy/src/selector/memo_extension_anatomy_selector.md#anatomyselector) | `MemoPart` | A selection of FMA identifiers and a depth for including their anatomical parts in a project library. |
| <span id="anatomyentity"></span>[`AnatomyEntity`](../../sysml-api/extensions/anatomy/src/vocabulary/memo_extension_anatomy_vocabulary.md#anatomyentity) (abstract) | `MemoPart` | Abstract parent for anatomical structures in a generated anatomy library. It supplies the common anatomical part and reference features. |

## Import the extension

Use the public package `memo_extension_anatomy`. Its source is in `extensions/anatomy/src/`. Make the base ontology and this source available to your SysML compiler. It declares no dependency on another extension.

## Select anatomy for a project

`AnatomySelector.fmaSeeds` contains one or more FMA identifiers. `partDepth` controls how many levels of anatomical parts to include; its default is two. The supplied `upperGastrointestinal` selector chooses the esophagus, stomach, duodenum and jejunum, with a depth of three.

```sysml
package selected_anatomy {
    public import memo_extension_anatomy::*;
    part selectedStructures : AnatomySelector {
        attribute :>> fmaSeeds = ("fma7148", "fma7206");
        attribute :>> partDepth = 2;
    }
}
```

This declares the selection. It does not declare stomach or duodenum parts. The project anatomy library generated from that selection contains concrete definitions that specialize `AnatomyEntity`. Use those definitions to type anatomical parts, then reference the parts from an `OperativeAction.targets` feature. The generation procedure belongs in the [MEMO Tools documentation](https://memoarchitect.com/memo-tools/).

## Understand the anatomy vocabulary

`AnatomyEntity` is abstract. Its part features represent anatomical composition; its reference features represent relationships such as adjacency, location and connection. The generated library preserves the selected FMA specializations and supported relationships. See its [feature table](../../sysml-api/extensions/anatomy/src/vocabulary/memo_extension_anatomy_vocabulary.md#anatomyentity) for the exact names.

The vocabulary derives from the Foundational Model of Anatomy 5.1.0, University of Washington Structural Informatics Group. It is licensed under CC BY 4.0. The conversion includes classes, their hierarchy and supported restrictions; it excludes inverse relations, anonymous class expressions, attribute and temporal entities, deprecated terms, synonyms and non-English names. Keep the attribution supplied in generated files. See the repository's [attribution notice](https://github.com/memoarchitect/memo/blob/main/extensions/anatomy/NOTICE.md).
