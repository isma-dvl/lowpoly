"""Casque viking à cornes."""
import lowpoly as lp
CATEGORY = "hats"
NAME = "viking"

def build():
    m = lp.Model("Viking")
    m.mat("iron", (0.55, 0.57, 0.60), metallic=0.8, roughness=0.4)
    m.mat("iron_dark", (0.30, 0.31, 0.34), metallic=0.7, roughness=0.5)
    m.mat("horn", (0.93, 0.88, 0.74), roughness=0.6)
    m.mat("accent", (0.80, 0.55, 0.15), metallic=0.5, roughness=0.5)  # ornements : recolorables
    m.add(None, "Dome", lp.sphere(0.29, rings=3, sides=10, squash=0.85, hemisphere=True), "iron", (0, 0.0, 0))
    m.add(None, "Rim", lp.cylinder(0.30, 0.05, 10), "iron_dark", (0, 0.0, 0))
    m.add(None, "NoseGuard", lp.box(0.045, 0.16, 0.025), "iron_dark", (0, -0.07, -0.29))
    m.add(None, "Crest", lp.chamfer_box(0.04, 0.05, 0.4, 0.01), "accent", (0, 0.245, 0))
    for sx in (-1, 1):
        # corne en 3 segments qui montent vers l'extérieur
        m.add(None, "HornBase", lp.cylinder(0.065, 0.12, 8, radius_top=0.052, axis="x"), "horn", (sx * 0.30, 0.10, 0), rot=(0, 0, sx * -8))
        m.add(None, "HornMid", lp.cylinder(0.052, 0.14, 8, radius_top=0.036), "horn", (sx * 0.39, 0.18, 0), rot=(0, 0, sx * -32))
        m.add(None, "HornTip", lp.cylinder(0.036, 0.13, 8, radius_top=0.008), "horn", (sx * 0.44, 0.30, 0), rot=(0, 0, sx * -12))
    m.marker(None, "Attach", (0, 0, 0))
    return m
