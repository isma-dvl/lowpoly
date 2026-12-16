"""Muret béton 3 x 1,6 x 0,4 (couvert à hauteur de poitrine)."""
import lowpoly as lp

CATEGORY = "props"
NAME = "low_wall"

def build():
    m = lp.Model("LowWall")
    m.mat("concrete", (0.66, 0.67, 0.68), roughness=0.95)
    m.mat("concrete_dark", (0.46, 0.47, 0.49), roughness=0.95)
    m.mat("accent", (0.10, 0.62, 0.66), roughness=0.5)   # liseré : recolorable
    m.add(None, "Slab", lp.chamfer_box(3.0, 1.5, 0.36, 0.03), "concrete", (0, 0.75, 0))
    m.add(None, "Foot", lp.box(3.1, 0.12, 0.46), "concrete_dark", (0, 0.06, 0))
    m.add(None, "Cap", lp.chamfer_box(3.08, 0.12, 0.44, 0.03), "concrete_dark", (0, 1.54, 0))
    m.add(None, "Stripe", lp.box(2.6, 0.1, 0.38), "accent", (0, 0.95, 0))
    for x in (-1.0, 0.0, 1.0):
        m.add(None, "Joint", lp.box(0.03, 1.5, 0.38), "concrete_dark", (x * 0.99 if x else 0, 0.75, 0))
    m.collision_box((0, 0.8, 0), (3.1, 1.6, 0.46))
    return m
