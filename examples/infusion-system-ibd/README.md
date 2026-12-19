# Infusion system internal block diagram

A dense internal block diagram for trying out IBD editing and routing: many
nested blocks, boundary ports and typed interfaces. An infusion system holds a
pumping module (drug reservoir, pump motor, gearbox, plunger drive), two
delivery manifolds that split the flow into four channel outlets, and the
control electronics (pump controller, backup battery, power distribution,
occlusion controller, pressure sensors). The clinician's controls sit outside
it, and every outlet delivers to the patient line. The control, power, sensing
and clamp wiring is laid so that routing has crossings to resolve.

The model is illustrative: it is not a description of any real device.

Open it with:

```bash
memo-architect --example infusion-system-ibd
```

and open **Infusion system interconnection**.

In the diagram:

- Drag a part by its title to move it; its inner parts, ports and connectors
  move with it. A part dropped on another lands beside it.
- Drag a port to slide it along its part's walls and round the corners. Dragged
  onto or past another port, it takes the nearest free place.
- Connectors reroute with right-angled (Manhattan) routes whenever a part or
  port moves, and keep clear of the parts and ports they do not connect.

## Read in Architect

Open **Books → Infusion System Interconnection**. Use **Tiles** to find a viewpoint and **Book** to read its sections.
