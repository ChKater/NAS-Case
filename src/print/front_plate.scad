// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Printed flat, inner face down: the handle stands up from the plate and
// its sloped underside needs no supports.
include <../config.scad>
use <../parts/front_plate.scad>

translate([0, 0, plate_t]) rotate([-90, 0, 0]) front_plate();
