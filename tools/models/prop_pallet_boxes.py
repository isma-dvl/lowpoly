"""Palette avec une pile de cartons (1,2 x 1,3 x 1,0)."""
import lowpoly as lp

CATEGORY = "props"
NAME = "pallet_boxes"

def build():
    m = lp.Model("PalletBoxes")
    m.mat("wood", (0.60, 0.44, 0.26), roughness=0.95)
    m.mat("cardboard", (0.72, 0.54, 0.31), roughness=0.95)
    m.mat("cardboard_dark", (0.56, 0.41, 0.24), roughness=0.95)
    m.mat("accent", (0.90, 0.78, 0.2), roughness=0.6)   # sangle : recolorable
    for z in (-0.4, 0, 0.4):
        m.add(None, "Plank", lp.box(1.2, 0.04, 0.12), "wood", (0, 0.14, z))
    for x in (-0.54, 0, 0.54):
        m.add(None, "Runner", lp.box(0.12, 0.1, 1.0), "wood", (x, 0.06, 0))
    for i, (x, z) in enumerate(((-0.3, -0.22), (0.3, -0.22), (-0.3, 0.22), (0.3, 0.22))):
        m.add(None, "BoxLow", lp.chamfer_box(0.58, 0.5, 0.42, 0.025), "cardboard" if i % 2 else "cardboard_dark", (x, 0.41, z))
    for x in (-0.3, 0.3):
        m.add(None, "BoxHigh", lp.chamfer_box(0.56, 0.5, 0.86, 0.025), "cardboard_dark" if x < 0 else "cardboard", (x, 0.91, 0))
    m.add(None, "Strap", lp.box(1.2, 0.03, 0.05), "accent", (0, 1.0, 0.1))
    m.collision_box((0, 0.65, 0), (1.2, 1.3, 1.0))
    return m
