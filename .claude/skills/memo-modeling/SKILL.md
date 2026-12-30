---
name: memo-modeling
description: Add or change a relationship, connection, port, flow, or any construct in the MEMO SysML v2 ontology under src/ or examples/. Use whenever a task would add a `connection def`, wire two elements together, or model containment or delegation — it enforces native-first modelling and the checks to run.
---

# MEMO modeling

MEMO **extends** SysML v2; it does not re-spell it. The failures below are all
silent — the model looks green while it is wrong — so the checks are not
optional.

## Before you write a `connection def`, check the corpus

**Do this first, unprompted.** A typed edge with no attributes is almost always
a construct SysML v2 already has, and a reinvented edge *suppresses the checking
the native one performs* — it stays invisible until the day the MEMO edge is
removed.

```bash
grep -rn "<the thing you mean>" packages/tools/corpus/sysml-v2-release/
```

Grep for the native form before proposing a new relationship. The known
duplicates and their native forms are tabulated in
`docs/reference/naming-and-native-constructs.md` — read it. In short:

| You want to say… | Native construct |
|---|---|
| this contains that | nesting (not a relationship) |
| this actor pursues that | `actor` |
| this use case includes that | `include use case` |
| this exhibits that state | `exhibit state` |
| this performs that function | `perform action` |
| this precedes that | `succession` / `first … then` |
| this depends on that | `dependency` |
| this is exposed in a view | `expose` |
| something moves between two points | `flow` |
| a port delegates to a nested port | `bind` |

Only define a `connection def` when the corpus has no equivalent — the ~40
ISO 14971 / IEC 62304 / IEC 62366 relationships (`Mitigates`, `Causes`,
`HasFailureMode`, …) are the reason MEMO exists. When SysML supplies the
relationship but MEMO needs regulated attributes, **type the native one**:
`allocation x : DeployedOn allocate a to b;`.

## `flow` transports, `bind` delegates

They are not interchangeable. `flow of <ItemDef>` says *what moves*. `bind`
makes an outer port and a nested inner port the same thing. **A delegation
cannot be a `flow`** — from outside a part an `in` port is a sink. Chapters 12
and 13 of `packages/tools/corpus/sysml-v2-release/sysml/src/training/` are the
normative statement.

## Gates: run these

- **`node --test test/package.test.mjs`** checks the layout of the packages and the examples.
- **`node scripts/check-boundaries.mjs`** compiles each package with only the packages it builds on.
- **`node packages/tools/scripts/check-syside-gate.mjs`** runs SysIDE, the stricter compiler, over `src/` and `examples/`. It needs a SysIDE licence.
- **`pnpm tools:build`** after any change in `packages/tools/src/`, before the tests: they run the compiled `lib/`.

## Never put rationale directly above a definition

The docs generator publishes the comment block immediately preceding a
definition as that definition's API description. A rationale comment above a
`connection def` becomes its published docs. **Put reasoning in the file
header**, never directly above the definition.
