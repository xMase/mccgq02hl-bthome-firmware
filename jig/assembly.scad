// Copyright (C) 2026 xMase
// SPDX-License-Identifier: GPL-3.0-only
// Additional permission under GNU GPL version 3 section 7: see LICENSE-EXCEPTION.

// The jig assembled with a sensor dummy and the pins, for views and clash
// checks only (not printed). state = "closed" (pad on the sensor) or "open"
// (pad retracted into the beam); cut = "eh" | "axis" shows a section, "wire"
// a flat section along the wire of pad E; clash = "<pair>" renders that pair's intersection, which check.sh requires
// to be empty or of zero volume.
//
// view: open 0,0,0,55,0,25,0 -D state="open"
// view: axis 0,0,0,90,0,0,0 -D cut="axis" --projection=o
// view: wire 0,0,0,0,0,0,0 -D cut="wire" --projection=o
// clash: base-dummy
// clash: base-pins
// clash: base-screw_low
// clash: base-screw
// clash: base-screw_open
// clash: dummy-screw
// clash: slide-base
// clash: slide-screw_open
// clash: slide-pins

include <config.scad>
use <jig.scad>
use <base.scad>
use <screw.scad>

state = "closed";
clash = "";
cut = "";

// The closed sensor, back cover down on the base, with its CR2032 recess.
module dummy() {
    difference() {
        translate([each body_c - body_xy / 2, 0]) cube([each body_xy, sensor_h]);
        translate([each recess_c, -1]) cylinder(d = recess_d, h = recess_depth + 1);
    }
}

// The sensor on its way in: lifted over the pin tips, slid along x from -x.
module slide() hull() for (x = [-60, 0])
    translate([body_c[0] - body_xy[0] / 2 + x, body_c[1] - body_xy[1] / 2, tip_free + 0.1]) cube([each body_xy, sensor_h]);

module pins() for (n = probe_pads) translate([each pad(n), tail_z]) cylinder(d = pin_d, h = pin_len, $fn = 16);

function pad_at(s) = s == "open" ? beam_z : s == "low" ? sensor_h - press_reserve : sensor_h;

module pair(name) {
    if (name == "base-dummy") intersection() { base(membrane = false); dummy(); }
    else if (name == "base-pins") intersection() { base(membrane = false); pins(); }
    else if (name == "base-screw_low") intersection() { base(membrane = false); screw(pad_at("low")); }
    else if (name == "base-screw") intersection() { base(membrane = false); screw(pad_at("closed")); }
    else if (name == "base-screw_open") intersection() { base(membrane = false); screw(pad_at("open")); }
    else if (name == "dummy-screw") intersection() { dummy(); screw(pad_at("closed")); }
    else if (name == "slide-base") intersection() { slide(); base(membrane = false); }
    else if (name == "slide-pins") intersection() { slide(); pins(); }
    else if (name == "slide-screw_open") intersection() { slide(); screw(pad_at("open")); }
    else assert(false, str("unknown clash pair ", name));
}

// Flat section in the vertical plane through pad E along its slot (jig frame):
// x along the slot from pad E, y up; at height z so colours stack.
module wire_2d(z) {
    e = [pad("E")[0], -pad("E")[1]];
    d = [slot_dir("E")[0], -slot_dir("E")[1]];
    translate([0, 0, z]) intersection() {
        projection(cut = true) rotate([-90, 0, 0]) rotate(-atan2(d[1], d[0])) translate(-[each e, 0]) children();
        translate([-5, tail_z - floor_t - 0.6]) square([16, recess_depth + 3 - tail_z + floor_t + 0.6]);
    }
}

module cut_if() {
    if (cut == "eh") eh_cut() children();
    else if (cut == "axis") rotate(90) translate([-recess_c[0], 0, 0]) intersection() {
        children(); translate([recess_c[0], -100, -100]) cube(200);
    }
    else children();
}

if (clash != "") jig_frame() pair(clash);
else if (cut == "wire") {
    color("teal") wire_2d(0) jig_frame() base(membrane = false);
    color("lightgray") wire_2d(0.01) jig_frame() dummy();
    color("gold") wire_2d(0.02) jig_frame() pins();
} else {
    color("teal") cut_if() jig_frame() base(membrane = false);
    color("orange") cut_if() jig_frame() screw(pad_at(state));
    color("gold") cut_if() jig_frame() pins();
    if (state == "closed") color("lightgray", cut == "" ? 0.5 : 1) cut_if() jig_frame() dummy();
    else color("lightgray", 0.5) cut_if() jig_frame() translate([-40, 0, tip_free + 0.1]) dummy();
}
