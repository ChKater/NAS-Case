# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Christian Kater
# Prefer a newer OpenSCAD (e.g. the AppImage installed as `openscad-nightly`) and use
# its Manifold backend: seconds instead of minutes. Falls back to the system OpenSCAD
# (CGAL, slow). Override with `make OPENSCAD=/path/to/openscad`.
ifndef OPENSCAD
OPENSCAD := $(shell command -v openscad-nightly 2>/dev/null || echo openscad)
endif
BACKEND  := $(shell $(OPENSCAD) --help 2>&1 | grep -qi manifold && echo --backend=manifold)
PARTS    := body lid front_plate feet
STLS     := $(PARTS:%=stl/%.stl)
SRC      := src/config.scad $(wildcard src/lib/*.scad src/parts/*.scad)
CAM      := --autocenter --viewall --imgsize=1400,900

.PHONY: all check images info clean
all: check

stl/%.stl: src/print/%.scad $(SRC)
	@mkdir -p $(@D)
	$(OPENSCAD) $(BACKEND) -o $@ $<

# Export all parts and verify they fit the P1S build volume.
check: $(STLS)
	python3 scripts/check_fit.py $(STLS)

# Preview images for the README (needs a display for OpenSCAD's PNG export).
images: $(SRC) src/assembly.scad
	@mkdir -p docs
	$(OPENSCAD) $(BACKEND) -o docs/assembly-closed.png $(CAM) --camera=0,0,0,62,0,28,600 src/assembly.scad
	$(OPENSCAD) $(BACKEND) -o docs/assembly-open.png $(CAM) --camera=0,0,0,62,0,28,600 \
		-D lid_lift=50 -D plate_lift=70 src/assembly.scad
	$(OPENSCAD) $(BACKEND) -o docs/assembly-section.png $(CAM) --camera=0,0,0,62,0,28,600 \
		-D section_x=91 src/assembly.scad

# Show which OpenSCAD and backend are used.
info:
	@echo "OpenSCAD: $(OPENSCAD)"; $(OPENSCAD) --version; echo "backend flag: $(or $(BACKEND),(default))"

clean:
	rm -f stl/*.stl
