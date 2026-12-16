"""Fusil de précision avec lunette. Avant = -Z. Points d'accroche : Muzzle, LeftHand, RightHand, EjectPoint ; groupe Magazine."""
import lowpoly as lp
from models._weapon_common import weapon_materials

CATEGORY = "weapons"
NAME = "sniper"

def build():
    m = lp.Model("Sniper")
    weapon_materials(m)
    m.mat("glass", (0.04, 0.10, 0.15), metallic=0.8, roughness=0.12)
    m.add(None, "Receiver", lp.chamfer_box(0.08, 0.10, 0.36, 0.008), "dark", (0, 0, 0))
    m.add(None, "BoltHousing", lp.chamfer_box(0.07, 0.04, 0.2, 0.006), "metal", (0, 0.065, 0.06))
    m.add(None, "BoltHandle", lp.cylinder(0.008, 0.07, 6, axis="x"), "metal", (0.06, 0.06, 0.12))
    m.add(None, "BoltKnob", lp.sphere(0.018, rings=1, sides=6), "black", (0.098, 0.06, 0.12))
    m.add(None, "Barrel", lp.cylinder(0.016, 0.58, 8, axis="z"), "black", (0, 0.03, -0.46))
    m.add(None, "BarrelSleeve", lp.cylinder(0.022, 0.20, 8, axis="z"), "dark", (0, 0.03, -0.32))
    m.add(None, "MuzzleBrake", lp.cylinder(0.026, 0.07, 8, axis="z"), "black", (0, 0.03, -0.77))
    m.add(None, "MuzzleBrakeRing", lp.cylinder(0.028, 0.01, 8, axis="z"), "accent", (0, 0.03, -0.735))
    m.add(None, "Stock", lp.chamfer_box(0.058, 0.15, 0.25, 0.012), "polymer", (0, -0.01, 0.30))
    m.add(None, "CheekRest", lp.chamfer_box(0.05, 0.03, 0.14, 0.008), "black", (0, 0.07, 0.30))
    m.add(None, "ButtPad", lp.chamfer_box(0.062, 0.16, 0.022, 0.006), "black", (0, -0.01, 0.43))
    # lunette
    m.add(None, "ScopeTube", lp.cylinder(0.026, 0.32, 8, axis="z"), "black", (0, 0.125, -0.02))
    m.add(None, "ScopeFront", lp.cylinder(0.034, 0.07, 8, radius_top=0.03, axis="z"), "black", (0, 0.125, -0.2))
    m.add(None, "ScopeLensFront", lp.cylinder(0.03, 0.01, 8, axis="z"), "glass", (0, 0.125, -0.238))
    m.add(None, "ScopeRear", lp.cylinder(0.03, 0.06, 8, radius_top=0.036, axis="z"), "black", (0, 0.125, 0.16))
    m.add(None, "ScopeLensRear", lp.cylinder(0.026, 0.008, 8, axis="z"), "glass", (0, 0.125, 0.194))
    m.add(None, "ScopeRing", lp.cylinder(0.038, 0.012, 8, axis="z"), "accent", (0, 0.125, 0.135))
    m.add(None, "ScopeTurret", lp.cylinder(0.014, 0.035, 8), "metal", (0, 0.158, -0.02))
    for z in (-0.12, 0.08):
        m.add(None, "ScopeMount", lp.chamfer_box(0.03, 0.04, 0.035, 0.005), "metal", (0, 0.088, z))
    # bipied replié
    for side in (-1, 1):
        m.add(None, "BipodLeg", lp.box(0.008, 0.008, 0.16), "metal", (side * 0.03, -0.045, -0.25), rot=(0, side * 4, 0))
    m.add(None, "Grip", lp.chamfer_box(0.05, 0.14, 0.065, 0.009), "polymer", (0, -0.13, 0.12), rot=(-16, 0, 0))
    m.add(None, "TriggerGuard", lp.box(0.008, 0.008, 0.095), "dark", (0, -0.082, 0.015))
    m.add(None, "Trigger", lp.box(0.006, 0.03, 0.01), "black", (0, -0.062, 0.028), rot=(12, 0, 0))
    mag = m.group(None, "Magazine", pos=(0, -0.07, -0.02))
    m.add(mag, "MagBody", lp.chamfer_box(0.04, 0.10, 0.06, 0.005), "black", (0, -0.05, 0))
    m.add(mag, "MagBase", lp.chamfer_box(0.045, 0.012, 0.065, 0.004), "accent", (0, -0.105, 0))
    m.marker(None, "Muzzle", (0, 0.03, -0.81))
    m.marker(None, "LeftHand", (0, -0.045, -0.22))
    m.marker(None, "RightHand", (0, -0.115, 0.125))
    m.marker(None, "EjectPoint", (0.045, 0.065, 0.10))
    return m
