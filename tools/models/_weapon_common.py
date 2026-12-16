"""Matériaux communs aux armes (noms utilisés par le jeu : 'accent' est recolorable)."""
import lowpoly as lp

def weapon_materials(m):
    m.mat("metal", (0.17, 0.19, 0.22), metallic=0.6, roughness=0.45)
    m.mat("dark", (0.09, 0.10, 0.12), metallic=0.3, roughness=0.6)
    m.mat("black", (0.04, 0.045, 0.05), metallic=0.3, roughness=0.55)
    m.mat("polymer", (0.22, 0.21, 0.19), roughness=0.85)
    m.mat("wood", (0.36, 0.24, 0.14), roughness=0.8)
    m.mat("accent", (0.10, 0.62, 0.66), metallic=0.2, roughness=0.5)
