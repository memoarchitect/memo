# Nervous system anatomy

The package `@memoarchitect/extension-anatomy-nervous` declares the brain, spinal cord, nerves, ganglia and eyeballs. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The brain and its regions, tracts and nuclei, the spinal cord and meninges, the cranial and spinal nerves with their branches, the autonomic nerves and ganglia, and the eyeballs. It declares 23,538 structures.

Use it for neurostimulation, neurosurgery, ophthalmology, or to name a nerve that a procedure must protect.

## Install

```bash
npm install @memoarchitect/extension-anatomy-nervous
# or
sysand add memoarchitect/memo-extension-anatomy-nervous
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

## Example

```sysml
package nervous_example {
    private import memo_extension_anatomy_nervous::*;

    part patientBrain : Brain;
    part protectedNerve : RightPhrenicNerve;
    part treatedEye : Eyeball;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Brain` | `fma50801` | Brain |
| `Cerebellum` | `fma67944` | Cerebellum |
| `Thalamus` | `fma62007` | Thalamus |
| `Hippocampus` | `fma275020` | Hippocampus |
| `SpinalCord` | `fma7647` | Spinal cord |
| `DuraMater` | `fma9592` | Dura mater |
| `VagusNerve` | `fma5731` | Vagus nerve |
| `PhrenicNerve` | `fma6191` | Phrenic nerve |
| `SciaticNerve` | `fma19034` | Sciatic nerve |
| `OpticNerve` | `fma50863` | Optic nerve |
| `Eyeball` | `fma12513` | Eyeball |
| `Cornea` | `fma58238` | Cornea |
| `Lens` | `fma58241` | Lens |
| `Retina` | `fma58301` | Retina |
| `PinealBody` | `fma62033` | Pineal gland, part of the brain in FMA |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The eye as a region, with its eyelids | [Body regions](anatomy-body-regions.md) |
| The ear, including the middle and inner ear | [Body regions](anatomy-body-regions.md) |
| The arteries and veins of the brain | [Cardiovascular anatomy](anatomy-cardiovascular.md) |
| The pituitary gland | [Endocrine anatomy](anatomy-endocrine.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md), [Cardiovascular anatomy](anatomy-cardiovascular.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-nervous/NOTICE.md).
