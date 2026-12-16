"""Chapeau de cowboy : large bord rond, calotte bosselée, galon doré."""
import lowpoly as lp
CATEGORY = "hats"
NAME = "cowboy"

def build():
    m = lp.Model("Cowboy")
    m.mat("felt", (0.58, 0.38, 0.21), roughness=0.9)
    m.mat("felt_dark", (0.40, 0.26, 0.14), roughness=0.9)
    m.mat("accent", (0.92, 0.80, 0.32), metallic=0.4, roughness=0.5)
    # bord large, légèrement relevé vers l'extérieur
    m.add(None, "Brim", lp.cylinder(0.31, 0.03, 12, radius_top=0.44), "felt", (0, 0.03, 0))
    m.add(None, "BrimEdge", lp.cylinder(0.44, 0.02, 12), "felt_dark", (0, 0.055, 0))
    # calotte
    m.add(None, "Crown", lp.cylinder(0.255, 0.20, 12, radius_top=0.21), "felt", (0, 0.145, 0))
    m.add(None, "CrownTop", lp.cylinder(0.21, 0.07, 12, radius_top=0.15), "felt_dark", (0, 0.275, 0))
    m.add(None, "Dent", lp.box(0.05, 0.03, 0.26), "felt_dark", (0, 0.31, 0))
    m.add(None, "Band", lp.cylinder(0.258, 0.05, 12, radius_top=0.254), "accent", (0, 0.075, 0))
    m.add(None, "Buckle", lp.box(0.07, 0.06, 0.02), "accent", (0, 0.075, -0.262))
    m.marker(None, "Attach", (0, 0, 0))
    return m
