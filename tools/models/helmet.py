"""Casque (couvre-chef cosmétique). Se place sur le marqueur 'Head' du personnage."""
import math
import lowpoly as lp

CATEGORY = "hats"
NAME = "helmet"

def build():
    m = lp.Model("Helmet")
    m.mat("helmet_main", (0.30, 0.36, 0.24), roughness=0.7)
    m.mat("helmet_trim", (0.12, 0.13, 0.15), metallic=0.3, roughness=0.6)
    m.mat("accent", (0.10, 0.62, 0.66), emissive=(0.03, 0.18, 0.2), roughness=0.4)  # recolorable

    radius, squash = 0.30, 0.92
    # dôme lisse et bord
    m.add(None, "Dome", lp.sphere(radius, rings=4, sides=12, squash=squash, hemisphere=True), "helmet_main", (0, 0.0, 0))
    m.add(None, "Rim", lp.cylinder(0.318, 0.05, 12, radius_top=0.305), "helmet_trim", (0, -0.015, 0))

    # nervure centrale : segments qui suivent la courbure du dôme (de l'avant vers l'arrière)
    top = radius * squash
    stations = [-0.22, -0.11, 0.0, 0.11, 0.22]
    heights = [top * math.sqrt(max(0.0, 1 - (z / radius) ** 2)) + 0.012 for z in stations]
    for i in range(len(stations) - 1):
        z0, z1, y0, y1 = stations[i], stations[i + 1], heights[i], heights[i + 1]
        seg_len = math.hypot(z1 - z0, y1 - y0) + 0.01
        tilt = -math.degrees(math.atan2(y1 - y0, z1 - z0))
        m.add(None, "RidgePart", lp.chamfer_box(0.045, 0.03, seg_len, 0.008), "helmet_trim",
              (0, (y0 + y1) / 2, (z0 + z1) / 2), rot=(tilt, 0, 0))

    # visière frontale et bandeau de couleur
    m.add(None, "Visor", lp.chamfer_box(0.36, 0.04, 0.11, 0.01), "helmet_trim", (0, 0.0, -0.315), rot=(-10, 0, 0))
    m.add(None, "Band", lp.box(0.27, 0.035, 0.03), "accent", (0, 0.085, -0.285), rot=(-14, 0, 0))
    # oreillettes
    for side in (-1, 1):
        m.add(None, "EarGuard", lp.chamfer_box(0.045, 0.11, 0.15, 0.01), "helmet_main", (side * 0.292, -0.03, 0.02), rot=(0, 0, side * -8))
    m.marker(None, "Attach", (0, 0, 0))
    return m
