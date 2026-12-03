# Build, train, and deploy plan

Started: 2026-10-21

## Goal

Assemble the newly arrived parts into a working rotary inverted pendulum,
measure this specific rig, train and fine-tune its own RL policy, distill the
policy for the Arduino Nano, and validate safe standalone swing-up and balance.

This checklist supplements the documentation in `website/src/content/docs/`.
The build guides and the canonical RL pipeline remain the source of truth.

## Current state

- [x] Initial parts have arrived and were photographed for inventory.
- [x] Repository is available locally.
- [x] Reference firmware and Ferrolho's trained policy headers are present.
- [x] Missing AS5600 magnet identified; multiple magnets have now been tested.
- [x] USB power-only cable identified; Micro-USB data/sync cable ordered.
- [x] Micro-USB data/sync cable arrived and confirmed working (Nano detected
  at `/dev/cu.usbserial-1420`).
- [x] **AS5600 functional sensing passed with a separately purchased
  diametrically magnetised disc (2026-11-16).** The supplied disc was axial,
  not diametric, and was the root cause of the misleading alignment-sensitive
  results. The replacement disc produces the expected smooth angle change when
  rotated face-on over the chip. It has now been inserted into the pendulum,
  the encoder has been installed in the arm/housing, and the assembled geometry
  continues to track rotation.
- [x] Replacement AS5600 board obtained and A/B tested. It behaved similarly to
  the original because both were being tested with axial magnets; neither board
  was shown to be the root cause.
- [x] **AS5600 supply moved from 5 V to 3.3 V (2026-11-09).** R1's state on
  these HW-993 boards remains unverified, so keep using the Uno's 3V3 pin unless
  the module is checked and deliberately configured for 5 V. The earlier 3.3 V
  "too weak" result was obtained with the axial magnet and is superseded by the
  successful diametric-magnet test. Magnitude is AGC-regulated and must not be
  treated as a standalone field-strength measurement.
- [x] **Separately purchased diametric magnet received and verified.** It
  produces strong centred detection and a smooth `0-4095` sweep when spun
  face-on, as required by the AS5600 and the Ferrolho design.
- [ ] **Pendulum CAD: consider widening the magnet pocket and adding a magnet
  push-out hole if the current installed fit needs revision.**
  Measured from the real `pendulum.stl` (the copy in a fresh clone is a Git
  LFS pointer; the real file must be pulled): the shaft is 8.1 mm OD with a
  magnet pocket of only about 4.1 mm diameter x ~1.5 mm deep at the free end,
  so the 6.35 x 3.18 mm replacement discs do not fit. A 2.5 mm axial bore
  already runs most of the shaft, closed by a ~0.5 mm wall behind the pocket
  and a ~1 mm cap at the far hub face. Proposed change: pocket about
  6.45-6.5 mm diameter x ~3.3 mm deep (about 0.8 mm wall remains, and the
  deeper pocket breaks into the bore), plus a 2.5 mm hole through the far
  cap so a ~2 mm rod can push the magnet out. Edit in Onshape, then re-export
  the STL/URDF and re-run sysid (the replacement magnet is about 3 g against a
  pendulum under 50 g). As of 2026-11-16, a working diametric magnet has been
  inserted successfully, so this modification is no longer an encoder bring-up
  blocker.
- [x] **TMC2209 survived and passes the guarded motor test.** The earlier
  VS-to-GND "short" diagnosis was caused by reversed 12 V polarity, not an
  internal driver short. After correcting the polarity, VS-to-GND measured
  open unpowered, the board accepted 5 V + 12 V, Vref adjusted normally, and
  `TestMotor` turned the motor successfully from the interim Uno.
- [ ] Mechanical assembly complete.
- [ ] Electronics wired and inspected.
- [x] This rig has its own pendulum system-identification file locally:
  `policy/sysid_params_rig3.json` (2026-11-16). It still needs to be reviewed
  and committed with the accompanying local sysid-wizard fixes.
- [ ] This rig has its own trained, fine-tuned, and distilled policy.
- [ ] Standalone deployment passes the on-device balance gate.
- [x] Encoder verified through a full manual turn after magnet retention fix
  (2026-11-25): reported 359.74 degrees for one physical 360-degree turn.
- [ ] The current sim-trained policy has not yet demonstrated a repeatable
  real-rig upright catch. Several 20-second trials showed substantial repeated
  pendulum rotation, but no stable balance; connector looseness caused jitter
  until the motor leads were reseated.
- [x] Simulator pendulum hinge direction corrected and validated against three
  real runs (2026-11-25): changing the MuJoCo pendulum hinge axis from +X to
  -X changed the measured-motor replay from opposite-signed to same-direction
  motion. Across the first 3 s of the three runs, correlation is 0.92-0.93 and
  angle RMSE is about 3-4 degrees; motor-path RMSE remains below 0.0033 rad.
  This is a coordinate/model correction, not yet a policy balance result.

## Safety rules

- Work with motor power disconnected while assembling or changing wiring.
- Set and verify the driver's current limit before commanding the motor.
- Clamp or weight the base so swing-up cannot move the whole rig.
- Route wires outside the arm's full travel and preserve the software hard-stop
  clearance.
- For every first motion test, keep clear of the arm, keep the power switch in
  reach, and be ready to cut motor power immediately.
- Do not leave the autonomous rig running unattended.
- Stop on grinding, skipped steps, excessive vibration, hot electronics, hot
  motor, erratic encoder readings, or unexpected travel.

## Phase 1 — inventory and mechanical assembly

- [x] Check the photographed parts against the bill of materials.
- [x] Confirm a suitable supply: 12 V DC, 3 A, centre-positive.
- [x] Confirm the recommended TMC2209 V2.0 stepper driver is present.
  Actual board is labelled V985; only DIR, GND and EN are silk-screened.
- [x] Confirm the Arduino Nano, AS5600 board, motor heatsink, 608 bearing,
  printed arm/pendulum subassembly and decoupling capacitors are present.
- [x] 12 V barrel-jack cable cut and stripped. **Correct, meter-confirmed
  polarity: white wire = +12 V; black wire = GND.** This counterintuitive
  colour reversal is intentional on this cable. An earlier note stated the
  exact opposite and was incorrect. Never infer this cable's polarity from
  wire colour: with the cable isolated, red probe on white and black probe on
  black must read approximately +12 V before it is connected to the rig.
- [ ] Obtain or locate the rocker switch, 40 × 60 mm protoboard, female 2.54 mm
  headers, hookup wire, printed base, lid and encoder boss.
- [x] Replace the physically oversized 22 µF 400 V electrolytic with a compact
  22 µF, 25–50 V part suitable for the protoboard.
- [x] Confirm the ceramic capacitors are marked `104` (100 nF).
- [ ] Confirm the printed pendulum contains the 2p coin specified by the model.
- [x] Record the actual stepper driver: TMC2209 V2.0 (board label V985).
- [x] Confirm the stepper is a short-body NEMA17. Label reads 42BL233.0-21A
  (non-standard naming); confirmed as a stepper by strong detent torque
  (notchy shaft). 6-pin connector; coil pairs identified by multimeter:
  pins 1+4 and 3+6; centre taps on pins 2 and 5 (left unconnected for
  bipolar drive).
- [x] Record 1/32 as the intended microstepping and make the TMC2209
  MS1/MS2 wiring and every firmware `MICROSTEPS` value agree.
- [ ] Photograph the parts and wiring labels before assembly.
- [ ] Mount the NEMA17 motor and motor plate.
- [ ] Finish the mechanical assembly and inspect retention/alignment of the
  installed AS5600 and diametric magnet.
- [x] Insert the diametric magnet into the pendulum and mount the AS5600 in the
  arm/housing. The installed pair continues to report rotation correctly.
- [ ] Fit the arm to the motor shaft and establish a repeatable mechanical zero.
- [ ] Fit the pendulum bearing/shaft with minimal play and friction.
- [ ] Route the encoder wires so they remain slack throughout arm travel.
- [ ] Secure the enclosure and clamp or weight the base.
- [ ] Hold the motor securely and confirm the pendulum coasts for many
  oscillations without rubbing, sticking or obvious bearing wobble.
- [ ] Confirm the arm is tight on the motor shaft with no rotational slip.

The upstream assembly page still has unresolved details. Before tightening or
gluing anything, verify and record here or in that page:

- [ ] NEMA17 and motor-plate fastener sizes and orientation.
- [ ] AS5600 mounting method, magnet retention, and measured air gap.
- [ ] Arm-to-shaft coupling and zeroing method.
- [ ] Pendulum bearing, shaft retention, fit, and free play.
- [ ] Final cable route across the full travel range.
- [ ] Create an unobstructed approximately 270-degree swept volume centred on
  motor zero for autonomous swing-up. The clamped rig has proved smooth travel
  through ±90 degrees (180 degrees total), but the policy's ±132-degree hard
  limit and intended ±135-degree physical stops need about 264–270 degrees of
  arm, pendulum, and wire clearance.

### Clamp-mounted pedestal (2026-11-23)

- [x] Created and geometrically checked a column-only motor pedestal, adapted
  from the upstream motor plate's corner-holder layout. Files and printing
  notes: [model/pedestal/README.md](model/pedestal/README.md).
- Motor body specified as 42 × 42 mm; socket inner flats are 42.2 mm apart,
  matching upstream. Nominal clearance is 0.1 mm per side, so snug retention
  needs a physical fit test; there is no positive snap latch.
- Motor underside sits 55 mm above the column bottom; corner grips add 9 mm
  (64 mm total). Column is 46 × 46 mm, with rounded corners and no base flange,
  for direct clamping. Upstream grips rise 10 mm above their motor seat.
- Full print: [pedestal STL](model/pedestal/STL/pendulum_pedestal_55mm.stl).
  First print: [fit-test STL](model/pedestal/STL/motor_fit_test.stl).
  Editable STEP, parametric source, previews and verification results accompany
  the STLs. Both meshes are watertight single bodies; the 55 mm seat and
  42.2 mm socket were checked against the saved geometry.
- [ ] Print the fit test and verify the motor seats without rocking or rotating.
- [ ] Print the pedestal, clamp it securely, and verify retention and complete
  arm/pendulum/wire clearance through the required approximately 270° sweep.
  The clearance blocker remains open until this physical check passes.

Mechanical gate:

- [ ] Arm moves freely by hand without binding or pulling wires.
- [ ] Pendulum hangs straight down repeatably.
- [ ] Pendulum released from horizontal swings freely for many oscillations.

## Phase 2 — electronics and first power-on

Electronics bring-up:

- [ ] Transfer the proven interim Uno wiring to the final Nano/protoboard.
  Driver, motor, power and the now-working AS5600 have been exercised from the
  Uno, but the final electronics assembly is not complete.
- [ ] Leave the AS5600 mechanically adjustable even after wiring it.
- [ ] Verify supply polarity with a meter immediately before connection, then
  verify driver orientation, common ground, motor coil pairs,
  STEP/DIR/ENABLE pins, and AS5600 voltage requirements with power off. On this
  specific cut cable, **white is +12 V and black is GND**; the colours must not
  be treated as a general convention.
- [x] Wire the driver's microstep pins for the selected 1/32 setting and make
  every firmware `MICROSTEPS` value match.
- [x] Set driver current limit before connecting motor power:
  - TMC2209 reference: about 0.9 V Vref / 0.64 A RMS.
  - DRV8825 reference: about 0.45 V Vref / 0.9 A peak.
- [x] Identify the Nano port with `arduino-cli board list`: `/dev/cu.usbserial-1420`.
- [x] Micro-USB data cable arrived and Nano detected successfully.
- [ ] Flash and pass `TestHeartbeat`.
- [x] Flash and pass a guarded `TestMotor` motion check from the interim Uno at
  1/32 microstepping and 0.91 V Vref. The motor turned under 12 V and was
  stopped with the motor-power switch. A later mounted ±5-degree test initially
  twitched because the motor's 1+4 phase was open at a loose connection; after
  reseating the leads, two repeat tests moved smoothly and consistently. Two
  later guarded acceleration-mode sweeps through `0 -> +90 -> 0 -> -90 -> 0`
  also ran smoothly, reached every target, and returned to centre. The driver
  was disengaged after each run.
- [ ] Flash and pass `TestSerial`; target roughly 2.5 ms round-trip latency.
- [x] Compile all firmware sketches so missing libraries or toolchain problems
  are solved before final assembly. `TestMotor` compiled and flashed
  successfully to an Arduino Uno (used as stand-in; same ATmega328P).
  AccelStepper and FastAccelStepper libraries confirmed installed.

Encoder work:

- [x] Pass the AS5600 functional rotation gate using the direct-register logger
  and live angle/strength plot. The separately purchased diametric magnet tracks
  rotation as expected both on the bench and after installation.
- [x] Install the AS5600 and diametric magnet in the arm/housing and pendulum.
  Final adhesive/retention and cable routing should still be inspected before
  autonomous motion.
- [ ] Boot-check `LowLevelServer` and `RLControl`; both intentionally wait for
  valid magnet detection during startup.

Rig record:

- Rig name: `________________`
- Arduino Nano port: `/dev/cu.usbserial-1420`
- Arduino Uno port (interim): `/dev/cu.usbmodem14701`
- Driver: TMC2209 V985 (survived the brief reverse-polarity connections;
  unpowered VS-to-GND reads open and guarded `TestMotor` motion passed)
- Motor: 42BL233.0-21A, 6-pin unipolar, coils on pins 1+4 and 3+6. Current TMC
  mapping: B2->1, B1->4, A2->3, A1->6; centre taps 2+5 unused. Whole-coil A/B
  swaps are electrically valid, but the two endpoints of each coil must remain
  on the same driver phase.
- Microsteps: 1/32 (MS1=HIGH, MS2=LOW)
- Vref/current setting: **0.91 V** (target about 0.9 V / 0.64 A RMS). The
  trimpot was not damaged: it had been resting against its clockwise end stop,
  which is the minimum-Vref end on this carrier; anticlockwise raises Vref.
- 12 V supply: KDT-1230, 12 V 3 A; barrel jack cut; **meter-confirmed
  white=+12 V, black=GND**. This intentional, nonstandard colour assignment is
  the reverse of the original incorrect project note.
- AS5600 air gap and mounting notes: earlier axial-magnet tests appeared highly
  sensitive to centering and gap because the wrong field geometry was being
  presented to the sensor. Header pins were removed and reoriented to clear the
  chip side. With the diametric disc centred face-on, rotation now tracks as
  expected; the magnet and board are installed in the pendulum and arm housing.
- AS5600 status: original and replacement HW-993/AS5600 boards communicate.
  The supplied magnet was proven axial. A separately purchased diametric disc
  resolves the functional-motion problem and works after installation.
- AS5600 supply: **3.3 V from the Uno's 3V3 pin** (since 2026-11-09; was 5 V).
  The Uno's internal I2C pull-ups were disabled in the diagnostic sketch so
  SDA/SCL are pulled up only by the module to 3.3 V. R1 state unverified.

### AS5600 troubleshooting record (through 2026-11-16)

The encoder hardware blocker is resolved. The tests below preserve the path to
the root cause and supersede the earlier assumptions that the original encoder
board was damaged or that the supplied magnet merely needed closer alignment.

- Wiring used for the tests: AS5600 at I2C address `0x36`, VCC/GND connected to
  the Uno, SDA=A4, SCL=A5, and OUT/GPO unused. DIR only selects the sign of the
  reported rotation; it may be tied to GND for a defined direction or left
  disconnected for these tests if its loose lead is insulated. The old encoder
  was disconnected during replacement-board tests, so there was no duplicate
  I2C address. The replacement board's headers were soldered.
- Both the original and replacement encoder boards communicate successfully.
  Several magnets/configurations were tried, including moving the installed
  magnet closer to the chip and testing it by hand outside the holder.
- Sensing through the back of the PCB was weak (roughly 720-1213 magnitude), so
  testing moved to the chip side. On the chip side, small changes in X/Y
  centering or gap could change magnitude from almost zero/no detection to
  roughly 2450/healthy detection. This sensitivity persisted in a fixture with
  no nearby metal jaws, so metal interference was considered but not proven as
  the primary cause.
- Some fixed alignments were excellent: repeated samples held near magnitude
  2086-2088, and a replacement-board configuration held near 2020-2025 with
  raw angle 455. Another static run held magnitude 1937-1944 and raw angle 407.
  Other fixed positions were repeatably weak, including magnitudes around
  245-249, 679-682 and 1380-1385. This shows that the I2C link can be stable,
  but it does not establish correct angular sensing.
- One fixtured test retained healthy detection throughout (magnitude roughly
  1828-2143) while the pendulum was physically rotated 180 degrees. The live
  analysis initially identified only about 106 counts (9.3 degrees) between
  selected samples, but the operator confirmed the physical motion was 180
  degrees and challenged that interpretation. Because the capture window or
  sample selection may have been wrong, this is an unresolved mismatch, not a
  trustworthy measurement. A correct endpoint test should show about 2048 of
  4096 counts. Earlier hand-held tests that swept large raw-angle ranges were
  also confounded by changing gap and lateral alignment.
- Static fixture settling also shifted one plateau from raw 455/magnitude 2025
  to raw 407/magnitude 1938 (about 48 counts or 4.2 degrees) without an intended
  rotation. Loose wiring alone is not a sufficient explanation because long
  static runs were otherwise rock solid, but mechanical alignment/relative
  motion remains a possible contributor.
- Conclusion at this stage (superseded on 2026-11-16): the system could produce
  valid-looking AS5600 readings, but the output was too alignment-sensitive and
  inconsistent with known motion to support feedback control. The later
  controlled pole-orientation tests proved the magnetization fault.

#### 2026-11-09 independent re-test (Uno, motor driver disabled)

An ad-hoc direct-register logger (reads raw angle, magnitude, AGC and status at
`0x36`; kept outside the repo) was flashed to the Uno so the earlier library and
sketch results could be checked independently. Findings:

- **Magnitude is not a strength gauge; AGC is.** Magnitude stays near ~2100
  whenever the chip has enough signal, because the AGC regulates it (hand-held
  close to the chip: AGC 32-40 with magnitude ~2100; in the rig: AGC pinned at
  255 with magnitude ~2070). The 5 V rig readings therefore sat at the
  weakest-field limit, and the earlier "healthy magnitude" labels in this
  record are superseded. Aim for AGC roughly mid-range (about 128 at 5 V; the
  range is 0-128 at 3.3 V, so roughly 40-90 there) with only the
  magnet-detected flag set.
- **5 V static baseline:** raw 424-425, magnitude 2067-2073, AGC 255, status
  `0x67`, 338 samples, 0 I2C errors. The status byte has bits set outside the
  datasheet's bits 5:3 and registers 0x10-0x19 read non-zero; config registers
  0x00-0x0A are all zero. This may indicate a clone or stressed part; not proven.
- **5 V guided rotation test** (audio-cued, assuming the cued motion was
  performed): raw-angle range over a 180-degree turn was only 5.1 degrees, over
  the return turn 7.5 degrees, and over one full slow revolution 11.7 degrees,
  while magnitude (1811-2147) and AGC (207-255) wobbled. Something moved, but
  the angle did not follow. A correct result is about 180 degrees and 360 degrees.
- **Hand-spinning the magnet** (two attempts) was inconclusive: it was in range
  only ~2 s in the first and never in the second. The apparent full 0-4095
  sweeps occurred while magnitude was 2-7 (no magnet in range), i.e. noise.
- **3.3 V test:** AS5600 VCC moved to the Uno 3V3 pin, internal pull-ups off.
  I2C works with 0 errors. AGC sits at its 3.3 V maximum (128) with the
  "too weak" flag set; raw angle wanders widely (e.g. 1054-3527 in an 8 s
  nominally static capture) and magnitude is 241-1710. A 60 s audio gap-meter
  run (spoken weak/good/strong + AGC) reported "weak" for most of the run
  (about 85% of readings), with only two brief "good" readings (once at AGC 59).
- **Interpretation (hypotheses, not confirmed):** (1) the included magnet is
  too small/weak for the gap and/or not diametric; an axial magnet gives a weak
  differential signal when centred and an angle that follows lateral position
  rather than rotation, which matches the alignment sensitivity seen; (2)
  running a 3.3 V-wired module at 5 V with R1 closed may have inflated the 5 V
  readings and could have stressed the chip. A closed-R1 continuity check
  (power off) has not been done. Both boards come from the same listing, which
  would explain why swapping boards and magnets changed nothing.
- **Pendulum geometry** (from the real `pendulum.stl`; see Current state): the
  existing magnet pocket is about 4.1 mm x ~1.5 mm, consistent with a small
  ~4 mm disc and a weak field at the chip.

#### 2026-11-16 root cause and successful diametric-magnet test

The supplied disc magnet was **axially magnetised**: its north and south poles
were on its two flat faces. That is the wrong geometry for the AS5600's normal
on-axis rotary use. When held face-on and spun about its centre, an ideal axial
disc presents a rotationally symmetric field, so the sensor has no useful
changing direction to measure. Small offsets instead made the reported angle
follow lateral position and tilt, explaining the earlier apparent extreme
sensitivity to centering.

The axial diagnosis was confirmed by holding the disc **edge-on** above the
chip with one flat pole face against the tweezers, then flipping it so the
opposite flat pole face was against the tweezers while keeping the disc
edge-on. In that special orientation the field direction at the chip reverses,
so both strong detection and an approximately 180-degree angle change are
expected. This is a pole-identification test, not a usable pendulum mounting:

![Supplied axial magnet held edge-on over the HW-993 sensor, first pole orientation](assets/encoder-tests/axial-magnet-edge-on-face-a.jpg)

![Supplied axial magnet held edge-on after flipping to the opposite flat pole face](assets/encoder-tests/axial-magnet-edge-on-face-b.jpg)

- Supplied magnet endpoint test: raw angle about `1060 -> 3108`, exactly `2048`
  counts / 180 degrees.
- Two other discs showed the same axial behaviour: about `1028 -> 3108` and
  `3080 -> 1075`; their small endpoint errors are consistent with hand-held
  placement. All of the previously tried discs were therefore axial.
- In the useful edge-on moments, regulated magnitude was roughly `2040-2149`.
  When the magnet was lost, magnitude collapsed to roughly `3-7` and the angle
  became noise. Angle values captured in that state are invalid.

A separately purchased **diametrically magnetised** disc (called "radial" in
some purchase/conversation notes) was then tested in the geometry required by
the AS5600: flat face toward the chip, axes centred, rotating about the disc's
central axis. It produced the expected smooth angle sweep and stable detection,
matching the Ferrolho repository's design assumptions. A live two-panel plot of
angle in degrees and magnetic magnitude made the result directly visible.

The working diametric magnet has now been inserted into the printed pendulum
and the HW-993 encoder has been inserted into the arm/housing. Rotation still
tracks correctly in the assembled geometry. The physical pendulum angle at
which the encoder happens to report raw zero is not important: the upright
reference must be established by software tare/offset calibration. Do not try
to achieve raw zero by mechanically rotating the pressed-in magnet.

Encoder acceptance gate before sysid or policy work:

- [x] With board and magnet axes rigidly fixed, magnet detection remains healthy
  over the pendulum's complete revolution (detected, neither weak nor strong).
- [x] A controlled 180-degree rotation changes raw angle by approximately 2048
  counts, and a full revolution smoothly traverses/wraps the 0-4095 range.
- [x] Multiple forward/reverse sweeps are repeatable, without dropouts, large
  discontinuities or dependence on tiny unavoidable mounting shifts.
- [x] Repeat the endpoint/full-sweep test with the minimal direct-register
  diagnostic stream and live angle/strength plot. The diametric disc passed.
- [ ] Power-off continuity check across R1 on each AS5600 board; remove R1 only
  if the module must run from 5 V (the final Nano build), otherwise keep it on
  3.3 V.
- [x] Confirm the replacement magnet is diametric: centred face-on signal and a
  smooth `0-4095` sweep when spun in place. Verify again after installation in
  the real pendulum and arm housing.
- [ ] Retain the proposed pendulum CAD push-out-hole improvement for easier
  future magnet removal. A working diametric magnet currently fits and is
  installed, so this is no longer a functional blocker.
- [x] The direct-register result passed with the diametric magnet; the proposed
  optical-encoder fallback is not currently needed.

Electrical gate:

- [ ] All four test sketches pass independently.
- [ ] Motor and driver remain warm, not too hot to touch.
- [ ] No buzzing, grinding, skipped steps, encoder jumps, or cable interference.

## Phase 3 — identify this rig

- [ ] Set up the Python environment from `policy/` with `uv`.
- [ ] Run software-only smoke tests and prepare the sysid command now that the
  encoder dependency is cleared.
- [x] **Encoder dependency cleared:** the AS5600 and separately purchased
  diametric magnet passed bench and installed functional-motion tests.
- [x] Flash `firmware/LowLevelServer` to the interim Uno using the selected
  1/32 microstep setting.
- [x] Run the guided pendulum system-identification workflow:

  ```bash
  cd policy
  uv run python sysid_wizard.py --out-json sysid_params_<rig>.json
  ```

- [x] Complete the hanging tare and three clean free-swing recordings. The
  motor sweep was deliberately skipped in that capture, then performed twice
  as a separate guarded ±90-degree validation.
- [x] Inspect the corrected `freeswing_compare.png` and both `motor_sweep.png`
  plots rather than accepting the fitted numbers blindly. The first validation
  plot exposed local plotter-state/timestamp issues; after correcting those
  locally, measured and simulated periods were 515 ms and 500 ms (-3.0%).
- [ ] Commit the resulting `sysid_params_<rig>.json`; keep raw recordings locally.

Sysid gate:

- [x] Real and simulated free-swing periods agree closely; the corrected plot
  differs by 3.0%. Late decay differences remain near the sensor/stiction floor.
- [x] CAD-predicted and measured inertia differ by no more than the documented
  10% warning threshold, or the discrepancy has been explained.
- [x] Motor sweep reaches its ±90-degree targets without skipped steps; two
  guarded runs were smooth and returned to centre.
- [ ] Before deploying any swing-up policy, provide approximately 270 degrees
  of clear swept space around the zeroed arm. If the rig cannot provide that
  travel, reduce the firmware/simulation limits and retrain the policy rather
  than deploying against the current ±132-degree hard limit.

## Phase 4 — train the SAC teacher in simulation

Keep the canonical production settings together: 50 Hz, velocity mode,
±3.5 rad/s, four observation frames, four-tap action smoothing, mirror
augmentation, and observation-staleness randomization over 2–20 ms.

- [ ] While waiting for the magnet, verify the simulation environment and run a
  short smoke training/evaluation if desired.
- [ ] Postpone the full curriculum until sysid produces this rig's parameter
  file; training now against another rig's defaults would need to be repeated.
- [ ] Start the three-stage curriculum using this rig's sysid parameters and a
  descriptive run name:

  ```bash
  cd policy
  PARAMS_PATH=sysid_params_<rig>.json \
    uv run bash curriculum_train.sh <rig>_v1
  ```

- [ ] Confirm the printed run header shows the canonical settings before waiting
  for training to finish.
- [ ] Preserve `runs/<rig>_v1_stage3/best_model.zip` and its `config.json`.
- [ ] Run the documented symmetry and observation-sensitivity checks.
- [ ] If the teacher is brittle, retrain with a different seed before spending
  time on real-rig fine-tuning.

Simulation gate:

- [ ] The stage-3 `best_model.zip` reliably swings up and balances in randomized
  simulation.
- [ ] Clean-observation sensitivity does not collapse.
- [ ] Policy self-starts and does not show a severe one-direction bias.

## Phase 5 — fine-tune and test on the real rig

- [ ] Reconfirm the base is secured, travel is clear, and motor power can be cut
  immediately.
- [ ] Flash `firmware/LowLevelServer`.
- [ ] Run an initial 50-episode async fine-tune from the simulation teacher:

  ```bash
  cd policy
  uv run python finetune_async.py \
    --policy runs/<rig>_v1_stage3/best_model.zip \
    --port <PORT> \
    --episodes 50 \
    --run-name <rig>_async_v1
  ```

- [ ] Listen through the first episodes and stop immediately on grinding or
  skipped steps.
- [ ] Test `best_model.zip`, never `last.zip`, in a 30-second tethered run:

  ```bash
  uv run python run_policy.py \
    --policy runs/<rig>_async_v1/best_model.zip \
    --port <PORT> \
    --duration-s 30 \
    --log recordings/<rig>_ft.npz
  ```

- [ ] If balanced fraction is 0.4–0.85 and still improving, add 30-episode
  blocks while resuming `replay_buffer.pkl`.
- [ ] If below 0.4, stop and diagnose sysid, transport delay, and sim-to-real
  mismatch before spending more rig time.

Real-rig teacher gate:

- [ ] Balanced fraction is at least 0.85 with verdict `BALANCED`.
- [ ] No uncontrolled revolutions, repeated hard-limit trips, or severe arm lean.
- [ ] The observation-sensitivity gate still passes after fine-tuning.

## Phase 6 — distill for the Nano

- [ ] Run behaviour cloning plus device-transport DAgger:

  ```bash
  cd policy
  uv run bash distill_student.sh <rig>_async_v1
  ```

- [ ] Compare the student's device-transport simulation gate with its teacher;
  judge it relatively, as documented, rather than using an arbitrary cutoff.
- [ ] Run both firmware-model ON and OFF sensitivity checks on `student.pt`.
- [ ] Optionally test the student tethered for gross behavioural errors.

Distillation gate:

- [ ] The H=16 student fits the Nano's 20 ms control tick.
- [ ] DAgger student approximately matches or beats its teacher's device gate.
- [ ] Clean-observation sensitivity does not collapse.

## Phase 7 — export, flash, and let it balance

- [ ] Export to the development header first; do not overwrite a known champion:

  ```bash
  cd policy
  uv run python export_weights.py \
    --student runs/<rig>_async_v1/distill_h16_dagger_dev/student.pt \
    --header ../firmware/RLControl/policy_weights_dev.h \
    --source-name <rig>_async_v1/distill_h16_dagger_dev
  ```

- [ ] Compile and upload `firmware/RLControl`, explicitly selecting
  `policy_weights_dev.h`.
- [ ] Hold the pendulum motionless and hanging during the one-second boot tare.
- [ ] Perform a short guarded run with a hand on the power switch.
- [ ] Capture and score 60 seconds of standalone telemetry:

  ```bash
  cd policy
  uv run python analyze_onboard.py \
    --port <PORT> \
    --duration-s 60 \
    --log recordings/onboard_<rig>_v1.npz
  ```

- [ ] Confirm the measured loop rate is approximately 50 Hz and the measured
  sample-to-command latency lies within the training distribution.
- [ ] Only after a clean short run, increase the duration and test recovery from
  small, controlled disturbances.
- [ ] When validated, export to a named per-rig header and commit it together
  with its provenance and headline metrics.

Standalone acceptance gate:

- [ ] Verdict is `BALANCED`, with no drops or hard-limit trips during the agreed
  acceptance duration.
- [ ] Loop frequency, latency, action level, pendulum deviation, arm sway, and
  arm lean are recorded.
- [ ] Motor, driver, wiring, and mount remain mechanically and thermally sound.

## Run log

Add one row after each meaningful attempt so failed experiments remain useful.

| Date | Phase/run | Hardware/config | Result | Decision/next step |
| --- | --- | --- | --- | --- |
| 2026-10-21 | Planning | Parts arrived | Build not started | Inventory and assemble |
| 2026-10-21 | Inventory | TMC2209; 12 V/3 A supply; partial mechanical assembly | AS5600 magnet absent | Magnet reordered; continue assembly, wiring and isolated bring-up |
| 2026-10-21 | Nano bring-up | Nano powers on; Mac sees no USB device | Cable is charging-only | Data/sync cable ordered; defer flashing and serial tests |
| 2026-10-22 | Nano cable test | Micro-USB data cable arrived | Nano detected at `/dev/cu.usbserial-1420` | Nano cable blocker resolved |
| 2026-10-22 | Motor ID | Motor label 42BL233.0-21A, 6-pin connector | Confirmed stepper by detent; coils: pins 1+4, 3+6; centre taps 2+5 | Wire bipolar (skip pins 2, 5) |
| 2026-10-22 | Motor test (Uno) — superseded diagnosis | Uno as stand-in; TestMotor compiled and flashed; TMC2209 wired via breadboard; cut 12 V lead was mistakenly recorded as black=+12 V and white=GND | Adapter entered overcurrent protection when TMC ground completed the circuit; this was initially misdiagnosed as an internal VS-to-GND short | **Original diagnosis invalid:** the supply polarity was reversed at the driver because the recorded wire colours were wrong |
| 2026-10-23 | 12 V polarity correction | Re-measured the isolated cut lead with red probe on white and black probe on black | Meter reads approximately +12 V: **white=+12 V, black=GND** | The reversed-looking colour assignment is intentional on this cable; do not power the TMC again until an unpowered VS-to-GND check establishes whether it survived the reverse-polarity connections |
| 2026-10-26 | TMC2209 recovery + current limit | Motor disconnected; 22 µF/25 V electrolytic and `104` ceramic fitted across VM/GND; Uno provides 5 V/VIO; corrected 12 V polarity | VS-to-GND reads open unpowered; VIO measures 5 V and VM measures 12 V; TMC accepts both rails without the adapter tripping; Vref adjusts normally and is set to **0.91 V** | Driver survived. The trimpot's clockwise stop is minimum Vref; turn anticlockwise to raise it |
| 2026-10-26 | USB overcurrent investigation | Uno connected to Mac at `/dev/cu.usbmodem14701`; TMC powered at 5 V + 12 V; motor disconnected; Vref probing in progress | macOS logged a real overcurrent on the Uno's physical USB port (`0x14700000`) at 09:59:51, disconnected the Uno, then re-enumerated it five seconds later. With probes removed, the untouched circuit subsequently ran both rails for about 90 seconds with no recurrence | A momentary probe/jumper bridge is the leading explanation, but is not proven. Avoid thick live probes near adjacent pads; power down before repositioning test leads. Use an inline USB power meter or a non-Mac USB supply for further current diagnosis if the warning recurs |
| 2026-10-26 | Guarded motor test (Uno) | `TestMotor`; TMC2209; 1/32 microstepping (`MS1=HIGH`, `MS2=LOW`); Vref 0.91 V; motor coils pins 1+4 and 3+6, centre taps 2+5 omitted | Motor turns under command; 12 V switch stops it correctly | Actuator chain is functional. Next hardware blocker is the unwired AS5600 + missing diametric magnet; pass `TestEncoder` before sysid or policy deployment |
| 2026-10-29 | Review | — | AS5600 board may have been damaged during reversed-polarity incident; pendulum CAD lacks a through-hole for magnet removal | Order replacement AS5600 as precaution; modify pendulum CAD to add magnet push-out hole |
| 2026-10-29 to 2026-11-05 | AS5600 alignment experiments | Original board; several magnet placements; hand-held and fixtured tests; chip-side and PCB-back tests | Chip-side magnitude ranged from no detection to about 2450 depending on gap/centering; PCB-back sensing was weak. Some static positions were very stable, but motion tests were inconsistent | Reorient headers for chip-side clearance, move magnet closer, remove nearby metal from the fixture, and A/B test replacement hardware |
| 2026-11-05 | Replacement magnet test | Original AS5600 with new/repositioned magnet and non-metallic clearance around the sensing area | Strong detection could be obtained, but reliable angle tracking was not established | A different magnet alone did not resolve the issue; test a replacement encoder board |
| 2026-11-09 | Replacement encoder A/B test | New soldered AS5600 board on Uno; old board disconnected; magnet fixtured above chip | Static output could hold raw 455 and magnitude 2020-2025, then raw 407 and magnitude 1937-1944. During a known 180-degree pendulum rotation, the live analysis selected samples only about 106 counts apart despite healthy magnitude; the operator correctly challenged this result, so the capture/interpretation is inconclusive | Two boards and multiple magnets/configurations have not yet produced a trustworthy functional-motion pass. Block sysid/policy work and run a controlled minimal direct-register endpoint test |
| 2026-11-09 | Minimal direct-register baseline | Fresh Uno sketch reading AS5600 raw angle/status/magnitude directly at `0x36`, 100 kHz I2C, 50 ms samples; motor disabled | Clean static baseline: raw 425-426, 37.35-37.44 degrees, magnitude 2049-2052, valid healthy detection | Capture controlled 180-degree endpoint next; baseline alone is not a pass |
| 2026-11-09 | Direct-register guided rotation (5 V) | Own register-level logger on the Uno; AS5600 on 5 V; audio-cued 180-degree, return and full-revolution turns | Raw angle moved only 5.1 / 7.5 / 11.7 degrees over the three motions while magnitude and AGC wobbled; AGC pinned at 255 at rest | Encoder still not tracking rotation. Magnitude is AGC-regulated and was a misleading "health" metric; use AGC |
| 2026-11-09 | Hand-spin magnet tests (5 V) | Magnet held and spun by hand over the chip, two attempts | Mostly out of range; only ~35 healthy samples, angle moved ~20 degrees; apparent full sweeps were noise at magnitude 2-7 | Inconclusive; stop relying on hand tests |
| 2026-11-09 | AS5600 supply change to 3.3 V | VCC moved from Uno 5V to 3V3; Uno internal I2C pull-ups disabled; same fixture; audio gap meter for 60 s | I2C fine; AGC pinned at 128 (maximum), "too weak" flag most of the time (about 85% of readings), raw angle wandering | The true field at this magnet/gap is too weak; 5 V readings were likely misleading (R1 closed? unverified). Stay on 3.3 V |
| 2026-11-09 | Pendulum geometry / magnet fit | Real `pendulum.stl` pulled from LFS and sliced; K&J D42DIA 6.35 x 3.18 mm diametric discs ordered | Existing pocket ~4.1 x ~1.5 mm; new discs do not fit; 2.5 mm bore nearly through the shaft | Widen/deepen pocket and open the bore end in Onshape; re-run sysid after the swap; test new magnets for true diametric behaviour on arrival |
| 2026-11-16 | Supplied-magnet pole test | Supplied disc and two comparison discs; HW-993/AS5600 direct-register stream; discs held edge-on and flipped between their flat faces | Supplied disc changed raw angle `1060 -> 3108` (exactly 2048 counts / 180 degrees); comparison discs behaved similarly. Face-on axial spin did not track angle | All previously tried discs are axial. This explains why strong signal was available only in misleading off-axis/edge-on arrangements and why normal face-on rotation failed |
| 2026-11-16 | Purchased diametric magnet bench test | Separately purchased diametric disc centred face-on over HW-993; live angle and magnetic-strength plot | Angle changes smoothly with rotation and traverses/wraps the expected range while detection remains usable | AS5600 boards are functional; wrong supplied magnetization was the root cause. Proceed to installed test |
| 2026-11-16 | Installed encoder test | Diametric disc inserted in printed pendulum; HW-993 inserted in arm/housing; Uno diagnostic stream and live plot | Rotation continues to track in the assembled geometry. Mechanical raw zero is offset from physical upright, as expected for an arbitrarily oriented magnet | Encoder blocker cleared. Establish upright with software tare/offset; inspect retention and cable routing before motor/autonomous tests |
| 2026-11-16 | Mounted ±5-degree motor test — failed wiring state | Temporary guarded Uno sketch; TMC2209 at 1/32 microstepping; slow ±5-degree target with explicit serial start/stop; motor clamped | Arm twitched, felt stuck and moved non-repeatably in both directions. With all power removed and motor leads disconnected from the TMC, meter baseline was 0.6 ohm; phase 3+6 measured about 4 ohm while phase 1+4 initially read open (`OL`) | One motor phase was open/intermittent. Do not blame the whole-coil A/B swap or continue powered testing; reseat the B2->1 and B1->4 connections and verify continuity first |
| 2026-11-16 | Mounted ±5-degree motor retest — passed | Same sketch and hardware after reseating/reconnecting all four motor leads; mapping B2->1, B1->4, A2->3, A1->6 | Phase 1+4 recovered to about 5-6 ohm. Two powered ±5-degree runs were smooth and repeatable; serial stop disabled the driver after each run | Jitter root cause was the open/loose 1+4 phase connection. Small-angle actuator check passes; retain a power-off coil-continuity check after future motor rewiring |
| 2026-11-16 | Pendulum system identification | `LowLevelServer` on interim Uno; 1/32 microsteps; 12 V off for pendulum capture; three clean free swings after a 0.09 mrad hanging tare | Swing amplitudes 66/54/53 degrees; periods 524/512/520 ms; small-amplitude periods 516/506/514 ms; measured inertia `4.6885e-05 kg m²`, 5.4% above CAD; local output `policy/sysid_params_rig3.json`. Corrected validation gives real 515 ms versus simulated 500 ms (-3.0%) | Pendulum sysid gate passes. Keep raw recordings local; review and commit the parameter file and local plotter fixes separately |
| 2026-11-16 | Guarded ±90-degree motor validation — passed twice | Base clamped; physical arm zero set in `LowLevelServer`; TMC2209 at 1/32; 12 V enabled only for each run; commanded `0 -> +90 -> 0 -> -90 -> 0` | Both runs reached the endpoints and centre smoothly, with no observed buzz, stall, skipped step, or collision; driver disengaged after each run | Motor validation passes. Pause here before policy deployment: rearrange the rig and cables to provide approximately 270 degrees of unobstructed swing-up travel centred on motor zero |
| 2026-11-24 | Motor accel calibration | Uno/TMC2209; bounded 10/20/30 rad/s² step-response probe | Measured accelerations 9.42/20.52/31.88 rad/s²; estimated lag about 18 ms at 20–30 rad/s²; probe disengaged cleanly | Basic stepper acceleration tracks command; keep this measured delay in mind when improving the sim/controller |
| 2026-11-24 | Slow position sweep and connector check | 45-degree sinusoidal position sweep, 2 cycles over 8 s | Smooth and repeatable when motor connector was seated; loose motor jumpers had caused earlier visible jitter | Reseat/check motor phase leads before policy runs |
| 2026-11-24 to 2026-11-25 | Real-policy trials | Rig3 SAC teacher; 20 s per trial; 3 s settling; secured diametric magnet; logs kept in `/private/tmp` | Several runs produced repeated large pendulum swings/revolutions but no stable catch; outcomes varied significantly between runs. Clean settled starts confirmed, yet balance gate remained 0% in the logged tests. The 359.74-degree manual encoder check passed. | Real swing-up motion is possible, but the teacher does not yet balance reliably. Recheck sim/real coordinate and timing assumptions before retraining; treat any sign-flipped test as experimental, not a validated fix. |
| 2026-11-25 | Simulator coordinate validation | Replay measured arm path through MuJoCo using the three saved 20-second logs | Original +X pendulum hinge produced an opposite-sign pendulum trace. Reversing the MuJoCo hinge axis to -X yielded +0.92-0.93 correlation and 3-4 degree angle RMSE over the first 3 s; motor-path RMSE <0.0033 rad | Coordinate correction is validated on these runs. Retrain/fine-tune from the Rig 3 checkpoint in the corrected sim; do not deploy the old checkpoint as though it had been retrained. |
| 2026-11-25 | Short corrected-model warm-start fine-tune | Resumed `rig3_v1_stage3/best_model.zip` for 2,500 steps in the corrected -X simulator; evaluated the starting and fine-tuned checkpoints on the same five deterministic 8 s episodes | Train-time eval reward averaged about 2,536. In the held-out balance check, the fine-tuned checkpoint averaged -3,425 and the starting checkpoint -3,871; both were upright for 0% of the final 2 s in all five episodes | The brief fine-tune improved reward on this small check but did not produce balance. Keep this checkpoint experimental; next run should be a longer corrected-model training/fine-tune and pass the randomized simulation gate before any hardware deployment. |
| 2026-11-25 | Corrected-model 10,000-step warm-start fine-tune | Resumed the same Rig 3 teacher for 10,000 additional SAC steps with the -X hinge; saved checkpoints at 5,000-step intervals and evaluated the best checkpoint on the same five deterministic 8 s episodes | Mean held-out reward was -3,266 versus -3,871 for the starting teacher and -3,425 for the 2,500-step fine-tune. All three scored 0% upright over the final 2 s in all five episodes. The scheduled 5,000-step training eval mean reward was 2,184 | Reward improved modestly but the policy still fails the balance gate. Keep the checkpoint local/experimental; continue corrected-model simulation training and require randomized balance validation before any hardware deployment. |
| 2026-11-30 | Fresh corrected-model curriculum from scratch | Completed all three 100,000-step stages with Rig 3 sysid parameters and the corrected -X pendulum hinge; evaluated Stage 3 best checkpoint over 20 randomized 20 s episodes | 9/20 episodes (45%) met the evaluator's 90% upright-in-final-1-s hold criterion; mean upright fraction in the final window was 45.5%; zero hard-stop terminations | The fresh policy learned to balance in some randomized episodes, but performance is not reliable enough for deployment and remains below the repo's 0.85 balanced-fraction teacher target. Continue simulation diagnosis/training and require the balance gate before any hardware trial. Checkpoint remains local at `policy/runs/rig3_axisflip_fresh_2026-11-25_stage3/best_model.zip`. |

## 2026-12-03 — Rig 3 reprint and measurement checks

- The swing-up fine-tune passed 28/30 fresh randomized Rig 3 MuJoCo episodes versus 25/30 for its starting checkpoint on the same scenarios. The same fine-tuned policy recorded zero upright holds in six completed 20 s hardware trials. Its closest approach was about 20° from upright. Some logged host sample gaps reached about 150 ms at a nominal 20 ms tick. The timing gaps are a lead and their effect on swing-up is unverified.
- The pendulum shaft broke during removal. The replacement print uses the [modified CAD](model/pendulum/pendulum-mag-bore-6.3.scad) and [print STL](model/pendulum/pendulum-mag-bore-6.3.stl). The mesh has a 6.30 mm magnet pocket and a 2.50 mm through passage for pushing the magnet out. Cura showed a Marlin pause at layer 20 for the current slice. Confirm that the pause precedes the first roof layer over the coin cavity and that it is in the saved G-code. Print completion and physical fit are pending.
- Before more training or repeated policy trials, measure the printed shaft and bearing fit, the pivot-to-pivot arm length, and the pendulum geometry. Weigh the coin, magnet, bare print, and assembled pendulum. Measure the assembled center of mass from the pivot and compare against the URDF. Recheck encoder zero and direction, free-swing period and damping, and control-loop timing against the simulator.

## Definition of done

- The rig passes mechanical, electrical, sysid, simulation, real-teacher,
  distillation, and standalone gates.
- Its own sysid parameters and promoted Arduino policy header are committed.
- Training configuration and evaluation metrics are recorded well enough to
  reproduce the result.
- The pendulum can swing up and balance standalone without a laptop while
  respecting travel, timing, thermal, and supervision constraints.
