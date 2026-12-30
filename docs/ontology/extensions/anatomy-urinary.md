# Urinary anatomy

The package `@memoarchitect/extension-anatomy-urinary` declares the kidneys, ureters, urinary bladder and urethra. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The kidneys with their cortex, medulla, calyces and nephrons, the ureters, the urinary bladder and the urethra. It declares 1,055 structures.

Use it for dialysis, stone treatment, catheters and stents.

## Install

```bash
npm install @memoarchitect/extension-anatomy-urinary
# or
sysand add memoarchitect/memo-extension-anatomy-urinary
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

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
| The renal arteries and veins | [Cardiovascular anatomy](anatomy-cardiovascular.md) |
| The adrenal glands, which sit on the kidneys | [Endocrine anatomy](anatomy-endocrine.md) |
| The prostate | [Reproductive anatomy](anatomy-reproductive.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md), [Cardiovascular anatomy](anatomy-cardiovascular.md), [Nervous system anatomy](anatomy-nervous.md), [Musculoskeletal anatomy](anatomy-musculoskeletal.md), [Endocrine anatomy](anatomy-endocrine.md), [Digestive anatomy](anatomy-digestive.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-urinary/NOTICE.md).
