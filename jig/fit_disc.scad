// Copyright (C) 2026 xMase
// SPDX-License-Identifier: GPL-3.0-only
// Additional permission under GNU GPL version 3 section 7: see LICENSE-EXCEPTION.

// Fit disc: checks the recess, the clip cut and the pad positions of config.scad
// on a closed sensor before the jig is drawn around them.
//
// Take the battery out and try the discs, largest first (the diameter is
// engraved on top), with the battery clip inside the clip cut. Keep the
// largest that drops in fully. Look straight down through each sight hole: it
// should show its pad centred; a crescent of bare board shows the direction of
// the error.
//
//   openscad -o out/fit_disc.stl fit_disc.scad

include <config.scad>
use <jig.scad>


module disc(d) {
    difference() {
        union() {
            translate(recess_c) {
                cylinder(d1 = d - 2 * chamfer, d2 = d, h = chamfer + 0.01);
                translate([0, 0, chamfer]) cylinder(d = d, h = disc_h - chamfer);
            }
            // grip fin, clear of every hole and cut
            translate([fin_at[0] - fin[0] / 2, fin_at[1] - fin[1] / 2, disc_h - 0.01])
                cube([fin[0], fin[1], fin[2] + 0.01]);
        }
        for (n = probe_pads)
            translate([each pad(n), -1]) cylinder(d = sight_d, h = disc_h + 2, $fn = 32);
        translate([0, 0, -1]) linear_extrude(disc_h + 2) cuts_2d();
        translate([each label_at, disc_h - label_d]) linear_extrude(label_d + 1)
            text(str(d), size = label_size, halign = "center", valign = "center");
    }
}

for (i = [0 : len(disc_ds) - 1]) translate([i * disc_pitch, 0, 0]) disc(disc_ds[i]);
