#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Christian Kater
"""Verify that STL files fit the Bambu Lab P1S build volume (256 x 256 x 256 mm)."""
import re
import sys
from collections.abc import Sequence
from typing import Final

BED: Final[tuple[float, float, float]] = (256.0, 256.0, 256.0)
VERTEX: Final[re.Pattern[str]] = re.compile(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)")


def extents(path: str) -> tuple[float, float, float]:
    """Return the size (x, y, z) of the bounding box of an ASCII STL file."""
    lo: list[float] = [float("inf")] * 3
    hi: list[float] = [float("-inf")] * 3
    with open(path) as f:
        for line in f:
            m = VERTEX.search(line)
            if m:
                for i, v in enumerate(map(float, m.groups())):
                    lo[i] = min(lo[i], v)
                    hi[i] = max(hi[i], v)
    return (hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2])


def fits_bed(size: Sequence[float], bed: Sequence[float] = BED) -> bool:
    """True if a part of the given size fits the build volume."""
    return all(s <= b for s, b in zip(size, bed))


def main(paths: Sequence[str]) -> int:
    """Check every STL file; return the process exit code (0 = all fit)."""
    ok = True
    for path in paths:
        size = extents(path)
        fits = fits_bed(size)
        ok = ok and fits
        print(f"{'OK  ' if fits else 'FAIL'} {path}: {size[0]:.1f} x {size[1]:.1f} x {size[2]:.1f} mm")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
