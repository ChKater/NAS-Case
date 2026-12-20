// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Four feet, printed upside down (the face that touches the case on the bed), so the
// screw head recess opens upwards and nothing overhangs.
include <../config.scad>
use <../parts/foot.scad>

for (i = [0 : 3])
    translate([i * (foot_d + 4), 0, 0]) rotate([180, 0, 0]) foot();
