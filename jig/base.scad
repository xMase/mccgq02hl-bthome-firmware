// Copyright (C) 2026 xMase
// SPDX-License-Identifier: GPL-3.0-only
// Additional permission under GNU GPL version 3 section 7: see LICENSE-EXCEPTION.

// Base of the programming jig, one print: the plug that drops into the CR2032
// recess, five blind pin bores with their wire slots, the wire grooves on the
// bottom face, and the portal (two posts, a beam with the nut of screw.scad).
// The sensor slides in along x from -x; the wires leave on the +x side.
// low = true drops the portal, for a top view of the plug.
//
// view: low 0,0,0,0,0,0,0 -D low=true --projection=o
// view: under 0,0,0,235,0,25,0

include <config.scad>
use <jig.scad>

// The plug stays clear of the PCB.
assert(plug_h <= recess_depth - 1.2, "plug touches the PCB");

// Pin length off by +-0.4: the tip still presses, and does not bottom out.
assert(tip_free - recess_depth >= 0.8 && tip_free - recess_depth <= pin_travel - 0.8,
       "pin compression outside [0.8, travel - 0.8]");

for (n = probe_pads) {
    p = pad(n);
    s = p + slot_dir(n) * (pin_bore / 2 + wire_slot[1]);   // outer end of the wire slot
    // A bore that breaks into a cut leaves a thin wall: the pin falls sideways.
    assert(dist_poly(p, clip) - clear - pin_bore / 2 >= 0.8, str("bore ", n, " too close to the clip cut"));
    assert(dist_rect(p, contact) - clear - pin_bore / 2 >= 0.8, str("bore ", n, " too close to the contact window"));
    // The bore stays inside the plug. D and H sit 0.7 from its side: their bores
    // open through the chamfer; the 13 mm of bore in the base guides the pin.
    assert(norm(p - recess_c) + pin_bore / 2 <= plug_d / 2 - plug_wall, str("bore ", n, " breaks the plug wall"));
    // The slot runs up through the plug: it must not break its side or a cut.
    assert(norm(s - recess_c) + wire_slot[0] / 2 <= plug_d / 2 - plug_wall, str("slot ", n, " breaks the plug wall"));
    assert(dist_poly(s, clip) - clear - wire_slot[0] / 2 >= 0.8, str("slot ", n, " too close to the clip cut"));
    assert(dist_rect(s, contact) - clear - wire_slot[0] / 2 >= 0.8, str("slot ", n, " too close to the contact window"));
}

// Each wire groove stays clear of the other bores, the cuts and the floor under its own bore.
groove_margin = 0.4;
for (n = probe_pads) {
    w = wire_path(n);
    for (i = [0 : len(w) - 2]) {
        assert(dist_seg(pad(n), w[i], w[i + 1]) >= pin_bore / 2 + groove[0] / 2 - 0.01,
               str("groove ", n, " runs under its own bore"));
        for (m = probe_pads) if (m != n)
            assert(dist_seg(pad(m), w[i], w[i + 1]) >= groove[0] / 2 + pin_bore / 2 + groove_margin,
                   str("groove ", n, " runs into bore ", m));
        for (t = [0 : 0.01 : 1]) let (q = w[i] + t * (w[i + 1] - w[i])) {
            assert(dist_rect(q, contact) >= clear + groove[0] / 2 + groove_margin, str("groove ", n, " cuts the contact window"));
            assert(dist_poly(q, clip) >= clear + groove[0] / 2 + groove_margin, str("groove ", n, " cuts the clip cut"));
        }
    }
}

// membrane = false: the base after the membrane under the nut is cut out (assembly).
module base(membrane = true) {
    z_bot = tail_z - floor_t;
    y_out = [post_y[0] - post_t, post_y[1] + post_t];
    difference() {
        union() {
            translate([base_x[0], y_out[0], z_bot]) cube([base_x[1] - base_x[0], y_out[1] - y_out[0], -z_bot]);
            // plug, chamfer on its leading (top) edge
            translate([each recess_c, 0]) {
                cylinder(d = plug_d, h = plug_h - chamfer + 0.01);
                translate([0, 0, plug_h - chamfer]) cylinder(d1 = plug_d, d2 = plug_d - 2 * chamfer, h = chamfer);
            }
            portal();
        }
        // clip and contact cuts through everything: their heights are not measured
        translate([0, 0, z_bot - 1]) linear_extrude(plug_h - z_bot + 2) cuts_2d();
        translate([each recess_c, 0]) nut(beam_z + (membrane ? membrane_h : 0), beam_z + beam_h, thread_clear);
        for (n = probe_pads) let (d = slot_dir(n))
            translate([each pad(n), 0]) rotate(atan2(d[1], d[0])) bore_slot(wire_slot[0], tail_z, plug_h + 0.01);
        wires();
    }
}

// Posts at the y ends of the sensor, the beam over it.
module portal() {
    x0 = recess_c[0] - beam_w / 2;
    for (y = [post_y[0] - post_t, post_y[1]]) translate([x0, y, -0.01]) cube([beam_w, post_t, beam_z + beam_h + 0.01]);
    translate([x0, post_y[0] - post_t, beam_z]) cube([beam_w, post_y[1] - post_y[0] + 2 * post_t, beam_h]);
}

// Grooves in the bottom face from each slot to the exit slot on the +x side.
module wires() {
    z_bot = tail_z - floor_t;
    for (n = probe_pads) {
        w = wire_path(n);
        for (i = [0 : len(w) - 2]) hull() for (q = [w[i], w[i + 1]])
            translate([each q, z_bot - 0.01]) cylinder(d = groove[0], h = groove[1] + 0.01, $fn = 16);
    }
    translate([base_x[1] - exit_w, wire_exit[1] - exit_w / 2, z_bot - 1]) cube([exit_w + 1, exit_w, groove[1] + 1]);
}

low = false;
jig_frame() if (low) difference() { base(); translate([-50, -50, 2 * plug_h]) cube(100); } else base();
