// Copyright (C) 2026 xMase
// SPDX-License-Identifier: GPL-3.0-only
// Additional permission under GNU GPL version 3 section 7: see LICENSE-EXCEPTION.

// Printed thumbscrew: knob on top, thread through the beam of the base, pad
// on its tip that presses the sensor down onto the base over the recess.
// The base top sets the pin compression; the screw only holds the sensor there.

include <config.scad>
use <jig.scad>

// Open: a sensor sensor_tol thicker still slides in lifted over the pin tips.
assert(beam_z >= sensor_h + sensor_tol + tip_free + 0.5, "open screw blocks the sensor path");
// Closed: the pad reaches a sensor sensor_tol thinner.
assert(sensor_h - press_reserve <= sensor_h - sensor_tol, "screw too short for a thin sensor");
// Open: at least two turns stay in the nut.
assert(beam_h - pad_h >= 2 * pitch, "too little thread engaged when open");
// Steepest flank slope: overhang about 48 deg from vertical at most.
assert(2 * PI * thread_e / pitch <= 1.1, "thread flank too flat to print");
// A clearance as large as the eccentricity lets the screw jump the thread.
assert(thread_clear < thread_e && max(coupon_clears) < thread_e, "thread clearance >= eccentricity");
// The pad passes through the nut's minor diameter, so it retracts into the beam.
assert(pad_d / 2 <= screw_d / 2 - 2 * thread_e + min(coupon_clears) - 0.2, "pad wider than the nut bore");
// Wall of the beam beside the nut.
assert(beam_w / 2 - (screw_d / 2 + max(coupon_clears)) >= 3, "beam wall beside the nut too thin");

// Pad bottom at pad_z; the knob stops on the beam top with the pad at sensor_h - press_reserve.
module screw(pad_z) {
    knob_z = pad_z + (beam_z + beam_h) - (sensor_h - press_reserve);
    translate([each recess_c, 0]) {
        translate([0, 0, pad_z]) {
            cylinder(d1 = pad_d - 2 * chamfer, d2 = pad_d, h = chamfer + 0.01);
            translate([0, 0, chamfer]) cylinder(d = pad_d, h = pad_h - chamfer + 0.01);
        }
        translate([0, 0, knob_z]) difference() {
            cylinder(d = knob_d, h = knob_h);
            for (i = [0 : knob_flutes - 1]) rotate(i * 360 / knob_flutes)
                translate([knob_d / 2, 0, -1]) cylinder(d = flute_d, h = knob_h + 2, $fn = 24);
        }
        thread(pad_z + pad_h - 0.01, knob_z + 0.01, screw_d / 2 - thread_e);
    }
}

// Knob down on the bed; the turn about x keeps the right-hand thread of jig_frame().
translate([0, 0, beam_z + beam_h + knob_h]) rotate([180, 0, 0]) jig_frame() screw(sensor_h - press_reserve);
