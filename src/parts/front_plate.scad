// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Front plate. Drops into the grooves from the top and rests on the floor.
// The lower part is as wide as the grooves allow; the top strip and the handle
// ledge are as wide as the whole case, so they end flush with the side walls.
// Below the top of the walls only the back 2 mm of the handle are cut away at
// both ends, so the plate can slide down past the front faces of the walls and
// guide pads; everything in front of the case front plane stays full width.
// Local origin: left-front-bottom corner of the plate (z = 0 at the floor top);
// the outer face is at y = 0, the handle extends to negative y.
include <../config.scad>
use <../lib/utils.scad>

lx0 = -plate_x0;                    // case left edge in plate coordinates
wall_z = wall_top - wall + 0.2;     // top of the side walls in plate coordinates (+ gap)
end_w  = wall + pad_w + clearance;  // wall and pad width at each end

// Handle profile in (y, z), extruded along X. Plate and handle are one piece
// and end flush with the top of the lid. The sloped underside keeps the handle
// printable without supports (plate printed inner face down).
module handle() {
    difference() {
        translate([lx0, 0, 0]) rotate([90, 0, 90]) linear_extrude(outer_x)
            polygon([[0.01, plate_h], [-handle_d, plate_h], [-handle_d, plate_h - handle_top],
                     [0.01, plate_h - handle_h]]);
        // clear the wall and pad front faces (case front plane + 0.2 mm gap)
        for (x = [lx0 - 1, lx0 + outer_x - end_w])
            translate([x, -fp_y - 0.2, -1]) cube([end_w + 1, fp_y + 0.2 + 1, wall_z + 1]);
    }
}

module front_plate() {
    // the full-width top strip and the handle follow the rounded case outline
    intersection() {
        translate([-plate_x0, 0, -wall]) extrude_y(-handle_d - 2, plate_t + 2) rrect2d(outer_x, total_z, edge_r);
        front_plate_raw();
    }
}

module front_plate_raw() {
    sep = sep_top - wall;
    handle();
    // full-width top strip, resting 0.2 mm above the wall tops
    translate([lx0, 0, wall_z]) cube([outer_x, plate_t, plate_h - wall_z]);
    difference() {
        cube([plate_w, plate_t, plate_h]);

        // drive chamber
        translate([15, -1, 6])
            vent_x(plate_w - 30, sep - 12, vent_hole_d, vent_pitch, plate_t + 2);
        // board chamber
        translate([15, -1, sep + 8])
            vent_x(plate_w - 30, plate_h - sep - 8 - handle_h, vent_hole_d, vent_pitch, plate_t + 2);
    }
}
