# MEMO

**An open SysML v2 ontology for medical device engineering.**

[Documentation](https://memoarchitect.com/memo/) ·
[Getting started](https://memoarchitect.com/memo/getting-started/) ·
[Examples](https://memoarchitect.com/memo/examples/) ·
[npm](https://www.npmjs.com/package/@memoarchitect/ontology) ·
[Releases](https://github.com/memoarchitect/memo/releases) ·
[Community](https://memoarchitect.com/community/)

MEMO (Medical Engineering Modeling Ontology) defines the elements and relationships needed to describe a medical device in one model: its use, functions, architecture, requirements, risks, cybersecurity and verification. The model is SysML v2 text, kept in Git beside the design it describes.

SysML v2 provides parts, actions and requirements. MEMO adds what they mean for a medical device: a `Hazard`, a `RiskControlMeasure`, a `SoftwareModule` with a safety class, and typed relationships such as `Mitigates` and `RealizedBy`. Its rules then report what a model does not cover yet, such as a hazard without a severity or a function that nothing performs.

![The five architecture layers (operational, functional, logical, implementation, realization) and the disciplines that cut across them: requirements, safety and risk, cybersecurity, human factors, verification and validation](https://raw.githubusercontent.com/memoarchitect/memo/main/docs/assets/memo-architecture-assurance-v-model.png)

## Example

A temperature alarm: one function, the component responsible for it, its requirement, a hazard with its control, and the test.

```sysml
package temperature_alarm {
    private import memo::*;

    // What the device does, and the component responsible for it
    action evaluateTemperature : SystemFunction;
    part alarmChannel : LogicalComponent;
    allocate evaluateTemperature to alarmChannel;

    // What it is required to do
    requirement alarmAboveLimit : Requirement {
        doc /* When the measured temperature exceeds 38.0 °C, the alarm shall
               issue an audible alert within 2 seconds. */
    }
    satisfy alarmAboveLimit by evaluateTemperature;

    // What can go wrong, and what controls it
    item missedHighTemperature : Hazard;
    part independentAlarmCheck : RiskControlMeasure;
    connection : Mitigates connect independentAlarmCheck to missedHighTemperature;
    connection : ControlImplementedBy connect independentAlarmCheck to alarmChannel;

    // How it is verified
    verification highTemperatureAlarmTest : VerificationCase {
        subject verified : Base::Anything[*] = (evaluateTemperature, independentAlarmCheck);
        objective { verify alarmAboveLimit; }
    }
}
```

This is valid SysML v2, but it is not complete. `memo validate` names what is missing (excerpt):

```text
✖ [CR-MED-002] Hazard/missedHighTemperature: Hazard severity is required for risk estimation per ISO 14971.
✖ [CR-MED-030] VerificationCase/highTemperatureAlarmTest: Verification method (test, analysis, inspection, demonstration) required per IEC 62304.
⚠ [CR-MED-032] VerificationCase/highTemperatureAlarmTest: Verification results should be documented as evidence records.
```

The [temperature alarm tutorial](https://memoarchitect.com/memo/tutorials/first-model/) builds the complete model step by step.

## Get started

You need Node.js 26 or later. These commands create a project, add [MEMO Architect](https://github.com/memoarchitect/memo-architect) and an open-source SysML v2 compiler, check the model and open it in the browser:

```bash
npx @memoarchitect/architect init my-device
cd my-device
npm install --save-dev @memoarchitect/architect \
  https://github.com/Open-MBEE/sysml-toolkit/releases/download/v0.14.0/sysml-wasm-0.14.0.tgz
npx memo validate
npx memo dev
```

`init` warns that it found no compiler; the next command installs one. [Choose a compiler](https://memoarchitect.com/memo/how-to/install/compilers/) names the alternatives.

To use the ontology alone, in any SysML v2 environment, [install it](https://memoarchitect.com/memo/how-to/install/) from npm, from Sysand or from source:

```bash
npm install --save-exact @memoarchitect/ontology@2.0.1
```

## Documentation

| To | Read |
| --- | --- |
| Understand what MEMO is and why it exists | [Why MEMO](https://memoarchitect.com/memo/why/) · [What is MEMO](https://memoarchitect.com/memo/what/) |
| Build a first model | [Tutorials](https://memoarchitect.com/memo/tutorials/) |
| Find an element or a relationship | [Architecture layers](https://memoarchitect.com/memo/ontology/architecture/) · [Assurance disciplines](https://memoarchitect.com/memo/ontology/assurance/) |
| Study a finished model | [Examples](https://memoarchitect.com/memo/examples/) · [Case studies](https://memoarchitect.com/memo/case-studies/) |
| Look up a definition | [SysML reference](https://memoarchitect.com/memo/sysml-api/) |
| Move to a new version | [Release notes](https://memoarchitect.com/memo/release-notes/) · [What stays the same in 2.x](https://memoarchitect.com/memo/reference/stability/) |
| Change MEMO | [Contribute](https://memoarchitect.com/memo/contributing/) |

## Extensions

An extension adds vocabulary for one domain.

- [Clinical procedures](packages/extension-clinical/README.md): procedures, indications and instruments. `import memo::*` brings it in.
- [Anatomy](packages/extension-anatomy/README.md): human anatomy, as one package or one per body system. A model uses it only if it imports it.

See [Extensions](https://memoarchitect.com/memo/ontology/extensions/) in the documentation. The ontology itself is a set of packages too: [use only some of them, or extend one](https://memoarchitect.com/memo/architecture/packages/).

## What is in this repository

| Folder | Contents |
| --- | --- |
| [`src/`](src/) | All SysML source: `core`, `diagrams`, `documents`, `standards`, `architecture`, `assurance`, `clinical`, `anatomy` and `methodology` |
| [`packages/`](packages/) | One folder for each published package. It names the folder in `src/` that the package contains, its version and its dependencies |
| [`examples/`](examples/) | Small models, each showing one concept |
| [`templates/`](templates/) | The starting point of a new project, and of an extension |
| [`packages/tools/`](packages/tools/) | MEMO Tools: the `memo` command that compiles and validates a model |
| [`externals/`](externals/) | The SysML v2 Library for AADL, by others, unchanged |
| [`docs/`](docs/) | The source of the documentation site ([how to build it](PUBLISHING.md)) |

Related repositories:

- [memo-architect](https://github.com/memoarchitect/memo-architect): the application to edit, view and document a model.
- [memo-gpca-example](https://github.com/memoarchitect/memo-gpca-example): a complete model of an infusion pump.
- [memo-surgical-robotics-example](https://github.com/memoarchitect/memo-surgical-robotics-example): a complete model of a surgical robot and a robot cell.

## License

[MIT](LICENSE). Works by others that MEMO includes keep their own licenses: see [Attributions](https://memoarchitect.com/attributions.html).
