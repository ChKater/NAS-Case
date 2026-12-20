// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Simple printed foot. Local origin: centre of the top face, which touches the
// underside of the case; the foot extends downwards (z from -foot_h to 0).
// An M4 screw (socket or button head, about M4 x 12) goes up from the underside
// through the foot and the floor hole into the nut pocket of the case.
include <../config.scad>

module foot() {
    r = foot_d / 2;
    difference() {
        rotate_extrude($fn = 96)
            polygon([[0, -foot_h], [r - 1.2, -foot_h], [r, -foot_h + 1.2],
                     [r, -1.2], [r - 1.2, 0], [0, 0]]);
        translate([0, 0, -foot_h - 1]) cylinder(d = foot_hole_d, h = foot_h + 2, $fn = 48);       // screw
        translate([0, 0, -foot_h - 1]) cylinder(d = foot_head_d, h = foot_head_h + 1, $fn = 48);  // head recess
    }
}
