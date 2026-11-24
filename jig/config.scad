// Copyright (C) 2026 xMase
// SPDX-License-Identifier: GPL-3.0-only
// Additional permission under GNU GPL version 3 section 7: see LICENSE-EXCEPTION.

// Every dimension of the programming jig. Nothing else holds a number.
//
// Slot frame: the closed sensor, battery out, seen from above into the CR2032
// recess, so the pads face up. The cover's long side is vertical and the
// extraction notch is at the lower right. Origin at the centre of the visible
// PCB circle, +X right, +Y up, mm. A part that drops into the recess uses
// this frame as it lies on the print bed (bottom face towards the PCB).
//
// Provenance: a straight-down photo of the recess, 21.01 px/mm. The pad
// pattern of the FCC board photo fits it with residuals <= 0.13 mm. The
// recess rim, the notch and the battery clip are read off the same photo
// with a 1 mm grid: expect +-0.3 mm; the fit disc corrects them.

// Facets of every round part; files that use<> a part get the same mesh.
$fn = 96;

// Pad centres. A RESETn, D GND, E VCC, G SWCLK, H SWDIO; B C F unknown;
// I J the button-leg holes. Pad diameter about 1.15 mm.
pads = [
    ["A", [-6.00,  5.08]],
    ["B", [-4.56, -1.08]],
    ["C", [-4.35,  2.09]],
    ["D", [-0.07, -8.06]],
    ["E", [ 6.62, -2.21]],
    ["F", [ 6.92,  1.12]],
    ["G", [ 6.18,  6.06]],
    ["H", [ 8.63,  4.16]],
    ["I", [-7.12,  3.79]],
    ["J", [-7.16,  6.13]],
];
probe_pads = ["A", "D", "E", "G", "H"];

// Recess. The rim reads -10.4..+11.0 in x and -10.2..+11.1 in y, but its
// wall slopes (a 1.3 mm band shows on the left), so the floor is narrower.
// A CR2032 is 20.0 x 3.2 mm.
recess_c = [0.7, 0.6];      // print 2: pads sat 0.4 -x, 0.2 -y in the holes of (0.3, 0.4); print 3: centred within 0.1
recess_depth = 3.2;         // sensor sinks 1.0-1.5 on pins at tip_free 4.4 (owner); a rim-to-pad reading of 4.53 disagreed
recess_d    = 20.5;         // views only: print 3, a 20.4 plug slides freely, 20.6 is firm

// Raised parts on the PCB that the part must clear.
// The gold H-shaped battery contact (a spring, raised): [[x0, y0], [x1, y1]].
contact = [[-1.3, -4.5], [2.8, 5.5]];   // its height is not measured: parts cut through over it
// The metal battery clip at the upper left, standing on the rim: its outline.
clip = [[-7.00, 9.21], [-4.82, 10.88], [-3.99, 10.46], [-3.21, 8.32],
        [-5.24, 6.89], [-6.79, 8.32]];

// Fit
clear = 0.30;               // clearance around the contact and the clip

// Fit disc (fit_disc.scad): one disc per diameter; keep the largest that drops
// in fully. Print 1 (3.0 thick, no chamfer): 20.2 went in only tight, 20.5
// and 20.8 did not; the clip cut alone held the rotation, so the notch key is
// gone. Print 2 (1.6 thick, chamfer): 20.2 is loose. Print 3: 20.6 firm but hard
// to pull out; 20.4 slides in and out easily with no noticeable wobble.
disc_ds    = [20.4, 20.6];
disc_h     = 1.6;           // print 1: 3.0 jammed when tilted on entry; thin also shortens the sight holes
chamfer    = 0.5;           // bottom edge, 45 deg: no elephant foot, eases entry
sight_d    = 2.0;           // sight hole at each probe pad; 1.2 printed ~0.5
fin        = [1.6, 8.0, 6.0];   // grip fin on top: thickness, length, height
fin_at     = [-3.2, 0.0];   // fin centre: between the contact cut and pads B C (no holes there)
label_size = 2.0;           // diameter engraved on top
label_d    = 0.4;
label_at   = [0.5, -5.9];   // between the contact cut and pad D, on the top face
disc_pitch = 25;

// Jig (base.scad, screw.scad, thread_coupon.scad). Slot frame, base top face
// at z = 0, z grows away from the base; jig.scad turns the parts over.
plug_d      = 20.4;         // print 3: slides in and out, no wobble
plug_h      = 2.0;          // 1.2 under the PCB
plug_wall   = 0.6;          // least wall between a bore or slot and the plug side
pin_len     = 16.0;         // KooingTech P75-B1 (needle tip), measured about 16
pin_travel  = 3.0;          // measured: 12.98 fully pressed
pin_d       = 1.02;         // barrel
pin_bore    = 1.6;          // print 1: the pin slides in with little play
tip_free    = recess_depth + 1.2;   // 1.2 of 3.0 travel: -0.4/+1.0 of error keeps 0.8 margin
tail_z      = tip_free - pin_len;   // the barrel tails rest on the bore floors here
floor_t     = 2.0;          // printed floor under the blind bores; base bottom at tail_z - floor_t
base_x      = [-20, 20];
wire_od     = 0.6;
groove      = [1.4, 1.4];   // width, depth into the base bottom face
// Per bore: width, reach beyond the bore wall. Narrower than the barrel, so the
// tail cannot drop in; the barrel leans 0.38 towards a 0.8 slot (0.29 in a plain bore).
wire_slot   = [0.8, 1.0];   // coupon: 0.8 leans less; wire pass not confirmed
wire_exit   = [20, -6.0];   // on the +x side, opposite the sensor entry (-x); every groove ends here
exit_w      = 3.0;          // the bundle leaves through a slot this wide
// Groove waypoints per pad between the slot and wire_exit, clear of the other
// bores and the cuts (base.scad asserts it). The first point also sets the slot direction.
wire_paths  = [["A", [[-6.0, -6.0]]], ["G", [[7.0, 2.5]]], ["H", [[9.5, 2.5]]]];  // G, H: slots point inwards, clear of the plug side

// Back of the case from the slot photo, for views and clearances only: its width
// conflicts with the official 34.0, so no part touches its sides.
body_c      = [0.8, 6.1];
body_xy     = [25.1, 32.3];
sensor_h    = 11.72;        // measured without the back cover, as it sits in the jig (owner)
sensor_tol  = 0.5;          // thickness error the screw travel covers

// Portal: two posts at the y ends of the sensor and a beam over it with the nut.
post_t      = 5;
post_clear  = 2.0;          // to the photo outline; the official length 32.7 leaves 1.8
post_y      = [body_c[1] - body_xy[1] / 2 - post_clear, body_c[1] + body_xy[1] / 2 + post_clear];  // inner faces
beam_w      = 20;           // x, centred on recess_c[0]
beam_h      = 8;
slide_clear = 1.0;          // over a sensor lifted over the pin tips, under the open pad
beam_z      = sensor_h + tip_free + slide_clear;    // beam underside

// Screw: a circle of radius screw_d / 2 - thread_e, offset thread_e from the
// axis, twisted one turn per pitch: major screw_d, depth 2 * thread_e.
screw_d     = 12;
thread_e    = 0.5;
pitch       = 3.0;
thread_clear = 0.25;        // radial, nut over screw; coupon: tightest nut, turns by hand, no wobble
nut_chamfer = 0.6;
membrane_h  = 0.4;          // two layers across the nut hole: the beam bridge prints unbroken; cut out before use
pad_d       = 10;
pad_h       = 1.5;
press_reserve = 1.0;        // the knob stops on the beam with the pad this far below sensor_h
knob_d      = 24;
knob_h      = 6;
knob_flutes = 12;
flute_d     = 4;

// Coupon (thread_coupon.scad): nuts and bore slots to pick thread_clear and wire_slot[0].
coupon_clears = [0.25, 0.35, 0.45];
coupon_slots  = [0.8, 1.0];
