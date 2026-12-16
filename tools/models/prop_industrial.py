"""Éléments industriels : lampadaire, poteau acier, lampe suspendue."""
import lowpoly as lp

CATEGORY = "props"
NAME = "lamp_post"

def lamp_post():
    m = lp.Model("LampPost")
    m.mat("steel", (0.25, 0.27, 0.30), metallic=0.7, roughness=0.5)
    m.mat("lamp", (1.0, 0.92, 0.7), roughness=0.3, emissive=(0.9, 0.8, 0.5))
    m.add(None, "Base", lp.cylinder(0.22, 0.25, 8, radius_top=0.14), "steel", (0, 0.125, 0))
    m.add(None, "Pole", lp.cylinder(0.07, 4.0, 8, radius_top=0.055), "steel", (0, 2.1, 0))
    m.add(None, "Arm", lp.box(0.08, 0.08, 0.9), "steel", (0, 4.05, -0.4))
    m.add(None, "Head", lp.chamfer_box(0.32, 0.12, 0.5, 0.03), "steel", (0, 4.0, -0.85))
    m.add(None, "Bulb", lp.box(0.26, 0.04, 0.42), "lamp", (0, 3.93, -0.85))
    m.marker(None, "Light", (0, 3.8, -0.85))
    m.collision_cylinder((0, 2.1, 0), 0.4, 4.2)
    return m

def pillar_steel():
    m = lp.Model("SteelPillar")
    m.mat("steel", (0.30, 0.33, 0.38), metallic=0.7, roughness=0.5)
    m.mat("accent", (0.95, 0.75, 0.10), roughness=0.6)   # bandes jaunes : recolorables
    m.add(None, "BasePlate", lp.chamfer_box(0.9, 0.08, 0.9, 0.02), "steel", (0, 0.04, 0))
    m.add(None, "Beam", lp.chamfer_box(0.5, 5.0, 0.5, 0.04), "steel", (0, 2.58, 0))
    m.add(None, "TopPlate", lp.chamfer_box(0.8, 0.08, 0.8, 0.02), "steel", (0, 5.1, 0))
    for y in (0.3, 0.7):
        m.add(None, "Hazard", lp.box(0.54, 0.12, 0.54), "accent", (0, y, 0))
    m.collision_box((0, 2.55, 0), (0.55, 5.1, 0.55))
    return m

def ceiling_lamp():
    m = lp.Model("CeilingLamp")
    m.mat("steel", (0.2, 0.2, 0.22), metallic=0.6, roughness=0.5)
    m.mat("lamp", (1.0, 0.9, 0.65), roughness=0.3, emissive=(1.0, 0.85, 0.5))
    m.add(None, "Shade", lp.frustum(0.55, 1.7, 0.3, 1.4, 0.16), "steel", (0, 0.1, 0))
    m.add(None, "Tube", lp.box(0.4, 0.04, 1.5), "lamp", (0, 0.015, 0))
    m.add(None, "Chain", lp.box(0.03, 0.8, 0.03), "steel", (0, 0.6, 0))
    m.no_collision()
    return m

MODELS = [("lamp_post", lamp_post), ("pillar_steel", pillar_steel), ("ceiling_lamp", ceiling_lamp)]

def build():
    return lamp_post()

def build_all():
    return [(name, fn()) for name, fn in MODELS]
