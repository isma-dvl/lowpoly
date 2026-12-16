"""Haut-de-forme."""
import lowpoly as lp
CATEGORY = "hats"
NAME = "top_hat"

def build():
    m = lp.Model("TopHat")
    m.mat("hat_black", (0.08, 0.08, 0.10), roughness=0.5)
    m.mat("accent", (0.80, 0.15, 0.20), roughness=0.5)
    m.add(None, "Brim", lp.cylinder(0.36, 0.03, 12), "hat_black", (0, 0.015, 0))
    m.add(None, "Crown", lp.cylinder(0.215, 0.36, 12, radius_top=0.225), "hat_black", (0, 0.21, 0))
    m.add(None, "Top", lp.cylinder(0.225, 0.02, 12), "hat_black", (0, 0.39, 0))
    m.add(None, "Band", lp.cylinder(0.222, 0.07, 12, radius_top=0.22), "accent", (0, 0.07, 0))
    m.marker(None, "Attach", (0, 0, 0))
    return m
