# Endocrine anatomy

The package `@memoarchitect/extension-anatomy-endocrine` declares the thyroid, parathyroid, adrenal and pituitary glands. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The thyroid gland, the parathyroid glands, the adrenal glands with their cortex and medulla, and the pituitary gland, with the parts and cells of each. It declares 221 structures.

Use it for thyroid, parathyroid, adrenal and pituitary procedures.

## Install

```bash
npm install @memoarchitect/extension-anatomy-endocrine
# or
sysand add memoarchitect/memo-extension-anatomy-endocrine
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

## Example

```sysml
package endocrine_example {
    private import memo_extension_anatomy_endocrine::*;

    part patientThyroid : ThyroidGland;
    part removedLobe :> patientThyroid.leftLobeOfThyroidGland;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `ThyroidGland` | `fma9603` | Thyroid gland |
| `LeftLobeOfThyroidGland` | `fma13369` | Left lobe of the thyroid |
| `RightLobeOfThyroidGland` | `fma13368` | Right lobe of the thyroid |
| `ParathyroidGland` | `fma13890` | Parathyroid gland |
| `AdrenalGland` | `fma9604` | Adrenal gland |
| `LeftAdrenalGland` | `fma15630` | Left adrenal gland |
| `AdrenalCortex` | `fma15632` | Adrenal cortex |
| `AdrenalMedulla` | `fma15633` | Adrenal medulla |
| `PituitaryGland` | `fma13889` | Pituitary gland |
| `EndocrineSystem` | `fma9668` | Endocrine system |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The pancreas, including the islets that make insulin | [Digestive anatomy](anatomy-digestive.md) |
| The ovaries and testes | [Reproductive anatomy](anatomy-reproductive.md) |
| The pineal gland, which FMA files as part of the brain | [Nervous system anatomy](anatomy-nervous.md) |
| The thymus, which FMA files with the lymphatic organs | [Cardiovascular anatomy](anatomy-cardiovascular.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md), [Cardiovascular anatomy](anatomy-cardiovascular.md), [Nervous system anatomy](anatomy-nervous.md), [Musculoskeletal anatomy](anatomy-musculoskeletal.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-endocrine/NOTICE.md).
