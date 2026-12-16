"""Barrière en béton (jersey) 2,0 m, hauteur 1,1 m. Long axe = Z."""
import lowpoly as lp

CATEGORY = "props"
NAME = "barrier"

def build():
    m = lp.Model("Barrier")
    m.mat("concrete", (0.70, 0.70, 0.68), roughness=0.95)
    m.mat("concrete_dark", (0.50, 0.50, 0.50), roughness=0.95)
    m.mat("accent", (0.95, 0.60, 0.10), roughness=0.6)   # bandes de signalisation : recolorables
    m.add(None, "Base", lp.chamfer_box(0.62, 0.22, 2.0, 0.03), "concrete_dark", (0, 0.11, 0))
    m.add(None, "Lower", lp.frustum(0.5, 2.0, 0.36, 2.0, 0.40), "concrete", (0, 0.42, 0))
    m.add(None, "Upper", lp.frustum(0.36, 2.0, 0.26, 2.0, 0.55), "concrete", (0, 0.89, 0))
    for z in (-0.7, 0.0, 0.7):
        m.add(None, "Stripe", lp.box(0.28, 0.12, 0.34), "accent", (0, 1.0, z), rot=(0, 0, 0))
    m.collision_box((0, 0.55, 0), (0.62, 1.1, 2.0))
    return m
