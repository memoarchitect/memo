# Set up the first model

This setup uses the published ontology 0.24.0. The temperature-alarm tutorial uses definitions available in that release and in the 0.26.0 development source. No MEMO application is required to compile the model.

## Create the directory and install the library

Create an empty directory called `temperature-alarm-tutorial` and open a terminal there. With Node.js and npm installed, run:

```bash
npm init -y
npm install --save-exact @memoarchitect/ontology@0.24.0
```

Keep `package.json` and `package-lock.json`. They identify the library used by this model.

Create `temperature_alarm.sysml` in the same directory. The completed directory will contain:

```text
temperature-alarm-tutorial/
  package.json
  package-lock.json
  temperature_alarm.sysml
  syside.toml
  node_modules/@memoarchitect/ontology/src/
```

## Configure a SysML environment

The environment must load both your model and the installed library. For a SysIDE project, create `syside.toml` beside the model:

```toml
include = ["temperature_alarm.sysml", "node_modules/@memoarchitect/ontology/src"]
```

Open this directory in your SysIDE environment. Other conforming environments can use the same two source locations through their library settings. The environment supplies the SysML/KerML standard libraries; do not copy those definitions into your file.

Start the file with this import check:

```sysml
package import_check {
    private import memo::*;
    part clinician : User;
}
```

Run the environment's compiler/diagnostic check. `User` should resolve without an unknown-type diagnostic. Replace this scratch content with section 1 of the [tutorial](first-model.md), then add the remaining sections in order.

## Check the finished model

Compile the complete file from the tutorial using the same two source locations. The expected result is no syntax, unresolved-name or type-compatibility errors. The file contains a verification-case declaration; compiling it does not execute a medical-device test.

This is a plain SysML project. It does not require a MEMO Tools locator or an Architect project. MEMO Tools can also compile a MEMO project with SysIDE, OpenSysML or SysML Toolkit; see [Choose a compiler](https://memoarchitect.com/memo-tools/start/compilers/). For optional methodology-rule validation, follow the separate [Tools documentation](https://memoarchitect.com/memo-tools/); for application setup, follow [Architect documentation](https://memoarchitect.com/memo-architect/).

## If the import does not resolve

| Diagnostic or symptom | Check |
| --- | --- |
| `memo` is unknown | Confirm the library `src` directory exists under `node_modules` and is included in the environment. |
| A standard name such as `String` or `Base::Anything` is unknown | Enable the environment's SysML and KerML standard libraries. |
| A tutorial type is unknown | Confirm the installed ontology is 0.24.0; remove old copied library definitions from the project. |
| A command asks for a MEMO project locator | That command belongs to the Tools workflow. Use the compiler check above, or complete the setup in the Tools docs. |
