# Reproductive anatomy

The package `@memoarchitect/extension-anatomy-reproductive` declares the uterus, ovaries, vagina, breasts, prostate, testes and external genitals. It is one of the packages of the [Anatomy extension](anatomy.md).

## What it holds

The female and male internal and external genital organs, with their ducts and glands, and the breasts. It declares 2,195 structures.

Use it for gynecology, obstetrics, urology and breast devices.

## Install

```bash
npm install @memoarchitect/extension-anatomy-reproductive
# or
sysand add memoarchitect/memo-extension-anatomy-reproductive
```

The package [`@memoarchitect/extension-anatomy`](anatomy.md) brings in this one and all the others.

## Example

```sysml
package reproductive_example {
    private import memo_extension_anatomy_reproductive::*;

    part patientUterus : Uterus;
    part treatedLayer : Endometrium;
    part examinedBreast : Breast;
}
```

Every name is the FMA name written in CamelCase, singular, with a left and a right version where the body has two. The FMA id is the short name, so either can be used as the type.

## Main structures

These are the ones most often used. Each one also has its parts, down to the smallest that FMA names.

| Type | FMA id | What it is |
| --- | --- | --- |
| `Uterus` | `fma17558` | Uterus |
| `CervixOfUterus` | `fma17740` | Cervix |
| `Endometrium` | `fma17742` | Endometrium |
| `Ovary` | `fma7209` | Ovary |
| `UterineTube` | `fma18245` | Fallopian tube |
| `Vagina` | `fma19949` | Vagina |
| `Vulva` | `fma20462` | Vulva |
| `Breast` | `fma9601` | Breast |
| `MammaryGland` | `fma286452` | Mammary gland |
| `Prostate` | `fma9600` | Prostate |
| `Testis` | `fma7210` | Testis |
| `Epididymis` | `fma18255` | Epididymis |
| `DeferentDuct` | `fma19234` | Vas deferens |
| `SeminalVesicle` | `fma19386` | Seminal vesicle |
| `Penis` | `fma9707` | Penis |
| `Scrotum` | `fma18252` | Scrotum |

## Structures in other packages

| Looking for | Package |
| --- | --- |
| The urethra | [Urinary anatomy](anatomy-urinary.md) |
| The pelvis and perineum as regions | [Body regions](anatomy-body-regions.md) |
| The skin of the breast | [Skin and integument](anatomy-integumentary.md) |

## What it depends on

It depends on [`extension-anatomy-base`](anatomy-base.md) and on these packages, because some of its structures name some of theirs. They are installed with it: [Shared anatomy types](anatomy-general.md), [Cardiovascular anatomy](anatomy-cardiovascular.md), [Nervous system anatomy](anatomy-nervous.md), [Musculoskeletal anatomy](anatomy-musculoskeletal.md), [Skin and integument](anatomy-integumentary.md), [Digestive anatomy](anatomy-digestive.md), [Urinary anatomy](anatomy-urinary.md).

The anatomy is derived from the Foundational Model of Anatomy (FMA) 5.1.0, University of Washington Structural Informatics Group, under CC BY 4.0. See the [attribution notice](https://github.com/memoarchitect/memo/blob/main/packages/extension-anatomy-reproductive/NOTICE.md).
