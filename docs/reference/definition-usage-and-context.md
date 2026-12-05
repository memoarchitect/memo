# Definition, usage, and context

The package containing a definition, the location of a project usage and the owner of that usage describe different aspects of a model. A reusable action can be defined in one package and used by scenarios in several other packages. Each scenario owns its own usage, while the definition remains in the original package.

| Axis | The question it answers | What settles it |
|---|---|---|
| **Library namespace** | Where is this reusable type declared? | The package the `def` is declared in |
| **Project context** | Which engineering perspective is this reasoning from? | The package the element is authored in |
| **Native containment** | Which structure or behavior owns this occurrence? | The `{ … }` body the usage sits in |

They are related. They are not identical, and nothing in SysML makes one imply
another. A component's type, authored location and containment can differ.
Its definition can belong to the operational package, its file to `architecture/logical/`, and its containing part to a subsystem.
All three facts can be correct.

## 1. Define a type, then use it in a model

Declare a definition when several usages need the same properties, interfaces or behavior. Declare a usage for a particular part, step or port in the system. A definition can be useful even when the project currently has only one usage, provided it describes a reusable type rather than an individual occurrence.

For relationships, the same distinction separates a reusable relationship definition from a connection between particular endpoints. See [Naming and native constructs](naming-and-native-constructs.md) for guidance on using native relationships and extending them.

Definitions live in two places, and both are legitimate:

| Where | What its definitions are |
|---|---|
| `src/` | the reusable medical-device library |
| `examples/` | project-specific types used by the example model |

In `ros-mobile-robot`, the project declares `item def LaserScan specializes RosMessage`. Topics carrying that message reuse the definition. The message format belongs to the robot project; its properties do not need to be added to the general MEMO library.

## 2. Classification follows the definition, not the usage's location

A usage takes its type from the definition it names. Moving a usage into another file or package does not change that type. For example, a usage of `OperativeAction` still describes operational work when it appears beside logical components in a project package.

The source location helps readers find related work. It does not replace the type declaration. Use the [layer guides](../ontology/architecture/index.md) to choose the definition that matches the modeled concept.

## 3. Select existing design elements into a view

Keep reusable definitions and design usages in the library or catalog packages that own them. Views select and present that content. A function shown in two views is still one function; it does not need a second declaration for the second diagram.

If a view needs to show more detail, select the relevant nested elements or add the missing detail to the catalog. See [Viewpoints](areas/viewpoints.md) for view definitions and selection.

## 4. A context-owned usage is identified by its owner chain

Two scenarios can each own a step named `evaluate` because the owner distinguishes them:

```sysml
action buttonPath      { action evaluate : EvaluateRequest; }
action touchscreenPath { action evaluate : EvaluateRequest; }
```

A reference to `buttonPath.evaluate` identifies the first step; `touchscreenPath.evaluate` identifies the second. Use the owner path when the short name alone would be ambiguous. Prefixes are not needed merely to distinguish names under different owners.

### A named relationship can also be referenced

A named flow or connection can be the subject of another model statement. The name identifies that relationship in its owning scope:

```sysml
flow exDose of Data from emit.p to recv.q;
allocate exDose to linkCanBus;
satisfy reqDoseAccuracy by exDose;
```

Here, allocation and satisfaction both refer to `exDose`. Keep its declaration in the package or behavior that owns it, and use a qualified reference when accessing it from another scope.

## 5. A repeated step is two usages of one definition

Each scenario owns its own step usage. Evidence about one path should identify the usage assessed. A test of the button path does not establish that the touchscreen path was tested merely because both steps share a definition.

```sysml
action def EvaluateRequest {
    in item request : Request;
    out item decision : Decision;
}

part controller : Controller {
    perform action buttonEvaluation      references buttonPath.evaluate;
    perform action touchscreenEvaluation references touchscreenPath.evaluate;
}
```

Both performances refer to the shared action definition. Each scenario step has its own owner and name.

### Give repeated performances distinct names

The two performances above both target a step called `evaluate`. Their local names, `buttonEvaluation` and `touchscreenEvaluation`, distinguish them within the controller. Keep these local names distinct while their `references` clauses identify the scenario steps being performed.

## 6. Give reusable actions a definition

An untyped action usage can describe a local step without a reusable definition. Use a definition when several scenarios need the same action contract.

A bare `action evaluate;` declares an action usage without naming a reusable action definition. It can describe a local step. Its name alone does not establish that it performs the same work as a similarly named step elsewhere.

When a second scenario needs that step, declare a shared definition and type both usages by it. Each scenario then retains its own occurrence, timing and evidence scope.

<a id="7-a-models-systems-are-defined-in-one-package"></a>

## 7. Where system definitions belong

A `System` is a product and a `SystemOfSystems` is the configuration of
products the model describes. Each system has a `part def`. The model's system definitions normally share one package. A constituent system used by a system of systems can keep its definition in its own package, so it can be released independently. Keep each definition with the package that owns it.

```sysml
package systems {
    private import memo::*;
    part def InfusionSystem specializes SystemOfSystems;
    part def Pump specializes System;
    part def Controller specializes System;
    part def HospitalNetwork specializes System {
        attribute :>> origin = SystemOriginKind::external;
    }
}
```

Only the definitions move there. Keep system usages, subsystems, logical components, inter-system connections and layer-specific work in the packages that describe them.
Those packages import `systems`:

```sysml
package logical_system {
    private import systems::*;

    part infusionSystem : InfusionSystem {
        part pump : Pump;
        part controller : Controller;
    }
}
```

A usage such as `part pump : System;` is valid SysML.
However, the model never defines that product.
The usage does not define a reusable system type. Declare the definition and type the usage by
it.

Three rules check this, as warnings a methodology can tailor:

| Rule | Checks |
|---|---|
| `CR-ONT-106` | system definitions share a package, except independently released constituent systems |
| `CR-ONT-107` | no usage is typed by `System` itself |
| `CR-ONT-108` | no usage is typed by `SystemOfSystems` itself |

<a id="8-what-this-does-not-change"></a>

## Reading declarations

A layer page explains its elements together and shows their relationships in context.
The generated API records each native SysML kind, parent type and declaration.
Use that API for direct and inherited feature contracts.

A declaration shape is a starting point. Supply the importing package,
resolvable names, applicable feature values and relationships before treating
it as a complete model. Prefer a concrete domain type; specialize an abstract
base only when an existing concrete type does not express the concept.

In declarations, `[0..1]` is optional, `[0..*]` allows zero or more, and `[1]`
is exactly one; omitted multiplicity defaults to one. Quantities use their
declared value type and unit. A name ending in `Ms` does not supply a unit.
A recorded budget, assessment or control remains a claim until supported by
the relevant analysis or verification evidence.

Relationship ends are shown in their declared direction. Endpoint type
compatibility is one part of legality; native language constraints and MEMO's
selected rules may impose further conditions. For the writing syntax, use
[Write a relationship](../modeling/relationships.md).

<a id="a-named-relationship-is-identified-the-same-way"></a>
<a id="write-the-named-perform-form--the-shorthand-does-not-compile"></a>
