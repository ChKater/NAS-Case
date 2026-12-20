// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Printed upside down (fins pointing up).
include <../config.scad>
use <../parts/lid.scad>

translate([0, outer_y, lid_t]) rotate([180, 0, 0]) lid();
