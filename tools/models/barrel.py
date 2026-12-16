"""Baril métallique : corps bombé, cerclages, couvercle."""
import lowpoly as lp

CATEGORY = "props"
NAME = "barrel"

def build():
    m = lp.Model("Barrel")
    m.mat("barrel_body", (0.75, 0.22, 0.16), metallic=0.4, roughness=0.55)
    m.mat("barrel_ring", (0.30, 0.32, 0.35), metallic=0.8, roughness=0.4)
    m.mat("barrel_lid", (0.18, 0.19, 0.21), metallic=0.7, roughness=0.5)
    sides = 10
    m.add(None, "BodyLow", lp.cylinder(0.30, 0.45, sides, radius_top=0.34), "barrel_body", (0, 0.225, 0))
    m.add(None, "BodyHigh", lp.cylinder(0.34, 0.45, sides, radius_top=0.30), "barrel_body", (0, 0.675, 0))
    for y in (0.06, 0.45, 0.84):
        m.add(None, "Ring", lp.cylinder(0.355 if y == 0.45 else 0.325, 0.05, sides), "barrel_ring", (0, y, 0))
    m.add(None, "Lid", lp.cylinder(0.27, 0.04, sides), "barrel_lid", (0, 0.91, 0))
    m.add(None, "Cap", lp.cylinder(0.06, 0.05, 6), "barrel_ring", (0.12, 0.945, 0.08))
    m.collision_cylinder((0, 0.485, 0), 0.68, 0.97)
    return m
