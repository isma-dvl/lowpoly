"""Étagère d'entrepôt avec cartons (3,0 x 2,4 x 0,9)."""
import random
import lowpoly as lp

CATEGORY = "props"
NAME = "shelf"

def build():
    m = lp.Model("Shelf")
    m.mat("steel", (0.25, 0.38, 0.62), metallic=0.5, roughness=0.5)
    m.mat("board", (0.62, 0.50, 0.32), roughness=0.9)
    m.mat("cardboard", (0.70, 0.52, 0.30), roughness=0.95)
    m.mat("cardboard_dark", (0.55, 0.40, 0.23), roughness=0.95)
    w, h, d = 3.0, 2.4, 0.9
    for sx in (-1, 1):
        for sz in (-1, 1):
            m.add(None, "Upright", lp.box(0.07, h, 0.07), "steel", (sx * (w / 2 - 0.04), h / 2, sz * (d / 2 - 0.04)))
    rng = random.Random(7)
    for level, y in enumerate((0.25, 1.0, 1.75)):
        m.add(None, "Board", lp.box(w - 0.04, 0.05, d - 0.04), "board", (0, y, 0))
        x = -w / 2 + 0.35
        while x < w / 2 - 0.35:
            bw = rng.choice((0.4, 0.55, 0.7))
            bh = rng.choice((0.35, 0.5, 0.6))
            if x + bw > w / 2 - 0.1:
                break
            mat = "cardboard" if rng.random() < 0.6 else "cardboard_dark"
            m.add(None, "Box", lp.chamfer_box(bw, bh, d - 0.2, 0.02), mat, (x + bw / 2, y + 0.025 + bh / 2, 0))
            x += bw + rng.choice((0.05, 0.12, 0.2))
    m.add(None, "TopBoard", lp.box(w, 0.06, d), "steel", (0, h, 0))
    m.collision_box((0, h / 2, 0), (w, h, d))
    return m
