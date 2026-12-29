# ROS mobile robot

A focused MEMO example that demonstrates **using the opt-in ROS 2 package**. The subject is
a ROS 2 mobile logistics robot; the point is the mechanism.

- `package.json` lists the MEMO packages the model uses. Run `npm install` to get them. The ROS 2 package is part of the ontology.
- `model/methodology/project.sysml` — the binding, and one import:
  `public import memo_middleware_ros::*;`. That import is how the project brings
  ROS 2 in. It publicly imports the messaging package it builds on, so the one
  import selects both.
- `model/systems/ros_mobile_robot/arch/logical/ros_mobile_robot.sysml` — the model.
- `model/systems/ros_mobile_robot/viewpoints/` — the diagram views.

## What it shows

1. **The added types are used exactly like base types.** `RosNode` specializes
   `SoftwareComponent`, so it inherits period, WCET, priority, safety class and
   fault containment, and every base rule still applies to it. The three nodes
   set `runtimeKind` individually — two composed into one container process,
   the safety monitor in its own — because that is a design decision the
   package's type must not make for the modeller.
2. **Publish and subscribe use native SysML.** A ROS message is an item
   definition, a named topic is its item usage, nodes own `out` publisher and
   `in` subscriber ports, and native interfaces/flows connect those ports. The
   package declares no publish/subscribe relation.
3. **Deployment reuses the base relations unchanged.** `PackagedIn`,
   `DeployedOn` and `RunsOn` carry the whole chain from source
   module to container image to compute unit to ROS runtime, with no
   ROS-specific relation anywhere in it. That is the evidence the base is
   factored correctly.
4. **QoS is a typed profile, not a property bag.** Publisher ports carry an
   offered `RosQosProfile` and subscriber ports a requested one, so the incompatibility
   that silently delivers nothing at runtime is two adjacent values in the
   model. This is why the `PropertySet` stub was deleted rather than made real.
5. **Services and actions are different native interface contracts.** A service
   has one request and one correlated response. An action has goal,
   acceptance, feedback, cancellation, result, and status features plus a
   native execution-state family.

## Read in Architect

Open **Books → ROS mobile robot overview**. Use **Tiles** to find a viewpoint and **Book** to read its sections.
