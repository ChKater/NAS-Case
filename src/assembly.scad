// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Assembly preview (not for printing). Open in OpenSCAD and press F5.
include <config.scad>
use <parts/body.scad>
use <parts/lid.scad>
use <parts/front_plate.scad>
use <parts/foot.scad>
use <lib/ghosts.scad>

show_hardware = true;
show_lid      = true;
show_front    = true;
show_feet     = true;
lid_lift      = 0;       // raise the lid
plate_lift    = 0;       // raise the front plate out of its grooves
section_x     = -1;      // >= 0: cut away everything right of this X

module assembly() {
    body();
    if (show_lid)   translate([0, 0, wall_top + lid_lift]) lid();
    if (show_front) translate([plate_x0, fp_y, wall + plate_lift]) front_plate();
    if (show_feet)  for (f = feet) translate([f[0], f[1], 0]) foot();

    if (show_hardware) {
        translate([board_x0, board_y0, board_z]) ghost_board();
        for (l = [0 : levels - 1]) {
            translate([x_l + bay_clr / 2, y_d0, lvl_floor(l)]) ghost_drive(d35);
            translate([x_r + w_r - d35[1] - bay_clr / 2, y_d0, lvl_floor(l)]) ghost_drive(d35);
        }
    }
}

difference() {
    assembly();
    if (section_x >= 0) translate([section_x, -50, -50]) cube([400, 500, 500]);
}
