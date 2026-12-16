"""
Soldat cartoon (personnage joueur). Grosse tête, membres épais, tenue aux couleurs de l'équipe.
Hauteur ~1,77 m, avant = -Z, pieds à y = 0.

Hiérarchie (les noms sont utilisés par le jeu : scripts/character_rig.gd) :
  Hips ─ ThighL/R ─ ShinL/R            jambes (pivots aux hanches et aux genoux)
       └ Torso ─ Head ─ HatAttach      tête et point de pose des chapeaux
               └ AimRig ─ UpperArmL/R, ForearmL/R, HandL/R   bras (placés par le jeu pour tenir l'arme)
                        └ WeaponMount  point où le jeu accroche l'arme tenue
Matériaux recolorables par le jeu : outfit (équipe), outfit_dark, accent (goggles).
"""
import lowpoly as lp

CATEGORY = "characters"
NAME = "soldier"

HIPS_Y = 0.74
THIGH = 0.34
SHIN = 0.32

def build():
    m = lp.Model("Soldier")
    m.mat("outfit", (0.25, 0.55, 1.0), roughness=0.8)           # couleur d'équipe
    m.mat("outfit_dark", (0.14, 0.32, 0.62), roughness=0.85)    # couleur d'équipe assombrie
    m.mat("skin", (0.96, 0.76, 0.60), roughness=0.7)
    m.mat("gear", (0.17, 0.19, 0.22), roughness=0.6)
    m.mat("gear_dark", (0.08, 0.09, 0.10), roughness=0.7)
    m.mat("white", (0.97, 0.97, 0.97), roughness=0.4)
    m.mat("black", (0.03, 0.03, 0.04), roughness=0.5)
    m.mat("accent", (0.10, 0.62, 0.66), roughness=0.35, metallic=0.2)  # lunettes : recolorable

    hips = m.group(None, "Hips", (0, HIPS_Y, 0))
    m.add(hips, "Pelvis", lp.chamfer_box(0.46, 0.20, 0.30, 0.04), "outfit_dark", (0, 0.02, 0))

    # ---------------------------------------------------------------- jambes
    for side, sx in (("L", -1), ("R", 1)):
        thigh = m.group(hips, "Thigh" + side, (sx * 0.13, -0.04, 0))
        m.add(thigh, "ThighMesh", lp.cylinder(0.105, THIGH, 8, radius_top=0.115), "outfit_dark", (0, -THIGH / 2, 0))
        shin = m.group(thigh, "Shin" + side, (0, -THIGH, 0))
        m.add(shin, "KneePad", lp.sphere(0.095, rings=1, sides=8), "gear", (0, 0, -0.045))
        m.add(shin, "ShinMesh", lp.cylinder(0.082, SHIN, 8, radius_top=0.095), "outfit_dark", (0, -SHIN / 2, 0))
        m.add(shin, "Boot", lp.chamfer_box(0.19, 0.14, 0.31, 0.035), "gear_dark", (0, -SHIN - 0.0, -0.045))
        m.add(shin, "BootTip", lp.chamfer_box(0.17, 0.09, 0.10, 0.03), "gear", (0, -SHIN - 0.02, -0.19))

    # ---------------------------------------------------------------- torse
    torso = m.group(hips, "Torso", (0, 0.06, 0))
    m.add(torso, "Chest", lp.chamfer_box(0.54, 0.46, 0.34, 0.06), "outfit", (0, 0.25, 0))
    m.add(torso, "Belt", lp.box(0.56, 0.06, 0.36), "gear_dark", (0, 0.0, 0))
    m.add(torso, "BeltBuckle", lp.box(0.09, 0.07, 0.03), "gear", (0, 0.0, -0.185))
    m.add(torso, "VestPlate", lp.chamfer_box(0.40, 0.27, 0.06, 0.015), "gear", (0, 0.29, -0.19))
    for sx in (-1, 1):
        m.add(torso, "Pouch", lp.chamfer_box(0.13, 0.11, 0.07, 0.015), "gear_dark", (sx * 0.14, 0.08, -0.19))
    m.add(torso, "Backpack", lp.chamfer_box(0.36, 0.40, 0.17, 0.04), "gear", (0, 0.27, 0.255))
    m.add(torso, "BackpackRoll", lp.cylinder(0.07, 0.34, 8, axis="x"), "gear_dark", (0, 0.50, 0.255))
    m.add(torso, "Neck", lp.cylinder(0.085, 0.12, 8), "skin", (0, 0.50, 0))

    # ---------------------------------------------------------------- tête (cartoon : grosse)
    head = m.group(torso, "Head", (0, 0.52, 0))
    m.add(head, "Skull", lp.sphere(0.27, rings=3, sides=12, squash=0.95), "skin", (0, 0.25, 0))
    for sx in (-1, 1):
        m.add(head, "Ear", lp.sphere(0.05, rings=1, sides=6), "skin", (sx * 0.265, 0.24, 0.0))
        m.add(head, "EyeWhite", lp.sphere(0.062, rings=1, sides=8), "white", (sx * 0.095, 0.25, -0.215))
        m.add(head, "Pupil", lp.sphere(0.033, rings=1, sides=6), "black", (sx * 0.095, 0.25, -0.262))
        m.add(head, "Brow", lp.box(0.11, 0.025, 0.03), "gear_dark", (sx * 0.095, 0.335, -0.235), rot=(0, 0, sx * -12))
        # lunettes relevées sur le front
        m.add(head, "GoggleFrame", lp.chamfer_box(0.15, 0.085, 0.045, 0.01), "gear_dark", (sx * 0.095, 0.42, -0.215), rot=(-24, 0, 0))
        m.add(head, "GoggleLens", lp.box(0.12, 0.06, 0.02), "accent", (sx * 0.095, 0.42, -0.243), rot=(-24, 0, 0))
    m.add(head, "GoggleStrap", lp.cylinder(0.282, 0.04, 12, radius_top=0.272), "gear_dark", (0, 0.40, 0))
    m.add(head, "Nose", lp.sphere(0.04, rings=1, sides=6), "skin", (0, 0.20, -0.27))
    m.add(head, "Mouth", lp.box(0.11, 0.022, 0.02), "gear_dark", (0, 0.115, -0.255), rot=(0, 0, 0))
    m.add(head, "MouthL", lp.box(0.03, 0.022, 0.02), "gear_dark", (-0.062, 0.13, -0.248), rot=(0, 0, -30))
    m.add(head, "MouthR", lp.box(0.03, 0.022, 0.02), "gear_dark", (0.062, 0.13, -0.248), rot=(0, 0, 30))
    m.marker(head, "HatAttach", (0, 0.33, 0))

    # ---------------------------------------------------------------- bras (placés par le jeu)
    aim = m.group(torso, "AimRig", (0, 0.46, 0))
    for side, sx in (("L", -1), ("R", 1)):
        upper = m.group(aim, "UpperArm" + side, (sx * 0.30, 0, 0))
        m.add(upper, "ShoulderPad", lp.sphere(0.105, rings=2, sides=8), "outfit", (0, 0.0, 0))
        m.add(upper, "UpperMesh", lp.cylinder(0.078, 0.30, 8, radius_top=0.085), "outfit", (0, -0.15, 0))
        fore = m.group(aim, "Forearm" + side, (sx * 0.30, -0.30, 0))
        m.add(fore, "ElbowPad", lp.sphere(0.075, rings=1, sides=6), "gear", (0, 0, 0))
        m.add(fore, "ForeMesh", lp.cylinder(0.065, 0.30, 8, radius_top=0.072), "outfit_dark", (0, -0.15, 0))
        hand = m.group(aim, "Hand" + side, (sx * 0.30, -0.60, 0))
        m.add(hand, "Glove", lp.sphere(0.082, rings=1, sides=8), "gear", (0, 0, 0))
    m.marker(aim, "WeaponMount", (0.06, -0.20, -0.15))
    return m
