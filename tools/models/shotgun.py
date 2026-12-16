"""Fusil à pompe. Avant = -Z. Points d'accroche : Muzzle, LeftHand, RightHand, EjectPoint ; groupe Magazine (cartouche du rechargement)."""
import lowpoly as lp
from models._weapon_common import weapon_materials

CATEGORY = "weapons"
NAME = "shotgun"

def build():
    m = lp.Model("Shotgun")
    weapon_materials(m)
    m.add(None, "Receiver", lp.chamfer_box(0.075, 0.095, 0.30, 0.008), "metal", (0, 0, 0))
    m.add(None, "EjectionPort", lp.box(0.004, 0.03, 0.08), "black", (0.039, 0.02, 0.02))
    m.add(None, "Stock", lp.chamfer_box(0.058, 0.13, 0.27, 0.012), "wood", (0, -0.025, 0.30), rot=(4, 0, 0))
    m.add(None, "ButtPad", lp.chamfer_box(0.062, 0.14, 0.022, 0.006), "black", (0, -0.03, 0.44))
    m.add(None, "Barrel", lp.cylinder(0.02, 0.55, 8, axis="z"), "dark", (0, 0.03, -0.38))
    m.add(None, "MuzzleEnd", lp.cylinder(0.024, 0.03, 8, axis="z"), "black", (0, 0.03, -0.665))
    m.add(None, "TubeMag", lp.cylinder(0.018, 0.45, 8, axis="z"), "metal", (0, -0.025, -0.36))
    m.add(None, "TubeCap", lp.cylinder(0.022, 0.025, 8, axis="z"), "accent", (0, -0.025, -0.595))
    m.add(None, "Pump", lp.chamfer_box(0.07, 0.07, 0.17, 0.012), "wood", (0, -0.012, -0.30))
    for z in (-0.345, -0.30, -0.255):
        m.add(None, "PumpGroove", lp.box(0.074, 0.074, 0.008), "dark", (0, -0.012, z))
    m.add(None, "BeadSight", lp.sphere(0.008, rings=1, sides=6), "accent", (0, 0.062, -0.655))
    m.add(None, "Grip", lp.chamfer_box(0.046, 0.12, 0.06, 0.008), "wood", (0, -0.11, 0.12), rot=(-12, 0, 0))
    m.add(None, "TriggerGuard", lp.box(0.008, 0.008, 0.09), "dark", (0, -0.075, 0.02))
    m.add(None, "Trigger", lp.box(0.006, 0.026, 0.01), "black", (0, -0.058, 0.032), rot=(12, 0, 0))
    # cartouches de réserve sur le côté de la crosse
    for i in range(4):
        m.add(None, "SpareShell", lp.cylinder(0.012, 0.045, 6, axis="y"), "accent", (-0.036, -0.015, 0.24 + i * 0.03), rot=(0, 0, 90))
    shell = m.group(None, "Magazine", pos=(0, -0.07, 0.02))
    m.add(shell, "Shell", lp.cylinder(0.014, 0.05, 6, axis="z"), "accent", (0, 0, 0))
    m.marker(None, "Muzzle", (0, 0.03, -0.69))
    m.marker(None, "LeftHand", (0, -0.045, -0.28))
    m.marker(None, "RightHand", (0, -0.115, 0.11))
    m.marker(None, "EjectPoint", (0.04, 0.02, 0.02))
    return m
