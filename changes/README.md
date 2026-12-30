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
| `patch` | The same findings and the same documents, from the same packages: corrections only |
| `minor` | Findings or documents can differ: a new type, a new rule at the severity of a warning, a corrected rule, a changed template. Also a new or divided package, and content that moves to another package |
| `major` | A valid model can fail: a removed or renamed type, a warning that is now an error, an attribute that is now required |

A major change moves every package to the next major version together, and it brings a script that changes a project to fit. `memo upgrade` runs it.

## The script of a breaking change

Add `packages/tools/src/migrations/<the next major>.ts`, for example `2.0.0.ts`, and list it in `index.ts` there. `node scripts/check-changes.mjs` fails without it. A minor version adds a script too, named after that version, if something around a model has to change.

- Find what to change by what is in the project, not by a version number. Then a project that skipped versions gets the changes of all of them, and running the script twice changes nothing.
- Name every change in one line. Name what a person has to decide, and leave it as it is.
- Test it in `packages/tools/src/__tests__/separate-packages.test.ts` or a file of its own, with a project from before the change.

`node scripts/check-changes.mjs` compares each package with the version on npm. It fails when a changed package has no note, or a level that is too low. If it asks for too much, add `lower: <the reason>` between the `---` lines.

The release pull request collects the notes and deletes them. See [Versions and releases](https://memoarchitect.com/memo/reference/versions/).
