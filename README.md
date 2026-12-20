# NAS-Case

Parametric, 3D-printable two-chamber NAS case written in [OpenSCAD](https://openscad.org) for the Bambu Lab P1S (256 × 256 × 256 mm build volume).

![Assembly](docs/assembly-closed.png)

## Concept

| Chamber | Contents |
| --- | --- |
| **Top** | ASRock J4105-ITX (Mini-ITX) on **brass hex standoffs** (M3 male-female) that screw into low printed pads on the board floor. The rear wall is solid, as thick as the side walls, and carries the I/O opening plus the pico PSU DC jack hole above it. |
| **Bottom** | Two drive levels. Each level holds two 3.5" bays side by side: **4 × 3.5"**. 2.5" drives go into the 3.5" bays on adapter brackets. Drives lie flat with their connectors facing the front and are fixed with **screws from one side each** through the side wall (left bays through the left wall, right bays through the right wall). |

An open **cable well** behind the front plate connects both chambers, so the SATA and power cables run from the board straight down to the drive connectors. Large teardrop holes let heat rise from the drive chamber into the board chamber (`rise_hole_d`, `rise_hole_pitch`): two columns in the board chamber floor, one on each side of the board, and a row in the shelf between the two drive levels, in the free space behind the drives. The teardrop shape (point towards the front) keeps them printable without supports.

The **top lid** and the **front plate** are removable independently:

- **Front plate:** slides into grooves from the top, no tools. The top strip and a handle ledge are as wide as the whole case, flush with the side walls and the lid. Hook your fingers under the ledge to lift the plate out. Only the back 2 mm of the handle are cut away at each end, so the plate still slides down past the front faces of the walls.
- **Lid:** a fin on all four sides locates it inside the walls. 6 × M4 screws hold it: 4 through the side walls at the front and 2 through the rear wall. Remove them and lift the lid off. The walls are tall enough that the rear fin clears the DC jack nut (`dc_nut_d`, `dc_nut_clr`).

Outer size **219.2 × 210.9 × 177.7 mm** (185.7 mm tall on the printed feet). Each drive level is 32.5 mm high: a 26.1 mm 3.5" drive plus 6.4 mm headroom (`vclr`: 1.4 mm tolerance and 5 mm for airflow above the drive). The plate guide pads run straight down on both sides in the top and the bottom chamber. The two 3.5" lanes sit between them, so the drive bays set the width (the board alone would need about 187 mm). A spacer rail along each drive-chamber wall fills the gap between wall and drive, so the side screws still reach.

![Exploded view](docs/assembly-open.png)

## Parts to print

| File | Part | Orientation (already applied in `src/print/`) |
| --- | --- | --- |
| `body` | Body | on its rear wall, no supports (walls, shelves, drive stops and the teardrop standoff pads are vertical extrusions) |
| `lid` | Top lid | upside down (fins up) |
| `feet` | 4 feet, printed in one go | upside down (the face that touches the case on the bed), nothing overhangs |
| `front_plate` | Front plate with handle | flat, inner face down (the handle stands up, sloped underside, no supports) |

PETG or ASA (drives and the CPU heat the case; avoid PLA), 0.4 mm nozzle, 0.2 mm layers, 4+ walls.

The biggest parts are about 219 × 211 × 175 mm, so you need a build volume of at least about 220 × 215 × 215 mm: the Bambu Lab P1S (256 mm) is fine, a 180 mm printer such as the A1 mini is not (the parts would have to be split).

## Hardware needed

- 4 × M3 brass hex standoffs, male-female, with a 6 mm stud: hex body 6 mm (default), 8, 10, 12 or 15 mm (`standoff_len` in `src/config.scad`; the board height and the whole case height follow). The stud screws into a 2.6 mm pilot hole in the printed pad (self-tapping, or use an M3 heat-set insert). 4 × M3 × 5–6 screws fix the board on the female end.
- 6 × M4 × 16 screws and 6 × M4 nuts for the lid (2 per side wall, 2 through the rear wall): the screws pass the 5.4 mm wall, a small gap, the lid fin and a solid end wall, and thread into the nuts in the lid bosses
- 4 × M4 nuts and 4 × M4 × 12 screws (socket or button head) for the printed feet, see "Feet and nut pockets"
- 2 × #6-32 × 3/8" (≈ 9.5 mm) screws per drive, through the side wall and spacer rail (≈ 3.4 mm penetration); 2.5" drives on an adapter use the adapter's 3.5" holes
- pico PSU DC jack with panel nut (hole Ø 11.8 mm)
- power button, 12 mm thread (see "Power button")
- optional: one 120 mm case fan (up to 38 mm thick) and 4 case-fan screws (4.5 mm holes)

## Assembly

1. Screw the brass standoffs into the pads, then screw the board onto them (lid off).
2. Lift out the front plate, slide the drives in from the front (connector end first) until the side holes line up with the holes in the wall, and screw them in.
3. Plug the cables in through the cable well and route them up along the front to the board.
4. Drop the front plate back in and put the lid on (nuts already in the lid bosses), then fix it with the six M4 screws.
5. Screw the printed feet on from below (M4 × 12 screws into the nuts in the floor).

## Usage

Requires OpenSCAD and Python 3.

**Recommended: a newer OpenSCAD with the Manifold backend.** The OpenSCAD in most Linux distributions (2021.01) uses the CGAL backend, which takes about 4 minutes for all parts. The development snapshots from <https://files.openscad.org/snapshots/> support `--backend=manifold`, which builds everything in about 2 seconds. For example:

```sh
mkdir -p ~/.local/opt/openscad ~/.local/bin
curl -L -o ~/.local/opt/openscad/OpenSCAD.AppImage \
  https://files.openscad.org/snapshots/OpenSCAD-2026.12.19-x86_64.AppImage
chmod +x ~/.local/opt/openscad/OpenSCAD.AppImage
ln -sf ~/.local/opt/openscad/OpenSCAD.AppImage ~/.local/bin/openscad-nightly
```

The Makefile uses `openscad-nightly` with `--backend=manifold` when it exists and falls back to the system `openscad` otherwise. Override with `make OPENSCAD=/path/to/openscad`.

```sh
make          # export all parts to stl/ and verify they fit the print bed
make info     # show which OpenSCAD and backend are used
make images   # regenerate docs/*.png (needs a display)
make clean
```

Open `src/assembly.scad` for the full preview. Useful overrides: `lid_lift`, `plate_lift`, `section_x`, `show_hardware`, `show_lid`, `show_front`.

```
src/
  config.scad      all parameters
  lib/             helpers and dummy hardware for the preview
  parts/           one module per physical part
  print/           print-oriented entry points (these are exported)
  assembly.scad    full preview
scripts/check_fit.py   checks exported STLs against the P1S build volume
```

## GitHub Actions: STL files built for you

`.github/workflows/build-stl.yml` builds the STL files on GitHub and runs the fit check (`make`), using the latest OpenSCAD snapshot with the Manifold backend (the whole build takes seconds):

- **Every push to `main` and every pull request:** the four STL files (`body`, `lid`, `front_plate`, `feet`) are available as a download called `stl-files` on the workflow run page (Actions tab).
- **When you publish a release:** the STL files are attached to the release automatically. Create the release on GitHub (Releases → Draft a new release → Publish) and the workflow adds the files a minute later.
- **Manually:** Actions → "Build STL files" → Run workflow.

The workflow fails if a part no longer fits the P1S build volume. The STL files are not committed to the repository (`stl/` is in `.gitignore`).

## Feet and nut pockets

**Feet:** four M4 holes (4.5 mm) in the floor with a hex nut pocket above each, at the corners (`feet` positions, `foot_inset_x`, `foot_y_front`, `foot_y_rear` in `src/config.scad`). Insert an M4 nut from the inside (the front plate off for the two front feet; the rear ones sit under the stop step behind the drives, so insert their nuts before the drives go in). The nut sits in a pocket with a solid floor except for the 4.5 mm hole, so it cannot fall through; an M4 screw goes up from below through the printed foot and the floor hole into it. The front pads are teardrop-shaped (steep underside), so they print without supports.

**Printed feet** (`src/parts/foot.scad`, printed 4 at a time as `feet.stl`): 18 mm diameter, 8 mm high, chamfered, with a 4.5 mm hole and a 7.6 × 4.4 mm recess on the underside for the head of an M4 × 12 screw (`foot_d`, `foot_h`, `foot_head_d`, `foot_head_h`). The case stands 8 mm higher on them (total 185.7 mm). Print in PETG or TPU, or glue a self-adhesive rubber pad under each foot; the screw head recess stays free.

**Lid:** the six screw positions have hex nut pockets in the bosses instead of self-tapping holes. The pocket is open towards the inside (insert the nut with the lid upside down) and closed on the outside, so the nut cannot fall through; the screw passes the solid outer wall and threads into the nut. Pocket size for M4: `nut_af` (7 mm across flats), `nut_t` (3.2 mm), `nut_fit` (0.4 mm clearance). The lid screw holes in the case walls are 4.5 mm (`screw_clear_d`).

## Rear wall, drive stops and side walls

The side walls and the rear wall are 5.4 mm thick (wall + guide pad) in both chambers, and the guide pads of the front plate continue as a full-height rail along each side. Around the board edge and the I/O connectors the rear wall has an inner pocket, so it is only 2.4 mm thick there and the ports are not recessed deeper than before. The rear stop of the drives is a 4 mm high step that runs from the end of the drive to the rear wall, so it prints as a plain extrusion without supports. The teardrop holes in the shelf also cut through that step.

## Rounded edges

The four long edges of the case (along the depth) have a 6 mm radius (`edge_r`), the rear face perimeter a 2 mm radius (`face_r`). On the two top edges the outermost 45° of the arc are replaced by the tangent line at 45°: the lid prints top face down, and a smooth fillet tangent to the bed would overhang up to 90° in its first layers (the slicer would add supports under the left and right edges). With the 45° lead-in nothing on those edges leans out more than 45°. Body, lid and the plate's top strip and handle share one rounded outline, so everything stays flush. The long edges are part of the extruded profile, so they cost nothing in print quality; the small rear radius is on the print bed, so it is kept small. `edge_r` is limited by the wall thickness (an assert checks it; 6 mm leaves 1.2–1.6 mm of wall at the lid and the floor).

## Lid fan

The lid takes a **120 mm fan**, centered under it. Case-fan screws go through the lid from the top and thread into the fan frame. The lid has the 105 mm mounting hole pattern (4 × 4.5 mm holes) and a 116 mm opening with a finger-guard grill. The board chamber is 20 mm taller than the board alone needs (`upper_extra` in `src/config.scad`), so a 120 mm fan up to 38 mm thick clears the board and the heatsink. The small vent holes stay outside the fan footprint.

## Power button

A 12 mm hole for the power button (12.2 mm with print tolerance) sits in the right wall, 24 mm from the front and 27 mm below the top of the walls (`button_d`, `button_y`, `button_dz` in `src/config.scad`). It is a perfect circle. The inside keeps a clear radius of 14 mm and 25 mm depth for the nut and button body; nothing in the body or the lid comes within that zone. The panel is 5.4 mm thick there (wall + rail), so check that your button thread is long enough.

**Printing without supports (`button_mode` in `src/config.scad`):** the hole is horizontal in a vertical wall (the case prints on its rear wall), so the top arch of an open round hole would need supports. The default `"knockout"` mode prints the hole **solid**: a disc inside a 0.5 mm ring groove that leaves a 0.8 mm skin on the inside. The slicer sees no hole, so no support is generated. After printing, punch the disc out from the outside with a small screwdriver or a 10 mm punch/drill bit; the hole's edge is the outer edge of the groove (12.2 mm). Clean it with a round file. The ring groove is visible on the outside until then; a button flange of about 14 mm covers it. Alternatives: `"membrane"` (open hole with a thin break-away membrane across its upper part) and `"open"` (plain open hole, needs supports).

## Ventilation

Round holes (`vent_hole_d`, `vent_pitch` in `src/config.scad`) in a staggered grid: front plate, lid, and the side walls of both chambers. The rear wall stays solid.

## Things to verify before the first print

- **Mounting holes:** `board_holes` uses the standard Mini-ITX pattern. Check it against the J4105-ITX manual.
- **I/O opening:** based on the standard 158.75 mm opening, 38 mm high. Compare with your board's connector stack. The top chamber height follows from it (I/O opening + DC jack above it).
- **Drive screw holes:** 3.5" side holes at 28.5 / 130.1 mm from the connector end, 6.35 mm above the PCB face (SFF-8301). Measure your drives, and your 2.5" adapter if you use one.
- **SATA port position:** `well_depth` (28 mm) is the width of the cable well. The well spans the full width, so the cables can come from any side of the board.
- **Tolerances:** print the front plate first to test the groove fit; adjust `clearance` / `plate_slack`.

## Status

All parts are modelled and fit-checked in the preview (no overlaps between the parts, the board, the drives, a fan and the DC jack nut), and every STL is a valid solid. **Nothing has been test-printed yet**, so expect to adjust tolerances (`clearance`, `plate_slack`, `nut_fit`, `bay_clr`) after the first prints. Please open an issue with photos if something does not fit.

## Created with an AI agent

The files in this repository (the OpenSCAD design in `src/`, the Makefile, the scripts, the GitHub Actions workflow, the preview images and this documentation) were created with the help of an AI coding agent (an AI assistant in VS Code, GitHub Copilot), working in a long conversation with the author. The author described the requirements, made the design decisions and reviewed the results; the agent wrote the code and the documentation, ran the builds and the geometry checks, and suggested design options.

## License

Copyright (c) 2026 Christian Kater. Two licenses, depending on the kind of file (details in [LICENSE](LICENSE)):

- **The design** (OpenSCAD files in `src/`, the STL files built from them, the images in `docs/` and this documentation): [Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)](https://creativecommons.org/licenses/by-sa/4.0/). You may use, print, sell prints of, modify and redistribute it, also commercially, if you give credit and share your modified version under the same license. Suggested credit: *"NAS-Case" by Christian Kater, CC BY-SA 4.0.*
- **The tooling** (Makefile, `scripts/`, `.github/`): [MIT License](LICENSES/MIT.txt).

The full license texts are in the [LICENSES](LICENSES) folder. The design is provided as is, without warranty: check the dimensions against your own hardware before printing.
