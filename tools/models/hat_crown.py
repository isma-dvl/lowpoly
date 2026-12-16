"""Couronne dorée avec pointes et gemmes."""
import math
import lowpoly as lp
CATEGORY = "hats"
NAME = "crown"

def build():
    m = lp.Model("Crown")
    m.mat("gold", (0.95, 0.76, 0.18), metallic=0.8, roughness=0.3)
    m.mat("gold_dark", (0.72, 0.52, 0.10), metallic=0.8, roughness=0.4)
    m.mat("accent", (0.85, 0.12, 0.25), roughness=0.2, emissive=(0.25, 0.02, 0.05))  # gemmes : recolorables
    m.add(None, "Ring", lp.cylinder(0.285, 0.13, 10, radius_top=0.29), "gold", (0, 0.065, 0))
    m.add(None, "RingTrim", lp.cylinder(0.292, 0.03, 10), "gold_dark", (0, 0.015, 0))
    for i in range(5):
        a = 2 * math.pi * i / 5 + math.pi / 5
        x, z = math.sin(a) * 0.26, math.cos(a) * 0.26
        m.add(None, "Spike", lp.frustum(0.11, 0.07, 0.015, 0.015, 0.17), "gold", (x, 0.2, z), rot=(0, math.degrees(a), 0))
        m.add(None, "SpikeTip", lp.sphere(0.03, rings=1, sides=6), "accent", (x, 0.30, z))
    m.add(None, "GemFront", lp.sphere(0.04, rings=1, sides=6), "accent", (0, 0.07, -0.292))
    m.marker(None, "Attach", (0, 0, 0))
    return m
