# Change notes

A pull request that changes what a package holds adds a file here. The name of the file does not matter. It says which packages change, by how much, and what a project notices:

```markdown
---
ontology: minor
tools: patch
---
A port without a type now gets a warning. `memo validate` shows the line of the port.
```

A package is named without `@memoarchitect/`. The levels are:

| Level | What a project notices |
| --- | --- |
| `patch` | The same findings and the same documents |
| `minor` | Findings or documents can differ: a new type, a new rule at the severity of a warning, a corrected rule, a changed template |
| `major` | A valid model can fail: a removed or renamed type, a warning that is now an error, an attribute that is now required |

A major change moves every package to the next major version together, with a migration command.

`node scripts/check-changes.mjs` compares each package with the version on npm. It fails when a changed package has no note, or a level that is too low. If it asks for too much, add `lower: <the reason>` between the `---` lines.

The release pull request collects the notes and deletes them. See [Versions and releases](https://memoarchitect.com/memo/reference/versions/).
