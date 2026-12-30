# @memoarchitect/extension-anatomy-reproductive

Reproductive anatomy as SysML v2 types for [MEMO](https://memoarchitect.com/memo/) models, from the Foundational Model of Anatomy (FMA): the uterus, ovaries, vagina, breasts, prostate, testes and external genitals.

[Documentation](https://memoarchitect.com/memo/ontology/extensions/anatomy-reproductive/) · [Source](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-reproductive) · [Issues](https://github.com/memoarchitect/memo/issues)

## What it holds

The female and male internal and external genital organs, with their ducts and glands, and the breasts. It declares 2,195 structures.

Use it for gynecology, obstetrics, urology and breast devices.

## Install

```bash
npm install @memoarchitect/extension-anatomy-reproductive
# or
sysand add memoarchitect/memo-extension-anatomy-reproductive
```

To have all of anatomy, install [`@memoarchitect/extension-anatomy`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy) instead. It brings in this package and the others.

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
| The urethra | [`extension-anatomy-urinary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-urinary) |
| The pelvis and perineum as regions | [`extension-anatomy-body-regions`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-body-regions) |
| The skin of the breast | [`extension-anatomy-integumentary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-integumentary) |

## What it depends on

It depends on `extension-anatomy-base` and on these packages, because some of its structures name some of theirs. They are installed with it: [`extension-anatomy-general`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-general), [`extension-anatomy-cardiovascular`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-cardiovascular), [`extension-anatomy-nervous`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-nervous), [`extension-anatomy-musculoskeletal`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-musculoskeletal), [`extension-anatomy-integumentary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-integumentary), [`extension-anatomy-digestive`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-digestive), [`extension-anatomy-urinary`](https://github.com/memoarchitect/memo/tree/main/packages/extension-anatomy-urinary).

## Attribution and license

The anatomy is derived from the **Foundational Model of Anatomy (FMA)**, release 5.1.0, by the Structural Informatics Group, University of Washington (<http://purl.org/sig/ont/fma.owl>, <https://github.com/uw-sig/FMA>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). It was changed: the OWL classes, hierarchy and restrictions were converted to SysML v2, a selection of the relations was kept, and MEMO added a few classes, whose ids do not begin with `fma`.

MEMO's own content is MIT.
