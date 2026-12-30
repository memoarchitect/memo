# Respiratory anatomy

The package `@memoarchitect/extension-anatomy-respiratory` declares the nasal cavity, larynx, trachea, bronchi, lungs and pleura. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The airway from the nasal cavity through the larynx and trachea to the bronchi and alveoli, the lungs with their lobes and segments, and the pleura. It declares 2,352 structures.

Use it for ventilation, airway management, bronchoscopy and thoracic surgery.

## Install

```bash
npm install @memoarchitect/extension-anatomy-respiratory
# or
sysand add memoarchitect/memo-extension-anatomy-respiratory
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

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
| The pharynx and the epiglottis, which FMA files with the digestive tract | [Digestive anatomy](anatomy-digestive.md) |
| The diaphragm and the muscles between the ribs | [Musculoskeletal anatomy](anatomy-musculoskeletal.md) |
| The nose as a region | [Body regions](anatomy-body-regions.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md), [Cardiovascular anatomy](anatomy-cardiovascular.md), [Nervous system anatomy](anatomy-nervous.md), [Musculoskeletal anatomy](anatomy-musculoskeletal.md), [Digestive anatomy](anatomy-digestive.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-respiratory/NOTICE.md).
