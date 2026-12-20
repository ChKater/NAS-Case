// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Dummy hardware for fit checks in the assembly preview (not printed).
include <../config.scad>

module ghost_board() {
    color("green", 0.6) cube([board_w, board_d, board_t]);
    color("silver", 0.6) translate([60, 60, board_t]) cube([50, 50, 30]);   // heatsink
}

// Drive lying flat, connector end at the front. Origin: front-left-bottom.
module ghost_drive(d) { color("orange", 0.7) cube([d[1], d[0], d[2]]); }
