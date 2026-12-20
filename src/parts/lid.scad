// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Removable top cover. A fin on all four sides locates it inside the walls
// (the front fin sits behind the front plate). M3 screws through the side walls
// (front) and through the rear wall fix it. Local Z = 0 is the underside of the
// plate; the fins point down. Starts behind the front plate so plate and lid can
// be removed independently.
include <../config.scad>
use <../lib/utils.scad>

module lid() {
    intersection() {
        translate([0, 0, -wall_top]) envelope(outer_x, total_z, outer_y, edge_r, face_r);
        lid_raw();
    }
}

module lid_raw() {
    lx0 = wall + pad_w + clearance;           // fins sit inside the side wall rails
    lx1 = outer_x - wall - pad_w - clearance;
    fin_y0 = pad_len + 0.3;
    ry1 = rear_y - clearance;               // rear fin outer face
    ry0 = ry1 - lip_t;
    fy0 = roof_y0;                          // front fin, right behind the front plate
    rear_xs = [rear_screw_dx, outer_x - rear_screw_dx];
    fan_cx = outer_x / 2;                   // fan centered on the lid
    fan_cy = (roof_y0 + outer_y) / 2;
    difference() {
        union() {
            translate([0, roof_y0, 0]) cube([outer_x, outer_y - roof_y0, lid_t]);
            // side fins
            for (x = [lx0, lx1 - lip_t])
                translate([x, fin_y0, -lip_h]) cube([lip_t, ry1 - fin_y0, lip_h + 0.01]);
            // rear fin and front fin
            translate([lx0, ry0, -lip_h]) cube([lx1 - lx0, lip_t, lip_h + 0.01]);
            translate([lx0, fy0, -lip_h]) cube([lx1 - lx0, lip_t, lip_h + 0.01]);
            // side screw bosses
            for (x = [lx0 + lip_t - 0.01, lx1 - lip_t - boss_d + 0.01])
                translate([x, screw_ys[0] - 6.5, -lip_h]) cube([boss_d, screw_ys[1] - screw_ys[0] + 13, lip_h + 0.01]);
            // rear screw bosses
            for (x = rear_xs)
                translate([x - 7, ry0 - boss_d + 0.01, -lip_h]) cube([14, boss_d, lip_h + 0.01]);
        }

        // M4 nut pockets in the bosses, open towards the inside (insert the nut with the lid
        // upside down), closed on the outside: the nut cannot fall through. The screw passes the
        // solid outer part with a clearance hole and threads into the nut.
        for (y = screw_ys) {
            xl = lx0 + lip_t + boss_d;                         // inner face of the left boss
            translate([xl - nut_depth, y, -lip_h / 2]) rotate([90, 0, 90])
                linear_extrude(nut_depth + 1) hex2d(nut_af + nut_fit);
            translate([lx0 - 1, y, -lip_h / 2]) rotate([0, 90, 0])
                cylinder(d = screw_clear_d, h = xl - nut_depth - lx0 + 1.5, $fn = 32);
            xr = lx1 - lip_t - boss_d;                         // inner face of the right boss
            translate([xr - 1, y, -lip_h / 2]) rotate([90, 0, 90])
                linear_extrude(nut_depth + 1) hex2d(nut_af + nut_fit);
            translate([lx1 + 1, y, -lip_h / 2]) rotate([0, -90, 0])
                cylinder(d = screw_clear_d, h = lx1 - xr - nut_depth + 1.5, $fn = 32);
        }
        // rear bosses: pocket open towards the front
        for (x = rear_xs) {
            yf = ry0 - boss_d;                                 // front face of the rear boss
            translate([x, yf - 1, -lip_h / 2]) rotate([-90, 0, 0])
                linear_extrude(nut_depth + 1) hex2d(nut_af + nut_fit);
            translate([x, outer_y + 1, -lip_h / 2]) rotate([90, 0, 0])
                cylinder(d = screw_clear_d, h = outer_y + 1 - (yf + nut_depth) + 0.5, $fn = 32);
        }

        // small vent holes over the board, but not under the fan
        translate([0, 0, -1]) linear_extrude(lid_t + 2)
            difference() {
                translate([wall + 10, board_y0 + 10]) hole_grid(inner_x - 20, board_d - 20, vent_hole_d, vent_pitch);
                translate([fan_cx - fan_keep / 2, fan_cy - fan_keep / 2]) square(fan_keep);
            }

        // fan opening with a finger-guard grill
        translate([0, 0, -1]) linear_extrude(lid_t + 2)
            intersection() {
                translate([fan_cx, fan_cy]) circle(d = fan_opening, $fn = 120);
                translate([fan_cx - fan_opening / 2, fan_cy - fan_opening / 2])
                    hole_grid(fan_opening, fan_opening, fan_grill_d, fan_grill_pitch);
            }

        // 120 mm fan mounting holes
        for (dx = [-1, 1], dy = [-1, 1])
            translate([fan_cx + dx * fan_pitch / 2, fan_cy + dy * fan_pitch / 2, -1])
                cylinder(d = fan_screw_d, h = lid_t + 2);
    }
}
