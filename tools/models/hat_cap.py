"""Casquette : dôme, visière, bouton, bandeau de couleur."""
import lowpoly as lp
CATEGORY = "hats"
NAME = "cap"

def build():
    m = lp.Model("Cap")
    m.mat("cap_main", (0.85, 0.25, 0.22), roughness=0.8)
    m.mat("cap_dark", (0.15, 0.15, 0.17), roughness=0.7)
    m.mat("accent", (0.95, 0.95, 0.95), roughness=0.6)
    m.add(None, "Dome", lp.sphere(0.285, rings=3, sides=12, squash=0.72, hemisphere=True), "cap_main", (0, 0.0, 0))
    m.add(None, "Brim", lp.chamfer_box(0.34, 0.025, 0.24, 0.008), "cap_dark", (0, 0.015, -0.33), rot=(8, 0, 0))
    m.add(None, "Band", lp.cylinder(0.288, 0.05, 12, radius_top=0.285), "accent", (0, 0.015, 0))
    m.add(None, "Button", lp.sphere(0.03, rings=1, sides=6), "cap_dark", (0, 0.205, 0))
    m.marker(None, "Attach", (0, 0, 0))
    return m
