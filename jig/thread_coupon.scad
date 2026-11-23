// Copyright (C) 2026 xMase
// SPDX-License-Identifier: GPL-3.0-only
// Additional permission under GNU GPL version 3 section 7: see LICENSE-EXCEPTION.

// Coupon: picks thread_clear and wire_slot[0] before the base is printed.
// Print it with the real screw. Screw the screw into each nut (clearance
// engraved): keep the tightest that turns by hand without wobble. Push a pin
// with its soldered wire into each bore (slot width engraved): keep the slot
// that takes the joint and holds the tip steadiest.

// clash: nut-screw

include <config.scad>
use <jig.scad>

for (w = concat(coupon_slots, [wire_slot[0]])) {
    // The tail of the barrel cannot drop into the slot.
    assert(w < pin_d, str("slot ", w, " not narrower than the barrel"));
    assert(w >= wire_od + 0.2, str("slot ", w, " too narrow for the wire"));
}

nut_x  = [for (i = [0 : len(coupon_clears) - 1]) i * 20];
bore_x = [for (i = [0 : len(coupon_slots) - 1]) nut_x[len(nut_x) - 1] + 13 + i * 8];
bar    = [[-10, -12], [bore_x[len(bore_x) - 1] + 6, 9]];
label_depth = 0.4;

module label(at, t) translate([each at, beam_h - label_depth]) linear_extrude(label_depth + 1)
    text(t, size = 2.5, halign = "center", valign = "center");

clash = "";

module coupon() difference() {
    translate([each bar[0], 0]) cube([each bar[1] - bar[0], beam_h]);
    for (i = [0 : len(coupon_clears) - 1]) {
        translate([nut_x[i], 0, 0]) jig_frame() nut(0, beam_h, coupon_clears[i]);  // right-hand, as in base.scad
        label([nut_x[i], -9.5], str(coupon_clears[i]));
    }
    for (i = [0 : len(coupon_slots) - 1]) {
        translate([bore_x[i], 2, 0]) rotate(90) bore_slot(coupon_slots[i], floor_t, beam_h + 0.01);
        label([bore_x[i], -6], str(coupon_slots[i]));
    }
}

// The first nut against the real (right-hand) screw thread: must not overlap.
if (clash == "nut-screw") intersection() { coupon(); jig_frame() thread(-1, beam_h + 1, screw_d / 2 - thread_e); }
else if (clash != "") assert(false, str("unknown clash pair ", clash));
else coupon();
