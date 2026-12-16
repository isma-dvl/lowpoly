"""Éléments de ruines : colonne, colonne brisée, mur en ruine, muret, rocher."""
import math
import random
import lowpoly as lp

CATEGORY = "props"
NAME = "column"

def _stone(m):
    m.mat("stone", (0.76, 0.68, 0.52), roughness=0.95)
    m.mat("stone_dark", (0.58, 0.51, 0.38), roughness=0.95)
    m.mat("moss", (0.40, 0.50, 0.30), roughness=1.0)

def column():
    m = lp.Model("Column")
    _stone(m)
    m.add(None, "Plinth", lp.chamfer_box(0.95, 0.3, 0.95, 0.05), "stone_dark", (0, 0.15, 0))
    m.add(None, "Shaft", lp.cylinder(0.36, 3.6, 8, radius_top=0.32), "stone", (0, 2.1, 0))
    for y in (0.9, 1.8, 2.7):
        m.add(None, "Drum", lp.cylinder(0.38, 0.08, 8), "stone_dark", (0, y, 0))
    m.add(None, "Capital", lp.chamfer_box(0.9, 0.3, 0.9, 0.05), "stone_dark", (0, 4.05, 0))
    m.add(None, "CapitalTop", lp.chamfer_box(1.0, 0.12, 1.0, 0.03), "stone", (0, 4.26, 0))
    m.collision_cylinder((0, 2.15, 0), 0.95, 4.3)
    return m

def column_broken():
    m = lp.Model("ColumnBroken")
    _stone(m)
    m.add(None, "Plinth", lp.chamfer_box(0.95, 0.3, 0.95, 0.05), "stone_dark", (0, 0.15, 0))
    m.add(None, "Shaft", lp.cylinder(0.36, 1.7, 8, radius_top=0.34), "stone", (0, 1.15, 0))
    pts = []
    for i in range(8):
        a = 2 * math.pi * i / 8
        pts.append((math.cos(a) * 0.33, 2.0 + (0.28 if i % 3 == 0 else 0.0) + (0.1 if i % 2 else 0.0), math.sin(a) * 0.33))
        pts.append((math.cos(a) * 0.34, 2.0, math.sin(a) * 0.34))
    m.add(None, "BrokenTop", lp.Mesh.hull(pts), "stone", (0, 0.0, 0))
    m.add(None, "Moss", lp.box(0.5, 0.05, 0.3), "moss", (0.1, 0.32, 0.38))
    m.add(None, "Fallen", lp.cylinder(0.3, 1.1, 8, radius_top=0.26, axis="z"), "stone_dark", (1.0, 0.3, 0.7), rot=(0, 25, 0))
    m.collision_cylinder((0, 1.1, 0), 0.95, 2.3)
    m.collision_box((1.0, 0.3, 0.7), (0.6, 0.6, 1.1), rot=(0, 25, 0), name="ColBoxFallen")
    return m

def ruin_wall():
    m = lp.Model("RuinWall")
    _stone(m)
    # mur de 4 m avec une fenêtre en arc, partiellement écroulé à droite
    m.add(None, "Left", lp.chamfer_box(1.2, 2.6, 0.5, 0.04), "stone", (-1.4, 1.3, 0))
    m.add(None, "Right", lp.chamfer_box(1.2, 1.7, 0.5, 0.04), "stone", (1.4, 0.85, 0))
    m.add(None, "Sill", lp.chamfer_box(1.7, 0.8, 0.5, 0.04), "stone", (0, 0.4, 0))
    m.add(None, "Lintel", lp.chamfer_box(1.7, 0.7, 0.5, 0.04), "stone", (-0.5, 2.25, 0), rot=(0, 0, 0))
    m.add(None, "LintelCap", lp.chamfer_box(1.2, 0.3, 0.52, 0.03), "stone_dark", (-0.75, 2.75, 0))
    for i, z in enumerate((-0.28, 0.28)):
        m.add(None, "Foot", lp.box(4.1, 0.14, 0.12), "stone_dark", (0, 0.07, z))
    m.add(None, "Rubble", lp.chamfer_box(0.6, 0.35, 0.5, 0.06), "stone_dark", (2.4, 0.17, 0.6), rot=(0, 20, 8))
    m.add(None, "Rubble2", lp.chamfer_box(0.4, 0.25, 0.4, 0.05), "stone", (2.0, 0.12, -0.55), rot=(0, -30, 0))
    m.collision_box((-1.4, 1.3, 0), (1.2, 2.6, 0.5), name="ColBoxLeft")
    m.collision_box((1.4, 0.85, 0), (1.2, 1.7, 0.5), name="ColBoxRight")
    m.collision_box((0, 0.4, 0), (1.7, 0.8, 0.5), name="ColBoxSill")
    m.collision_box((-0.5, 2.25, 0), (1.7, 0.7, 0.5), name="ColBoxLintel")
    return m

def ruin_low():
    m = lp.Model("RuinLow")
    _stone(m)
    m.add(None, "Base", lp.chamfer_box(4.0, 1.0, 0.55, 0.05), "stone", (0, 0.5, 0))
    m.add(None, "StepUp", lp.chamfer_box(1.6, 0.55, 0.5, 0.05), "stone", (-1.1, 1.25, 0))
    m.add(None, "Stub", lp.chamfer_box(0.7, 0.3, 0.5, 0.05), "stone_dark", (0.9, 1.15, 0.02), rot=(0, 8, 6))
    m.add(None, "Moss", lp.box(1.2, 0.05, 0.4), "moss", (1.0, 1.01, 0.05))
    m.collision_box((0, 0.5, 0), (4.0, 1.0, 0.55), name="ColBoxBase")
    m.collision_box((-1.1, 1.25, 0), (1.6, 0.55, 0.5), name="ColBoxStep")
    return m

def rock():
    rng = random.Random(11)
    m = lp.Model("Rock")
    m.mat("rock", (0.60, 0.55, 0.47), roughness=1.0)
    m.mat("rock_dark", (0.45, 0.41, 0.35), roughness=1.0)
    pts = []
    for lat in (-0.2, 0.35, 0.8):
        for i in range(7):
            a = 2 * math.pi * i / 7 + rng.uniform(-0.25, 0.25)
            r = 1.0 * math.cos(lat) * rng.uniform(0.75, 1.1)
            pts.append((math.cos(a) * r, 0.6 + math.sin(lat) * 0.9 * rng.uniform(0.8, 1.1), math.sin(a) * r * 0.85))
    pts.append((0.1, 1.5, 0.0))
    m.add(None, "Boulder", lp.Mesh.hull(pts), "rock", (0, 0, 0))
    m.add(None, "SmallRock", lp.Mesh.hull([(0.4 * math.cos(a) + 1.1, 0.0 + (0.4 if i % 2 else 0.1), 0.35 * math.sin(a) + 0.6) for i, a in enumerate([k * math.pi / 3 for k in range(6)])]), "rock_dark", (0, 0, 0))
    m.collision_cylinder((0, 0.7, 0), 1.9, 1.4)
    return m

MODELS = [("column", column), ("column_broken", column_broken), ("ruin_wall", ruin_wall), ("ruin_low", ruin_low), ("rock", rock)]

def build():
    return column()

def build_all():
    return [(name, fn()) for name, fn in MODELS]
