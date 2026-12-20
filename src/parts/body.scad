// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Case body. Prints on its rear wall (rear down): every wall, shelf, divider and
// drive stop is a vertical extrusion, so no supports are needed. The small pads
// for the standoffs are teardrop-shaped for the same reason.
include <../config.scad>
use <../lib/utils.scad>

// Low pad on the board floor with a pilot hole for the 6 mm stud of a brass hex
// standoff. On the printer the board floor is a vertical wall, so the pad is a
// boss sticking out sideways: its underside (towards the rear, y+) must be a steep
// teardrop, not a round belly. The tip is tangent-constructed so that the sides slope
// `standoff_pad_slope` degrees from vertical; for the rear standoffs it ends inside the rear wall.
module standoff_pad(h) {
    r = standoff_pad_d / 2;
    tip = r / sin(standoff_pad_slope);
    translate([board_x0 + h[0], board_rear - h[1], sep_top - 0.01])
        linear_extrude(standoff_pad_h + 0.01)
            hull() {
                circle(d = standoff_pad_d, $fn = 48);
                translate([0, tip]) square(0.01, center = true);
            }
}

// Foot pad on the floor inside the case: carries the M3 nut pocket of a foot. A teardrop,
// like the standoff pads (steep underside towards the rear), so it prints without supports.
module foot_pad(f) {
    r = foot_pad_d / 2;
    tip = r / sin(standoff_pad_slope);
    translate([f[0], f[1], wall - 0.01])
        linear_extrude(stop_h + 0.01)
            hull() {
                circle(d = foot_pad_d, $fn = 48);
                translate([0, tip]) square(0.01, center = true);
            }
}

// Thin break-away membrane across the power button hole. The hole is a perfect
// circle whose top arch (towards the front = up in the print) would be unsupported.
// The membrane sits where the arch starts to lean past 45 degrees; the cap of the
// arch prints on it. Push it out with a screwdriver after printing.
module button_membrane() {
    r  = button_hole_d / 2;
    ym = button_y - r * cos(45);                 // front face of the membrane
    translate([outer_x - wall - pad_w, ym, wall_top - button_dz - r])
        cube([wall + pad_w, button_breakaway_t, 2 * r]);
}

module body() {
    intersection() {
        envelope(outer_x, total_z, outer_y, edge_r, face_r);
        body_raw();
    }
}

module body_raw() {
    stop_y = y_d0 + d35[0] + 0.5;       // start of the rear stop step
    inner_len = rear_y - slab_y0;
    rail_x = [wall, outer_x - wall - pad_w];
    difference() {
        union() {
            cube([outer_x, outer_y, wall]);
            for (x = [0, outer_x - wall]) translate([x, 0, 0]) cube([wall, outer_y, wall_top]);
            translate([0, rear_y, 0]) cube([outer_x, rear_t, wall_top]);

            // plate guide pads, straight down over the full height
            for (x = rail_x)
                translate([x, 0, wall - 0.01]) cube([pad_w, pad_len, wall_top - wall + 0.01]);

            // side wall rails over the full height: same thickness as the plate
            // guide pads in both chambers, so the front pads need no support in the
            // print. In the drive chamber they also space the drives to the side screws.
            for (x = rail_x)
                translate([x, pad_len - 0.01, wall - 0.01])
                    cube([pad_w, rear_y - pad_len + 0.01, wall_top - wall + 0.01]);

            // shelves between drive levels, board floor
            if (levels > 1)
                for (l = [1 : levels - 1])
                    translate([wall - 0.01, slab_y0, lvl_floor(l) - shelf_t])
                        cube([inner_x + 0.02, inner_len + 0.01, shelf_t]);
            translate([wall - 0.01, slab_y0, sep_z0]) cube([inner_x + 0.02, inner_len + 0.01, wall]);

            // divider between the two bays
            translate([x_r - divider_t, slab_y0, wall - 0.01])
                cube([divider_t, inner_len + 0.01, sep_z0 - wall + 0.02]);

            // rear stops (the drives' far end): a step of the same height all the way to
            // the rear wall, so it prints as a plain extrusion
            for (l = [0 : levels - 1]) {
                translate([x_l, stop_y, lvl_floor(l) - 0.01]) cube([w_l, rear_y - stop_y + 0.01, stop_h]);
                translate([x_r, stop_y, lvl_floor(l) - 0.01]) cube([w_r, rear_y - stop_y + 0.01, stop_h]);
            }

            for (h = board_holes) standoff_pad(h);
            for (f = feet) foot_pad(f);
        }

        // plate grooves, same profile in both chambers
        for (x = [wall + pad_w - slot_d, outer_x - wall - pad_w])
            translate([x, lip_out, wall]) cube([slot_d, slot_w, wall_top - wall + 1]);

        // feet: M4 nut pocket from the inside (open at the top of the pad or the stop step),
        // closed at the bottom except for the hole for the foot's thread: the nut cannot fall through
        for (f = feet) {
            translate([f[0], f[1], wall + stop_h - nut_depth]) linear_extrude(nut_depth + 1) hex2d(nut_af + nut_fit);
            translate([f[0], f[1], -1]) cylinder(d = foot_hole_d, h = wall + stop_h - nut_depth + 2, $fn = 32);
        }

        // pilot holes for the standoff studs (through the pad and the floor)
        for (h = board_holes)
            translate([board_x0 + h[0], board_rear - h[1], sep_z0 - 1])
                cylinder(d = screw_pilot_d, h = wall + standoff_pad_h + 2);

        // inner pocket in the thick rear wall around the board edge and the I/O
        // connectors, so the rear wall is only `wall` thick there. It ends 1 mm
        // below the DC jack hole (they must not touch: that makes a non-manifold edge).
        pocket_top = io_z1 + min(3, dc_jack_gap - 1);
        translate([board_x0 - io_pocket_dx, rear_y - 1, board_z - 2])
            cube([board_w + 2 * io_pocket_dx, rear_t - wall + 1, pocket_top - (board_z - 2)]);

        // I/O opening and DC jack in the rear wall
        translate([board_x0 + io_x_off - io_clr, outer_y - wall - 1, io_z0])
            cube([io_w + 2 * io_clr, wall + 2, io_z1 - io_z0]);
        translate([outer_x - dc_jack_edge, outer_y + 1, dc_z]) rotate([90, 0, 0])
            cylinder(d = dc_jack_d, h = rear_t + 2);

        // drive side screws (through wall and spacer rail): left bay through the
        // left wall, right bay through the right wall
        for (l = [0 : levels - 1]) {
            for (p = d35_holes)
                translate([-1, y_d0 + p, lvl_floor(l) + d35_hole_off]) rotate([0, 90, 0])
                    cylinder(d = d35_screw_d, h = wall + pad_w + 2);
            for (p = d35_holes)
                translate([outer_x - wall - pad_w - 1, y_d0 + p, lvl_floor(l) + d35_hole_off])
                    rotate([0, 90, 0]) cylinder(d = d35_screw_d, h = wall + pad_w + 2);
        }

        // heat rise: large teardrop holes in the board chamber floor, beside the board
        if (rise_w >= rise_hole_d)
            for (x = [rise_x0, board_x0 + board_w + rise_gap])
                translate([x, slab_y0 + 12, sep_z0 - 0.05])
                    vent_z(rise_w, inner_len - 24, rise_hole_d, rise_hole_pitch, wall + 0.1, true);

        // heat rise between the drive levels: holes in the shelves behind the drives
        shelf_hy0 = stop_y + 3;
        shelf_hl  = rear_y - 3 - shelf_hy0;
        if (levels > 1 && shelf_hl >= rise_hole_d + 2)
            for (l = [1 : levels - 1], x = [[x_l + 2, w_l - 4], [x_r + 2, w_r - 4]])
                translate([x[0], shelf_hy0, lvl_floor(l) - shelf_t - 0.05])
                    vent_z(x[1], shelf_hl, rise_hole_d, rise_hole_pitch, shelf_t + stop_h + 0.1, true);   // also cuts the stop step above the shelf

        // side vents above each drive level
        for (l = [0 : levels - 1])
            for (x = [-1, outer_x - wall - pad_w - 1])
                translate([x, y_d0 + 40, lvl_floor(l) + 11])
                    vent_y(inner_len - 60, d35[2] + vclr - 15, vent_hole_d, vent_pitch, wall + pad_w + 2);
        // side vents of the board chamber
        for (x = [-1, outer_x - wall - pad_w - 1])
            translate([x, board_y0 + 20, sep_top + 8])
                vent_y(board_d - 40, wall_top - sep_top - 16, vent_hole_d, vent_pitch, wall + pad_w + 2);

        // power button, right wall near the front and top: a perfect circle
        if (button_mode == "knockout") {
            // ring groove from the outside, leaving a thin skin on the inside: the disc
            // is punched out after printing (the groove's outer edge is the hole)
            gd = wall + pad_w - button_web;
            translate([outer_x - gd, button_y, wall_top - button_dz]) rotate([0, 90, 0])
                difference() {
                    cylinder(d = button_hole_d, h = gd + 1, $fn = 120);
                    translate([0, 0, -1])
                        cylinder(d = button_hole_d - 2 * button_groove_w, h = gd + 3, $fn = 120);
                }
        } else {
            translate([outer_x - wall - pad_w - 1, button_y, wall_top - button_dz]) rotate([0, 90, 0])
                cylinder(d = button_hole_d, h = wall + pad_w + 2, $fn = 120);
        }

        // M4 screws holding the lid: front (through the side walls) and rear
        for (y = screw_ys)
            translate([-1, y, wall_top - lip_h / 2]) rotate([0, 90, 0])
                cylinder(d = screw_clear_d, h = outer_x + 2);
        for (x = [rear_screw_dx, outer_x - rear_screw_dx])
            translate([x, rear_y - 1, wall_top - lip_h / 2]) rotate([-90, 0, 0])
                cylinder(d = screw_clear_d, h = rear_t + 2);
    }

    if (button_mode == "membrane") button_membrane();
}
