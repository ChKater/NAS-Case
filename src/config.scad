// SPDX-License-Identifier: CC-BY-SA-4.0
// Copyright (c) 2026 Christian Kater
// Central configuration for the NAS case. All dimensions in mm.
//
// Coordinate system (assembled case): X = width, Y = depth (front = 0,
// rear = outer_y), Z = up. Parts:
//   body        : floor, side walls, solid rear wall (I/O opening, DC jack),
//                 drive levels at the bottom, mainboard standoffs on top
//   lid         : removable top cover, located by fins, fixed by side screws
//   front_plate : slides into grooves from the top
//
// The board chamber is on top, the drives lie flat below it with their
// connectors facing the front. An open cable well behind the front plate
// connects the two chambers.

/* [Print] */
bed       = [256, 256, 256];   // Bambu Lab P1S
wall      = 2.4;               // 6 x 0.4 mm lines
clearance = 0.3;               // gap between mating parts
$fn       = 48;

/* [Mainboard: ASRock J4105-ITX, Mini-ITX] */
board_w = 170;
board_d = 170;
board_t = 1.6;
// [x from left edge seen from the front, y from the I/O edge].
// Standard Mini-ITX pattern - verify against the board manual before printing.
board_holes = [[6.35, 10.16], [163.83, 10.16], [6.35, 165.1], [163.83, 165.1]];
// Brass hex standoffs, M3 male-female: hex body length 6 / 8 / 10 / 12 / 15 mm plus a 6 mm stud.
// The stud screws into a low printed pad on the board floor; the board is screwed onto the female end.
standoff_len   = 6;            // hex body length (6, 8, 10, 12 or 15)
standoff_stud  = 6;            // male stud length
standoff_pad_h = 3;            // printed pad under each standoff
standoff_pad_d = 8;            // a bit more than the 5.5 mm hex standoff
standoff_pad_slope = 25;       // underside slope of the pad in the print, degrees from vertical (slicers allow ~30)
screw_pilot_d  = 2.6;          // M3 self-tapping into plastic
board_margin_x = 4;            // gap between board and side walls
board_front_gap = 4;           // floor strip in front of the board
pcb_to_wall    = 1.5;          // PCB rear edge to inner face of the rear wall

/* [I/O opening and DC jack in the rear wall] */
io_w         = 158.75;
io_h         = 38;             // tallest connector stack is ~31 mm
io_x_off     = (board_w - io_w) / 2;
io_below_pcb = 2.5;            // opening starts this far below the PCB top
io_clr       = 0.5;
dc_jack_d      = 11.8;         // pico PSU DC jack, panel mount
dc_jack_gap    = 8;            // space between I/O opening and jack hole
dc_jack_edge   = 30;           // jack axis distance from the right outer edge
dc_jack_margin = 3;            // space above the jack hole
dc_nut_d       = 16;           // jack nut / flange diameter inside the rear wall
dc_nut_clr     = 2;            // clearance between nut and the lid's rear fin

/* [Drives: 3.5" bays, lie flat, connector end facing the front. [length, width, height]] */
// 2.5" drives go into the 3.5" bays on adapter brackets.
d35 = [147.0, 101.6, 26.1];
// Side screw holes, measured from the connector end and from the PCB face (down).
// #6-32 (SFF-8301) - verify before printing.
d35_holes = [28.5, 130.1];  d35_hole_off = 6.35;  d35_screw_d = 3.8;
levels    = 2;                 // each level: two 3.5" bays side by side (4 drives in total)
bay_clr   = 1.4;               // total side clearance; the side screw pulls the drive to the wall
vclr      = 6.4;               // headroom above a 3.5" drive: 1.4 mm tolerance + 5 mm for airflow
divider_t = wall;
shelf_t   = wall;
stop_h    = 4;                 // rear stop of the drives: a step this high, running to the rear wall
well_depth = 28;               // open cable well between front plate and drives

/* [Front plate and grooves] */
plate_t     = 3;
lip_out     = 1.6;
slot_w      = plate_t + 0.4;
lip_in      = 2;
pad_w       = 3;               // guide pad width on each side wall
slot_d      = 2;               // plate edge engagement
plate_slack = 0.2;
pad_len     = lip_out + slot_w + lip_in;
handle_d    = 14;              // handle depth in front of the plate
handle_h    = 18;              // handle height; the underside slopes at 45 degrees
handle_top  = 4;               // handle front face height

/* [Lid] */
lid_t    = 3;
lip_h    = 12;
lip_t    = wall;
boss_d   = 5.5;                // M4 nut pocket 3.5 mm deep + 2 mm solid end wall
screw_clear_d = 4.5;           // M4 clearance (lid screws through the case walls and the lid)
screw_ys = [16, 28];           // M4 side screws, over the cable well in front of the board
rear_screw_dx = 40;            // M3 rear screws, distance from the left/right outer edge

/* [Heat rise from the drive chamber into the board chamber] */
// Large teardrop holes (printable without supports) in the board chamber floor on
// both sides of the board, and in the shelf between the drive levels behind the drives.
rise_hole_d     = 10;
rise_hole_pitch = 12;
rise_gap        = 2;           // clearance to the side wall and to the board edge

/* [Lid fan: 120 mm, mounted under the lid, centered] */
fan_opening   = 116;           // opening in the lid (120 mm fan)
fan_pitch     = 105;           // mounting hole spacing
fan_screw_d   = 4.5;           // case-fan screws thread into the fan frame from the lid side
fan_grill_d   = 7;             // finger guard: hex grid of round holes inside the opening
fan_grill_pitch = 8.5;
fan_keep      = 122;           // no small vent holes inside this square around the fan
upper_extra   = 20;            // extra height of the board chamber (room for the fan)

/* [Power button, in the right side wall] */
button_d    = 12;              // button thread diameter
button_hole_d = button_d + 0.2; // printed hole, with tolerance
button_clear = 14;             // free radius needed inside around the hole (nut and button body)
// How the hole is printed (it is a horizontal hole in a vertical wall, so its top arch would need supports):
//   "knockout": the hole is printed solid, as a disc inside a thin ring groove; punch it out after
//               printing. The slicer sees no hole at all, so no support is generated.
//   "membrane": open hole with a thin break-away membrane across its upper part.
//   "open":     plain open hole (needs supports or a bridge).
button_mode        = "knockout";
button_groove_w    = 0.5;      // knockout: width of the ring groove (the hole's outer edge is the groove's outer edge)
button_web         = 0.8;      // knockout: thickness of the skin that holds the disc (4 layers at 0.2 mm)
button_breakaway_t = 0.6;      // membrane mode: thickness (3 layers at 0.2 mm)
button_y    = 24;              // distance from the front
button_dz   = 27;              // hole centre below the top of the walls: clears the lid fin and its bosses

/* [Rounded edges] */
edge_r = 6;                    // the four long edges (along the depth)
face_r = 2;                    // rear face perimeter (small: it is on the print bed)

/* [M4 nut pockets (lid) and feet] */
nut_af   = 7;                  // M4 nut, across flats
nut_t    = 3.2;                // M4 nut thickness
nut_fit  = 0.4;                // clearance of the pocket around the nut
nut_depth = nut_t + 0.3;       // pocket depth
foot_hole_d   = 4.5;           // hole for the M4 thread of a foot
foot_pad_d    = 16;            // pad around the nut pocket on the floor
foot_d        = 18;            // printed foot: diameter (fits inside the rounded bottom corner)
foot_h        = 8;             // printed foot: height
foot_head_d   = 7.6;           // recess for an M4 socket / button head screw (head 7 mm)
foot_head_h   = 4.4;           // recess depth (head 4 mm)
foot_inset_x  = 15;            // foot axis from the left/right outer edge
foot_y_front  = 14;            // front feet: distance from the front (in the open cable well)
foot_y_rear   = 16;            // rear feet: distance from the inner face of the rear wall

/* [Ventilation] */
vent_hole_d = 2.5;              // round ventilation holes in a staggered grid
vent_pitch  = 5.7;               // ~2x the hole density of an 8 mm pitch

// ---------- derived ----------
// x: the plate guide pads run straight down in both chambers, so the drive
// lanes sit between them; spacer rails along the drive chamber walls fill the gap
w_l     = d35[1] + bay_clr;                  // lane width of one 3.5" bay
inner_x = max(board_w + 2 * board_margin_x, 2 * w_l + divider_t + 2 * pad_w);
outer_x = inner_x + 2 * wall;
w_r     = inner_x - 2 * pad_w - w_l - divider_t;   // right bay (spare width, if any, goes here)
x_l     = wall + pad_w;                      // left bay start
x_r     = x_l + w_l + divider_t;             // right bay start
board_x0 = (outer_x - board_w) / 2;
rise_x0  = wall + pad_w + rise_gap;            // free floor strip beside the board, clear of the spacer rails
rise_w   = board_x0 - rise_x0 - rise_gap;

// y
fp_y     = lip_out + plate_slack;            // front plate outer face
fp_in    = fp_y + plate_t;
roof_y0  = lip_out + slot_w;                 // lid starts behind the plate
slab_y0  = roof_y0 + well_depth;             // shelves and floor of the board chamber start here
y_d0     = slab_y0 + 0.5;                    // drive connector face
board_y0 = slab_y0 + board_front_gap;
board_rear = board_y0 + board_d;
outer_y  = board_rear + pcb_to_wall + wall;      // pcb_to_wall is measured to the thin part of the rear wall
rear_t   = wall + pad_w;                         // rear wall thickness = side wall thickness
rear_y   = outer_y - rear_t;                     // inner face of the thick rear wall
feet     = [[foot_inset_x, foot_y_front], [outer_x - foot_inset_x, foot_y_front],
            [foot_inset_x, rear_y - foot_y_rear], [outer_x - foot_inset_x, rear_y - foot_y_rear]];
io_pocket_dx = 3;                                // the inner pocket around the board edge is this much wider than the board

// z
function lvl_floor(l) = wall + l * (d35[2] + vclr + shelf_t);
sep_z0  = wall + levels * (d35[2] + vclr) + (levels - 1) * shelf_t;   // underside of the board floor
sep_top = sep_z0 + wall;
board_z = sep_top + standoff_pad_h + standoff_len;   // PCB underside
board_top = board_z + board_t;
io_z0 = board_top - io_below_pcb - io_clr;
io_z1 = io_z0 + io_h + 2 * io_clr;
dc_z  = io_z1 + dc_jack_gap + dc_jack_d / 2;
// the lid's rear fin (lip_h tall) must clear the jack nut
wall_top = max(dc_z + dc_jack_d / 2 + dc_jack_margin, dc_z + dc_nut_d / 2 + dc_nut_clr + lip_h) + upper_extra;
total_z  = wall_top + lid_t;

// front plate
plate_x0 = wall + pad_w - slot_d + 0.25;
plate_w  = inner_x - 2 * (pad_w - slot_d) - 0.5;
plate_h  = total_z - wall;                   // reaches the top of the lid

assert(w_r >= w_l, "drive bays do not fit");
assert(button_mode == "knockout" || button_mode == "membrane" || button_mode == "open", "button_mode must be knockout, membrane or open");
assert(len(search(standoff_len, [6, 8, 10, 12, 15])) > 0, "standoff_len must be 6, 8, 10, 12 or 15");
// the rounding must leave the side walls thick enough at the lid and at the floor
top_inset = edge_r > lid_t ? edge_r - sqrt(edge_r * edge_r - (edge_r - lid_t) * (edge_r - lid_t)) : 0;
bot_inset = edge_r > wall  ? edge_r - sqrt(edge_r * edge_r - (edge_r - wall)  * (edge_r - wall))  : 0;
assert(wall - max(top_inset, bot_inset) >= 1.1, "edge_r is too large for the wall thickness");
assert(outer_x <= bed[0] && outer_y <= bed[1] && total_z <= bed[2], "case exceeds the build volume");
