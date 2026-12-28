# Install as a KerML archive (`.kpar`)

A **KerML Project Archive** (`.kpar`) packages SysML v2 library content. Using
an existing archive needs no Node toolchain or MEMO tooling. Building an
archive from this repository requires `sysand`.

Use this route only when your SysML v2 environment can load `.kpar` libraries.

## Why this route exists

The repository build stages its sources in a `sysand` project and produces versioned `.kpar` archives. Use an archive when the target environment supports that package format. The build check verifies the staged sources with the configured toolchain; it does not establish compatibility with every modeling environment.

The build produces the base ontology, the default methodology and a separate archive for each of the seven optional extensions:

| Archive | Contains |
| --- | --- |
| `memo-ontology` | The ontology: core, architecture, assurance, artifacts, rules and viewpoints. It includes the AADL library, unmodified. |
| `memo-methodology-default` | The default methodology, which depends on `memo-ontology` |
| `memo-extension-<name>` | One optional extension: clinical, anatomy, aadl, cloud, container, messaging or ros. It depends on the base ontology and any extensions it imports, not on the methodology. |

Compiled archives are build output and are not stored under `src/` or committed
to the repository.

## 1. Download prebuilt archives (recommended)

Every GitHub Release (`v1.0.0` and later) attaches the prebuilt `.kpar` archives directly as release assets (`memo-ontology-<ver>.kpar`, `memo-methodology-default-<ver>.kpar`, `sysmlv2-aadl-0.0.1.kpar`, and each `memo-extension-<name>-<ver>.kpar`):

- Browse releases: [github.com/memoarchitect/memo/releases](https://github.com/memoarchitect/memo/releases)
- Download the `.kpar` files you need (at minimum `sysmlv2-aadl-0.0.1.kpar`, `memo-ontology-1.0.0.kpar`, and `memo-methodology-default-1.0.0.kpar`, plus any optional extensions) and add them to your `sysand` project or SysML v2 tool's library path.

## 2. Or build the archives locally with `sysand`

Install [`sysand`](https://docs.sysand.org/) and confirm it is on your `PATH`:

```bash
sysand --version
```

From a source checkout, run:

```bash
node scripts/build-kpar.mjs
```

The script writes versioned archives below `output/kpar/memo-ontology/` and
`output/kpar/memo-methodology-default/`, with each extension below
`output/kpar/memo-extension-<name>/`. It fails when the external parse
reports an error.

## 3. Install the archive

Use the target modeling environment's library or package installation
mechanism. The procedure is environment-specific.

For a `sysand` project, list the MEMO archive alongside the standard libraries
in `.project.json`:

```json
{
  "name": "my-device",
  "version": "0.1.0",
  "license": "MIT",
  "usage": [
    { "resource": "urn:kpar:memo-ontology" },
    { "resource": "urn:kpar:semantic-library" },
    { "resource": "urn:kpar:systems-library" }
  ]
}
```

If you also want the default methodology, add
`{ "resource": "urn:kpar:memo-methodology-default" }`.

For an optional extension, register its archive and dependencies too. Clinical requires Anatomy; ROS requires Messaging and Containers. See [Extensions](../../ontology/extensions/index.md) before choosing the archives.

The methodology is outside `memo::` in the archives, because `memo-ontology` does not depend on it. `import memo::*;` gives the ontology only. Import the methodology packages you use, such as `memo_methodology_core::*`. `memo_namespace_methodology` lists them all.

## 4. Confirm the import resolves

```sysml
package import_check {
    private import memo::*;

    part reviewer : User;
}
```

Build your project. If `User` resolves, MEMO is available.

## Trade-offs

- **Pinning is manual.** Retain the `.kpar` you built against and record its
  version, since there is no lock file doing it for you.
- **Installation differs by environment.** `.kpar` support and library
  registration are provided by the selected SysML v2 environment.

## Next

- [Temperature Alarm tutorial](../../tutorials/first-model.md) — build a first model
- [SysML source reference](../../reference/index.md) — what the library defines
