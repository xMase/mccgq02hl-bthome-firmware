# Pogo-pin programming jig

A 3D-printed jig that programs a closed MCCGQ02HL door sensor over SWD without soldering: five
pogo pins touch the SWD pads through the CR2032 battery recess. Take the battery out first; the
probe powers the sensor on E (VCC) and D (GND).

All numbers are in `config.scad`. Check and render every part (in the distrobox `openscad`, which
`check.sh` enters by itself): `./check.sh [part...]`. Output goes to `out/` (gitignored).

## Parts

| File | Print orientation | Notes |
|---|---|---|
| `base.scad` | as exported, bottom face on the bed | plug, blind pin bores, wire grooves, portal with the nut |
| `screw.scad` | as exported, knob on the bed | thumbscrew; its pad presses the sensor onto the base |
| `thread_coupon.scad` | flat | print first, with the screw: picks the nut clearance and the wire slot width |
| `assembly.scad` | not printed | views and clash checks with a sensor dummy |
| `fit_disc.scad` | flat | the fit test that set the plug size and the pad positions |

PETG, 0.20 mm layers, no supports. Screw and coupon: about 44 min, 9 g. Base: about 1 h 24 min,
18 g. Bought parts: five pogo pins KooingTech P75-B1 (barrel 1.02 mm, about 16 mm long) and five
thin wires (0.6 mm outer diameter or less).

## Coupon first

1. Turn the screw into each nut of the coupon (clearance engraved). Keep the tightest one that
   turns by hand without wobble: set `thread_clear` to it.
2. Push a pin with its soldered wire into each bore (slot width engraved). Keep the slot that
   takes the joint and holds the tip steadiest: set `wire_slot[0]` to it.
3. Run `./check.sh` and print the base. Keep the screw if a nut fitted.
4. Cut out the thin membrane that closes the nut hole under the beam (it lets the beam print as
   one unbroken bridge): a 10 mm drill turned by hand, or a knife.

## Assembly

1. Solder each wire to the side of its pin barrel, 1-2 mm above the tail; lay the wire along the
   barrel past the tail. The joint must fit within the slot width.
2. Push each pin into its bore from the top, wire in the slot beside it, until the tail sits on the
   bore floor. The wire comes out under the base: lay it in its groove to the exit on the +x side.

Pins, seen from above with the exit on the right: D is the one farthest from you, A is alone on the
left, E, G and H are on the right (H outermost).

| Pad | Signal | Probe |
|---|---|---|
| A | RESETn | GP1 |
| D | GND | GND |
| E | VCC 3V3 | 3V3 |
| G | SWCLK | GP2 |
| H | SWDIO | GP3 |

## Use

1. Take the back cover and the battery off the sensor.
2. Unscrew the knob (counter-clockwise) until the pad is inside the beam, about 2.5 turns.
3. Slide the sensor in from the left (the side without wires), recess down, lifted over the pin
   tips (about 4.5 mm above the base): do not push the pins sideways.
4. Lower it onto the plug with the battery clip in the clip cut.
5. Turn the knob clockwise until the pad holds the sensor down. The base top sets the pin
   compression, so more torque does not press the pins harder.

## Measure after the first print

These values are estimates; correct them in `config.scad`:

- `pin_len` and `pin_travel` (measured 16.0 and 3.0 on the P75-B1 pins; other pins differ): the free tip must stand
  `recess_depth + 1.2` above the base top.
- `recess_depth` (3.2: the sensor sinks 1.0-1.5 mm on the pins) and `sensor_h` (11.72), both with the back
  cover off, as the sensor sits in the jig; the screw covers `sensor_tol` = 0.5 either way.
- Whether the beam underside (a 36 mm bridge) printed cleanly, and whether the pin tips land on
  the pads (the slot lets a barrel lean towards it, up to about 0.5 mm with a 1.0 slot).
