# @memoarchitect/extension-anatomy-respiratory

Respiratory anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the nasal cavity, larynx, trachea, bronchi, lungs and pleura.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-respiratory/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-respiratory) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The airway from the nasal cavity through the larynx and trachea to the bronchi and alveoli, the lungs with their lobes and segments, and the pleura. It declares 2,352 structures.

Use it for ventilation, airway management, bronchoscopy and thoracic surgery.

## Install

```bash
npm install @memoarchitect/extension-anatomy-respiratory
# or
sysand add memoarchitect/memo-extension-anatomy-respiratory
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

## Example

```sysml
package respiratory_example {
    private import memo_extension_anatomy_respiratory::*;

    part airway : Trachea;
    part biopsySite : UpperLobeOfLeftLung;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `NasalCavity` | `fma54378` | Nasal cavity |
| `Larynx` | `fma55097` | Larynx |
| `VocalFold` | `fma55457` | Vocal fold |
| `Trachea` | `fma7394` | Trachea |
| `RightMainBronchus` | `fma7395` | Right main bronchus |
| `LeftMainBronchus` | `fma7396` | Left main bronchus |
| `Bronchiole` | `fma7410` | Any bronchiole |
| `AlveolarSac` | `fma7317` | Alveolar sac |
| `Lung` | `fma7195` | Lung |
| `RightLung` | `fma7309` | Right lung |
| `UpperLobeOfLeftLung` | `fma7370` | Upper lobe of the left lung |
| `Pleura` | `fma9583` | Pleura |
| `PleuralCavity` | `fma9740` | Pleural cavity |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The pharynx and the epiglottis, which FMA files with the digestive tract | [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive) |
| The diaphragm and the muscles between the ribs | [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal) |
| The nose as a region | [`extension-anatomy-body-regions`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-body-regions) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general), [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular), [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous), [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal), [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
