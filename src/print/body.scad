// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Printed on its rear wall: no supports needed.
include <../config.scad>
use <../parts/body.scad>

translate([0, 0, outer_y]) rotate([-90, 0, 0]) body();
