---
title: "Print the parts"
description: "Print settings and orientation for the base, lid, arm and pendulum, including the coin-insert pause."
---
Practical notes for printing the mechanical parts. STL files live in
[`../model/meshes/`](https://github.com/ferrolho/rotary-inverted-pendulum/blob/main/model/meshes); the OnShape source is linked from
[`BOM.md`](/rotary-inverted-pendulum/build/bom/).

## Settings

PLA or PETG, 0.4 mm nozzle, 0.2 mm layer (Bambu Studio defaults). Use
'Tree' supports for the enclosure (base, lid) and the arm.

## Pendulum link — pause printing to insert the coin

For the Rig 3 replacement, use the [6.30 mm magnet-bore STL](https://github.com/adityasudhakar/rotary-inverted-pendulum/blob/main/model/pendulum/pendulum-mag-bore-6.3.stl).
Its [OpenSCAD source](https://github.com/adityasudhakar/rotary-inverted-pendulum/blob/main/model/pendulum/pendulum-mag-bore-6.3.scad)
imports the original pendulum mesh, which requires Git LFS when regenerating the
STL. In Cura Preview, verify the pause occurs while the coin pocket is open,
just before the first layer that roofs over it. The pause is in the sliced
G-code.


The pendulum link has a slot sized for a UK 2-pence coin (7.12 g) as the
tip mass. Configure your slicer to **pause on layer 21** — drop the coin
into the slot, then resume. The next layers seal it in.

If you skip the pause, the link prints with an empty void where the coin
should be: its mass and inertia then disagree with what
[`model/model.urdf`](https://github.com/ferrolho/rotary-inverted-pendulum/blob/main/model/model.urdf) says, and the policy will not
transfer from sim.

## Soldering note

Cut your hookup wires slightly longer than you think you'll need. Excess
length is trivial to manage; a wire that's a few millimetres too short
turns the next solder joint into a fight.
