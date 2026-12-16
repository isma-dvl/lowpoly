"""Pistolet-mitrailleur compact. Avant = -Z. Points d'accroche : Muzzle, LeftHand, RightHand, EjectPoint ; groupe Magazine."""
import lowpoly as lp
from models._weapon_common import weapon_materials

CATEGORY = "weapons"
NAME = "smg"

def build():
    m = lp.Model("SMG")
    weapon_materials(m)
    m.add(None, "Receiver", lp.chamfer_box(0.08, 0.09, 0.26, 0.007), "metal", (0, 0, 0))
    m.add(None, "TopCover", lp.chamfer_box(0.066, 0.03, 0.24, 0.006), "dark", (0, 0.055, 0.0))
    m.add(None, "Rail", lp.box(0.026, 0.01, 0.2), "black", (0, 0.078, 0.0))
    for i in range(6):
        m.add(None, "RailTooth", lp.box(0.03, 0.005, 0.012), "black", (0, 0.084, -0.08 + i * 0.032))
    m.add(None, "Shroud", lp.chamfer_box(0.064, 0.064, 0.20, 0.008), "polymer", (0, 0.02, -0.22))
    for z in (-0.17, -0.22, -0.27):
        m.add(None, "ShroudVent", lp.box(0.068, 0.014, 0.025), "black", (0, 0.03, z))
    m.add(None, "Barrel", lp.cylinder(0.012, 0.10, 8, axis="z"), "black", (0, 0.025, -0.36))
    m.add(None, "Suppressor", lp.cylinder(0.026, 0.13, 8, axis="z"), "dark", (0, 0.025, -0.44))
    m.add(None, "SuppressorRing", lp.cylinder(0.0275, 0.012, 8, axis="z"), "accent", (0, 0.025, -0.40))
    m.add(None, "FrontSight", lp.box(0.008, 0.03, 0.01), "black", (0, 0.1, -0.30))
    m.add(None, "RearSight", lp.chamfer_box(0.028, 0.026, 0.035, 0.005), "black", (0, 0.095, 0.10))
    # crosse fil repliée
    m.add(None, "StockRodTop", lp.box(0.01, 0.01, 0.16), "metal", (0, 0.03, 0.21))
    m.add(None, "StockRodBottom", lp.box(0.01, 0.01, 0.16), "metal", (0, -0.03, 0.21))
    m.add(None, "StockPad", lp.chamfer_box(0.04, 0.09, 0.025, 0.006), "black", (0, 0.0, 0.295))
    # poignée, détente
    m.add(None, "Grip", lp.chamfer_box(0.046, 0.13, 0.06, 0.008), "polymer", (0, -0.115, 0.075), rot=(-14, 0, 0))
    m.add(None, "TriggerGuard", lp.box(0.008, 0.008, 0.08), "dark", (0, -0.075, -0.025))
    m.add(None, "Trigger", lp.box(0.006, 0.026, 0.01), "black", (0, -0.058, -0.012), rot=(12, 0, 0))
    m.add(None, "Foregrip", lp.chamfer_box(0.034, 0.08, 0.04, 0.007), "polymer", (0, -0.06, -0.19), rot=(10, 0, 0))
    for side in (-1, 1):
        m.add(None, "AccentStripe", lp.box(0.004, 0.02, 0.22), "accent", (side * 0.0415, 0.0, 0.0))
    mag = m.group(None, "Magazine", pos=(0, -0.06, -0.04))
    m.add(mag, "MagBody", lp.chamfer_box(0.04, 0.2, 0.055, 0.005), "black", (0, -0.09, 0.005), rot=(-3, 0, 0))
    m.add(mag, "MagBase", lp.chamfer_box(0.045, 0.014, 0.06, 0.004), "accent", (0, -0.195, 0.015), rot=(-3, 0, 0))
    m.marker(None, "Muzzle", (0, 0.025, -0.52))
    m.marker(None, "LeftHand", (0, -0.045, -0.20))
    m.marker(None, "RightHand", (0, -0.105, 0.09))
    m.marker(None, "EjectPoint", (0.042, 0.045, 0.02))
    return m
