# @memoarchitect/extension-anatomy-urinary

Urinary anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the kidneys, ureters, urinary bladder and urethra.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-urinary/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-urinary) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The kidneys with their cortex, medulla, calyces and nephrons, the ureters, the urinary bladder and the urethra. It declares 1,055 structures.

Use it for dialysis, stone treatment, catheters and stents.

## Install

```bash
npm install @memoarchitect/extension-anatomy-urinary
# or
sysand add memoarchitect/memo-extension-anatomy-urinary
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

## Example

```sysml
package urinary_example {
    private import memo_extension_anatomy_urinary::*;

    part treatedKidney : LeftKidney;
    part stentedUreter : Ureter;
    part drainedOrgan : UrinaryBladder;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Kidney` | `fma7203` | Kidney |
| `LeftKidney` | `fma7205` | Left kidney |
| `RightKidney` | `fma7204` | Right kidney |
| `RenalPelvis` | `fma15575` | Renal pelvis |
| `Nephron` | `fma17640` | Nephron |
| `Glomerulus` | `fma15624` | Glomerulus |
| `Ureter` | `fma9704` | Ureter |
| `UrinaryBladder` | `fma15900` | Urinary bladder |
| `TrigoneOfUrinaryBladder` | `fma15910` | Trigone of the bladder |
| `Urethra` | `fma19667` | Urethra |
| `MaleUrethra` | `fma19668` | Male urethra |
| `FemaleUrethra` | `fma19669` | Female urethra |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The renal arteries and veins | [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular) |
| The adrenal glands, which sit on the kidneys | [`extension-anatomy-endocrine`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-endocrine) |
| The prostate | [`extension-anatomy-reproductive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-reproductive) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general), [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular), [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous), [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal), [`extension-anatomy-endocrine`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-endocrine), [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
