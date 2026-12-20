// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Reusable helpers: ventilation holes in a staggered (hex) grid.

// 2D pattern of holes filling the rectangle [0, w] x [0, h]. With tear = true the
// holes are teardrops with the point towards -y (the "up" direction when the body
// is printed on its rear wall), so even large holes print without supports.
module hole_grid(w, h, d, pitch, tear = false) {
    ex  = tear ? 0.21 * d : 0;           // the tip reaches 0.71 d below the centre
    nx0 = floor((w - d - pitch / 2) / pitch) + 1;
    // strips too narrow for a full half-pitch stagger get a single column with
    // whatever stagger fits
    s   = nx0 >= 1 ? pitch / 2 : max(0, min(pitch / 2, w - d));
    nx  = max(nx0, 1);
    rp  = sqrt(pitch * pitch - s * s);   // = 0.866 * pitch for a regular hex grid
    ny  = floor((h - ex - d) / rp) + 1;
    mx  = (w - ((nx - 1) * pitch + s + d)) / 2;
    my  = (h - ex - ((ny - 1) * rp + d)) / 2 + ex;
    if (w >= d && ny > 0)
        for (r = [0 : ny - 1], c = [0 : nx - 1])
            translate([mx + d / 2 + c * pitch + (r % 2) * s, my + d / 2 + r * rp]) {
                if (tear)
                    hull() {
                        circle(d = d, $fn = 24);
                        translate([0, -d / 2 * 1.42]) square(0.01, center = true);
                    }
                else
                    circle(d = d, $fn = 16);
            }
}

// Holes through a wall whose normal is Y. Region: x in [0, length], z in [0, height],
// cut through y in [0, depth].
module vent_x(length, height, d, pitch, depth) {
    translate([0, depth, 0]) rotate([90, 0, 0]) linear_extrude(depth) hole_grid(length, height, d, pitch);
}

// Holes through a wall whose normal is X. Region: y in [0, length], z in [0, height],
// cut through x in [0, depth].
module vent_y(length, height, d, pitch, depth) {
    rotate([90, 0, 90]) linear_extrude(depth) hole_grid(length, height, d, pitch);
}

// Holes through a wall whose normal is Z. Region: x in [0, length_x], y in [0, length_y],
// cut through z in [0, depth].
module vent_z(length_x, length_y, d, pitch, depth, tear = false) {
    linear_extrude(depth) hole_grid(length_x, length_y, d, pitch, tear);
}

// ---- rounded outer shape ----

// 2D rounded rectangle [0, w] x [0, h]. The two top corners are rounded with radius r
// like the bottom ones, but the outermost 45 degrees of the top arc are replaced by the
// tangent line at 45 degrees. When the top face lies on the print bed (the lid), no part
// of the edge then leans out more than 45 degrees, so it prints without supports.
module rrect2d(w, h, r) {
    c = (1 - cos(45)) * 2 * r;                 // the tangent line meets the top face this far in
    hull() {
        for (x = [r, w - r]) translate([x, r]) circle(r = r, $fn = 48);
        for (x = [r, w - r])
            intersection() {
                translate([x, h - r]) circle(r = r, $fn = 48);
                translate([x - r, h - 2 * r]) square([2 * r, r + sin(45) * r]);   // up to the 45 degree point
            }
        for (x = [c, w - c]) translate([x - 0.005, h - 0.01]) square(0.01);
    }
}

// Extrudes a 2D shape in the XZ plane along Y from y0 to y1.
module extrude_y(y0, y1) {
    translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();
}

// Outer envelope of the case: the four long edges (along Y) have radius r (top
// corners with the 45 degree tangent, see rrect2d), the rear face perimeter has a
// plain round of radius rr. The front end stays flat. Intersect parts with it to
// round their outer edges.
module envelope(w, h, len, r, rr, y0 = -1) {
    n = 8;
    hull() {
        extrude_y(y0, len - rr) rrect2d(w, h, r);
        for (k = [1 : n]) {
            a = 90 * k / n;
            i = rr * (1 - cos(a));
            y = len - rr + rr * sin(a);
            extrude_y(y - 0.01, y) offset(r = -i) rrect2d(w, h, r);
        }
    }
}

// Hexagon for a nut pocket, `af` = across flats. Flats at +-v (top and bottom), vertices
// along +-u, so the flat roof only bridges one hexagon side (one hexagon side) when printed.
module hex2d(af) {
    R = af / (2 * cos(30));
    polygon([for (a = [0 : 60 : 300]) [R * cos(a), R * sin(a)]]);
}
