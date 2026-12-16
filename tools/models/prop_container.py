"""Conteneur maritime 6 m (4 couleurs). Long axe = Z, portes côté +Z."""
import lowpoly as lp

CATEGORY = "props"
NAME = "container_red"
COLORS = {
    "container_red": (0.72, 0.20, 0.16), "container_blue": (0.18, 0.36, 0.66),
    "container_green": (0.22, 0.52, 0.30), "container_orange": (0.88, 0.50, 0.14),
}

def _build(color):
    m = lp.Model("Container")
    dark = tuple(c * 0.6 for c in color)
    m.mat("container", color, metallic=0.3, roughness=0.6)
    m.mat("container_dark", dark, metallic=0.3, roughness=0.65)
    m.mat("steel", (0.30, 0.32, 0.35), metallic=0.7, roughness=0.45)
    m.mat("accent", (0.95, 0.95, 0.95), roughness=0.5)   # bandeau de couleur : recolorable
    w, h, l = 2.4, 2.6, 6.0
    m.add(None, "Body", lp.box(w - 0.08, h - 0.1, l - 0.08), "container", (0, h / 2, 0))
    # cadre acier
    for sx in (-1, 1):
        for sz in (-1, 1):
            m.add(None, "CornerPost", lp.chamfer_box(0.16, h, 0.16, 0.03), "steel", (sx * (w / 2 - 0.08), h / 2, sz * (l / 2 - 0.08)))
    for y in (0.06, h - 0.06):
        for sx in (-1, 1):
            m.add(None, "RailLong", lp.box(0.14, 0.12, l), "steel", (sx * (w / 2 - 0.07), y, 0))
        for sz in (-1, 1):
            m.add(None, "RailEnd", lp.box(w, 0.12, 0.14), "steel", (0, y, sz * (l / 2 - 0.07)))
    # nervures verticales sur les deux grands côtés
    for sx in (-1, 1):
        for i in range(17):
            z = -l / 2 + 0.4 + i * 0.4
            m.add(None, "Rib", lp.box(0.06, h - 0.35, 0.12), "container_dark", (sx * (w / 2 + 0.005), h / 2, z))
    # bandeau de couleur
    for sx in (-1, 1):
        m.add(None, "Stripe", lp.box(0.03, 0.22, l - 0.5), "accent", (sx * (w / 2 + 0.03), h * 0.62, 0))
    # portes (+Z) : deux battants, barres de verrouillage
    for sx in (-1, 1):
        m.add(None, "Door", lp.box(w / 2 - 0.15, h - 0.3, 0.05), "container_dark", (sx * (w / 4), h / 2, l / 2 + 0.01))
        for bx in (-0.12, 0.12):
            m.add(None, "LockBar", lp.cylinder(0.025, h - 0.4, 6), "steel", (sx * (w / 4) + bx, h / 2, l / 2 + 0.06))
    m.collision_box((0, h / 2, 0), (w, h, l))
    return m

def build():
    return _build(COLORS["container_red"])

def build_all():
    return [(name, _build(color)) for name, color in COLORS.items()]
