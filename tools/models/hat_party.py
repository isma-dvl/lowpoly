"""Chapeau de fête conique avec pompon."""
import lowpoly as lp
CATEGORY = "hats"
NAME = "party"

def build():
    m = lp.Model("PartyHat")
    m.mat("accent", (0.90, 0.25, 0.60), roughness=0.5)   # couleur principale : recolorable
    m.mat("stripe", (0.98, 0.90, 0.25), roughness=0.5)
    m.mat("pompom", (0.95, 0.95, 0.98), roughness=0.9)
    m.add(None, "Cone", lp.cylinder(0.20, 0.42, 10, radius_top=0.012), "accent", (0, 0.21, 0))
    for y, r in ((0.09, 0.172), (0.21, 0.118), (0.32, 0.066)):
        m.add(None, "Stripe", lp.cylinder(r, 0.04, 10, radius_top=r - 0.012), "stripe", (0, y, 0))
    m.add(None, "Brim", lp.cylinder(0.21, 0.02, 10), "stripe", (0, 0.01, 0))
    m.add(None, "Pompom", lp.sphere(0.05, rings=2, sides=8), "pompom", (0, 0.43, 0))
    m.marker(None, "Attach", (0, 0, 0))
    return m
