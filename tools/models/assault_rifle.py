"""Fusil d'assaut (modèle d'arme). Avant = -Z. Voir assets/README.md pour les noeuds."""
import lowpoly as lp

CATEGORY = "weapons"
NAME = "assault_rifle"

def build():
    m = lp.Model("AssaultRifle")
    m.mat("metal", (0.17, 0.19, 0.22), metallic=0.6, roughness=0.45)
    m.mat("dark", (0.09, 0.10, 0.12), metallic=0.3, roughness=0.6)
    m.mat("black", (0.04, 0.045, 0.05), metallic=0.3, roughness=0.55)
    m.mat("polymer", (0.22, 0.21, 0.19), roughness=0.85)
    m.mat("accent", (0.10, 0.62, 0.66), metallic=0.2, roughness=0.5)   # recolorable par le joueur

    # --- carcasse
    m.add(None, "ReceiverLower", lp.chamfer_box(0.085, 0.075, 0.34, 0.007), "metal", (0, -0.012, 0))
    m.add(None, "ReceiverUpper", lp.chamfer_box(0.080, 0.052, 0.34, 0.006), "dark", (0, 0.045, 0))
    m.add(None, "Rail", lp.box(0.030, 0.012, 0.36), "black", (0, 0.077, -0.02))
    for i in range(9):
        m.add(None, "RailTooth", lp.box(0.034, 0.006, 0.012), "black", (0, 0.085, -0.17 + i * 0.04))
    m.add(None, "ChargingHandle", lp.chamfer_box(0.022, 0.018, 0.045, 0.004), "black", (0, 0.07, 0.175))
    m.add(None, "EjectionPort", lp.box(0.004, 0.026, 0.07), "black", (0.041, 0.045, 0.03))

    # --- garde-main avec aérations
    m.add(None, "Handguard", lp.chamfer_box(0.072, 0.072, 0.26, 0.009), "polymer", (0, 0.02, -0.29))
    for side in (-1, 1):
        for z in (-0.22, -0.29, -0.36):
            m.add(None, "Vent", lp.box(0.004, 0.022, 0.04), "black", (side * 0.037, 0.03, z))
    m.add(None, "GasBlock", lp.chamfer_box(0.032, 0.042, 0.035, 0.005), "metal", (0, 0.07, -0.43))
    m.add(None, "FrontSight", lp.box(0.008, 0.04, 0.008), "black", (0, 0.105, -0.43))
    m.add(None, "RearSight", lp.chamfer_box(0.032, 0.03, 0.04, 0.005), "black", (0, 0.1, 0.11))

    # --- canon et cache-flamme
    m.add(None, "Barrel", lp.cylinder(0.014, 0.2, 8, axis="z"), "black", (0, 0.027, -0.52))
    m.add(None, "FlashHider", lp.cylinder(0.021, 0.07, 8, axis="z"), "black", (0, 0.027, -0.625))
    m.add(None, "MuzzleRing", lp.cylinder(0.0235, 0.012, 8, axis="z"), "accent", (0, 0.027, -0.595))

    # --- crosse
    m.add(None, "BufferTube", lp.cylinder(0.021, 0.12, 8, axis="z"), "dark", (0, 0.012, 0.23))
    m.add(None, "Stock", lp.chamfer_box(0.056, 0.11, 0.2, 0.01), "polymer", (0, -0.012, 0.30))
    m.add(None, "ButtPad", lp.chamfer_box(0.06, 0.12, 0.022, 0.005), "black", (0, -0.012, 0.405))

    # --- poignée et détente
    m.add(None, "Grip", lp.chamfer_box(0.046, 0.13, 0.062, 0.008), "polymer", (0, -0.105, 0.105), rot=(-18, 0, 0))
    m.add(None, "TriggerGuard", lp.box(0.008, 0.008, 0.095), "dark", (0, -0.08, -0.005))
    m.add(None, "TriggerGuardFront", lp.box(0.008, 0.04, 0.008), "dark", (0, -0.06, -0.052))
    m.add(None, "Trigger", lp.box(0.006, 0.03, 0.01), "black", (0, -0.058, 0.008), rot=(15, 0, 0))

    # --- liserés de couleur (recolorables)
    for side in (-1, 1):
        m.add(None, "AccentStripe", lp.box(0.004, 0.025, 0.30), "accent", (side * 0.0445, -0.005, 0.0))

    # --- chargeur (groupe animé par le jeu pendant le rechargement)
    mag = m.group(None, "Magazine", pos=(0, -0.07, -0.06))
    m.add(mag, "MagUpper", lp.chamfer_box(0.046, 0.09, 0.07, 0.006), "black", (0, -0.04, 0))
    m.add(mag, "MagLower", lp.chamfer_box(0.046, 0.085, 0.07, 0.006), "black", (0, -0.118, 0.012), rot=(-9, 0, 0))
    m.add(mag, "MagBase", lp.chamfer_box(0.05, 0.014, 0.076, 0.004), "accent", (0, -0.162, 0.02), rot=(-9, 0, 0))

    # --- points d'accroche pour le jeu
    m.marker(None, "Muzzle", (0, 0.027, -0.66))
    m.marker(None, "LeftHand", (0, -0.045, -0.30))
    m.marker(None, "RightHand", (0, -0.115, 0.115))
    m.marker(None, "EjectPoint", (0.045, 0.045, 0.03))
    return m
