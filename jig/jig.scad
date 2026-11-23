// Copyright (C) 2026 xMase
// SPDX-License-Identifier: GPL-3.0-only
// Additional permission under GNU GPL version 3 section 7: see LICENSE-EXCEPTION.

// Shared helpers of the jig parts, in the slot frame of config.scad.
//
// The plug meets the PCB with its top face, so a jig part is the slot-frame
// model turned over. Every part is drawn in slot x, y with +z away from the
// PCB side it faces, then placed with jig_frame(): a mirror in y, equal to a
// 180 deg turn about x of the same model drawn pins-down.

include <config.scad>

function pad(name) = [for (p = pads) if (p[0] == name) p[1]][0];

module rect(r) translate(r[0]) square(r[1] - r[0]);

// The clip and contact cuts, with clearance.
module cuts_2d() {
    offset(delta = clear) rect(contact);
    offset(delta = clear) polygon(clip);
}

module jig_frame() mirror([0, 1, 0]) children();

// Distance from point p to segment a-b.
function dist_seg(p, a, b) =
    let (d = b - a, t = max(0, min(1, ((p - a) * d) / (d * d)))) norm(p - (a + t * d));

// Signed distance to a rectangle [[x0, y0], [x1, y1]]: negative inside.
function dist_rect(p, r) =
    let (dx = max(r[0][0] - p[0], p[0] - r[1][0]), dy = max(r[0][1] - p[1], p[1] - r[1][1]))
    (dx <= 0 && dy <= 0) ? max(dx, dy) : norm([max(dx, 0), max(dy, 0)]);

// Signed distance to a simple polygon: negative inside.
function dist_poly(p, poly) =
    let (n = len(poly),
         d = min([for (i = [0 : n - 1]) dist_seg(p, poly[i], poly[(i + 1) % n])]),
         crossings = len([for (i = [0 : n - 1])
             let (a = poly[i], b = poly[(i + 1) % n])
             if ((a[1] > p[1]) != (b[1] > p[1]) &&
                 p[0] < a[0] + (p[1] - a[1]) * (b[0] - a[0]) / (b[1] - a[1])) 1]))
    crossings % 2 == 1 ? -d : d;

// Next groove point after pad n: its first waypoint, or the exit.
function next_point(n) = let (w = [for (p = wire_paths) if (p[0] == n) p[1][0]]) len(w) > 0 ? w[0] : wire_exit;

// Unit vector from pad n along its slot (towards its next groove point).
function slot_dir(n) = let (d = next_point(n) - pad(n)) d / norm(d);

// Points of the wire groove of pad n: slot end, waypoints, exit.
function wire_path(n) = concat([pad(n) + slot_dir(n) * (pin_bore / 2 + wire_slot[1])],
                               [for (w = wire_paths) if (w[0] == n) each w[1]], [wire_exit]);

// A blind pin bore at the origin with its wire slot along +x: the bore from
// z_floor to z_top; the slot joins it above z_floor and goes down through the
// floor (floor_t) beside it, so the floor under the bore stays whole.
module bore_slot(w, z_floor, z_top) {
    reach = pin_bore / 2 + wire_slot[1];
    translate([0, 0, z_floor]) cylinder(d = pin_bore, h = z_top - z_floor, $fn = 24);
    translate([0, -w / 2, z_floor]) cube([reach, w, z_top - z_floor]);
    translate([pin_bore / 2, -w / 2, z_floor - floor_t - 0.01]) cube([reach - pin_bore / 2, w, floor_t + 0.02]);
}

// Thread solid: a circle of radius r offset thread_e from the z axis, from
// absolute z0 to z1. Its angle depends on absolute z only, so every call is in
// phase with every other. Left-hand here; jig_frame() mirrors it to right-hand.
function thread_angle(z) = -360 * z / pitch;
module thread(z0, z1, r) {
    translate([0, 0, z0]) rotate(thread_angle(z0))
        linear_extrude(z1 - z0, twist = 360 * (z1 - z0) / pitch, slices = ceil(36 * (z1 - z0) / pitch))
            translate([thread_e, 0]) circle(r, $fn = 64);
}

// Nut cut with clearance c (radial) from z0 to z1, a 45 deg entry chamfer of
// nut_chamfer beyond the major diameter at both ends.
module nut(z0, z1, c) {
    thread(z0 - 0.01, z1 + 0.01, screw_d / 2 - thread_e + c);
    d_in = screw_d - 4 * thread_e + 2 * c;
    d_out = screw_d + 2 * c + 2 * nut_chamfer;
    for (e = [[z0 - 0.01, 0], [z1 + 0.01, 180]]) translate([0, 0, e[0]]) rotate([e[1], 0, 0])
        cylinder(d1 = d_out, d2 = d_in, h = (d_out - d_in) / 2, $fn = 64);
}

// Keep the side of the vertical plane through points a and b (jig frame) that
// lies behind it, turned so the cut face looks to -y: a front view shows the cut.
module plane_cut(a, b) {
    ang = atan2(b[1] - a[1], b[0] - a[0]);
    rotate(-ang) translate(-[each a, 0]) intersection() {
        children();
        translate([each a, -100]) rotate(ang) translate([-100, 0, 0]) cube(200);
    }
}

// The cut through pads E and H.
module eh_cut() plane_cut([pad("E")[0], -pad("E")[1]], [pad("H")[0], -pad("H")[1]]) children();
