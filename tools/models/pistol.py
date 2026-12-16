"""Pistolet. Avant = -Z. Points d'accroche : Muzzle, LeftHand, RightHand, EjectPoint ; groupe Magazine."""
import lowpoly as lp
from models._weapon_common import weapon_materials

CATEGORY = "weapons"
NAME = "pistol"

def build():
    m = lp.Model("Pistol")
    weapon_materials(m)
    m.add(None, "Slide", lp.chamfer_box(0.04, 0.045, 0.22, 0.006), "metal", (0, 0.03, -0.02))
    for i in range(5):
        m.add(None, "SlideSerration", lp.box(0.044, 0.036, 0.006), "dark", (0, 0.03, 0.045 + i * 0.012))
    m.add(None, "EjectionPort", lp.box(0.004, 0.02, 0.05), "black", (0.021, 0.036, -0.03))
    m.add(None, "Frame", lp.chamfer_box(0.036, 0.05, 0.2, 0.006), "dark", (0, -0.012, 0.02))
    m.add(None, "BarrelTip", lp.cylinder(0.011, 0.04, 8, axis="z"), "black", (0, 0.03, -0.14))
    m.add(None, "Grip", lp.chamfer_box(0.04, 0.13, 0.062, 0.008), "polymer", (0, -0.085, 0.09), rot=(-10, 0, 0))
    m.add(None, "GripPanelL", lp.box(0.004, 0.09, 0.045), "accent", (-0.0215, -0.085, 0.09), rot=(-10, 0, 0))
    m.add(None, "GripPanelR", lp.box(0.004, 0.09, 0.045), "accent", (0.0215, -0.085, 0.09), rot=(-10, 0, 0))
    m.add(None, "TriggerGuard", lp.box(0.008, 0.008, 0.075), "dark", (0, -0.052, 0.0))
    m.add(None, "TriggerGuardFront", lp.box(0.008, 0.03, 0.008), "dark", (0, -0.038, -0.038))
    m.add(None, "Trigger", lp.box(0.006, 0.024, 0.008), "black", (0, -0.036, 0.0), rot=(12, 0, 0))
    m.add(None, "FrontSight", lp.box(0.008, 0.014, 0.012), "black", (0, 0.058, -0.115))
    m.add(None, "RearSight", lp.box(0.022, 0.014, 0.012), "black", (0, 0.058, 0.07))
    mag = m.group(None, "Magazine", pos=(0, -0.04, 0.09))
    m.add(mag, "MagBody", lp.chamfer_box(0.03, 0.07, 0.05, 0.004), "black", (0, -0.07, 0.005), rot=(-10, 0, 0))
    m.add(mag, "MagBase", lp.chamfer_box(0.034, 0.012, 0.056, 0.004), "accent", (0, -0.108, 0.018), rot=(-10, 0, 0))
    m.marker(None, "Muzzle", (0, 0.03, -0.17))
    m.marker(None, "LeftHand", (-0.035, -0.12, 0.08))
    m.marker(None, "RightHand", (0, -0.085, 0.10))
    m.marker(None, "EjectPoint", (0.022, 0.036, -0.03))
    return m
