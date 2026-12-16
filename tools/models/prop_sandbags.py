"""Muret de sacs de sable (2,1 x 0,75 x 0,6)."""
import lowpoly as lp

CATEGORY = "props"
NAME = "sandbags"

def build():
    m = lp.Model("Sandbags")
    m.mat("sack", (0.74, 0.65, 0.45), roughness=1.0)
    m.mat("sack_dark", (0.60, 0.52, 0.36), roughness=1.0)
    rows = [(4, 0.0), (3, 0.25), (2, 0.5)]
    for r, (count, offset) in enumerate(rows):
        for i in range(count):
            x = -0.82 + offset + i * 0.5
            m.add(None, "Bag", lp.chamfer_box(0.5, 0.24, 0.55, 0.07), "sack" if (i + r) % 2 == 0 else "sack_dark", (x, 0.12 + r * 0.24, 0.0), rot=(0, 4 * ((i + r) % 3 - 1), 0))
    m.collision_box((0, 0.37, 0), (2.1, 0.75, 0.6))
    return m
