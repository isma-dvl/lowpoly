"""Caisse en bois 1,2 m : cadre, planches, équerres métalliques."""
import lowpoly as lp

CATEGORY = "props"
NAME = "crate"

def build():
    m = lp.Model("Crate")
    m.mat("wood_light", (0.62, 0.45, 0.26), roughness=0.9)
    m.mat("wood_dark", (0.40, 0.27, 0.15), roughness=0.95)
    m.mat("metal", (0.45, 0.47, 0.50), metallic=0.7, roughness=0.5)
    s = 1.2
    h = s / 2
    # corps (légèrement rentré pour laisser voir le cadre)
    m.add(None, "Body", lp.chamfer_box(s - 0.08, s - 0.08, s - 0.08, 0.02), "wood_light", (0, h, 0))
    # 12 arêtes du cadre
    t = 0.09
    for x in (-1, 1):
        for z in (-1, 1):
            m.add(None, "PostV", lp.box(t, s, t), "wood_dark", (x * (h - t / 2), h, z * (h - t / 2)))
    for y in (0, 1):
        for z in (-1, 1):
            m.add(None, "BeamX", lp.box(s, t, t), "wood_dark", (0, t / 2 + y * (s - t), z * (h - t / 2)))
        for x in (-1, 1):
            m.add(None, "BeamZ", lp.box(t, t, s - 2 * t), "wood_dark", (x * (h - t / 2), t / 2 + y * (s - t), 0))
    # croix en diagonale sur les 4 faces latérales
    import math
    diag = math.sqrt(2) * (s - 2 * t)
    for side, (axis, sign) in enumerate([("z", 1), ("z", -1), ("x", 1), ("x", -1)]):
        for k, ang in enumerate((45, -45)):
            if axis == "z":
                m.add(None, "Brace", lp.box(diag, 0.06, 0.03), "wood_dark", (0, h, sign * (h - 0.015)), rot=(0, 0, ang))
            else:
                m.add(None, "Brace", lp.box(0.03, 0.06, diag), "wood_dark", (sign * (h - 0.015), h, 0), rot=(ang, 0, 0))
    # équerres métalliques aux coins hauts
    for x in (-1, 1):
        for z in (-1, 1):
            m.add(None, "Corner", lp.box(0.13, 0.13, 0.13), "metal", (x * (h - 0.05), s - 0.05, z * (h - 0.05)))
    m.collision_box((0, h, 0), (s, s, s))
    return m
