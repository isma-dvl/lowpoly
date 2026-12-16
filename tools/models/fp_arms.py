"""Bras vus à la première personne (manches aux couleurs de l'équipe, gants). Placés par le jeu (scripts/fp_arms.gd).
Noeuds : UpperArmL/R, ForearmL/R, HandL/R, tous enfants de la racine ; les os pendent le long de -Y au repos.
Longueurs : bras 0,40 m, avant-bras 0,40 m."""
import lowpoly as lp

CATEGORY = "weapons"
NAME = "fp_arms"
UPPER = 0.40
LOWER = 0.40

def build():
    m = lp.Model("FpArms")
    m.mat("outfit", (0.25, 0.55, 1.0), roughness=0.8)           # couleur d'équipe (recolorée par le jeu)
    m.mat("outfit_dark", (0.14, 0.32, 0.62), roughness=0.85)
    m.mat("gear", (0.12, 0.13, 0.15), roughness=0.6)
    for side, sx in (("L", -1), ("R", 1)):
        upper = m.group(None, "UpperArm" + side, (sx * 0.2, -0.33, -0.05))
        m.add(upper, "UpperMesh", lp.cylinder(0.052, UPPER, 8, radius_top=0.058), "outfit", (0, -UPPER / 2, 0))
        fore = m.group(None, "Forearm" + side, (sx * 0.2, -0.33 - UPPER, -0.05))
        m.add(fore, "Elbow", lp.sphere(0.052, rings=1, sides=6), "outfit_dark", (0, 0, 0))
        m.add(fore, "ForeMesh", lp.cylinder(0.046, LOWER, 8, radius_top=0.052), "outfit_dark", (0, -LOWER / 2, 0))
        m.add(fore, "Cuff", lp.cylinder(0.056, 0.05, 8), "gear", (0, -LOWER + 0.03, 0))
        hand = m.group(None, "Hand" + side, (sx * 0.2, -0.33 - UPPER - LOWER, -0.05))
        m.add(hand, "Glove", lp.chamfer_box(0.075, 0.07, 0.10, 0.02), "gear", (0, 0, 0))
        m.add(hand, "Thumb", lp.chamfer_box(0.028, 0.03, 0.06, 0.008), "gear", (-sx * 0.045, 0.02, -0.01))
    return m
