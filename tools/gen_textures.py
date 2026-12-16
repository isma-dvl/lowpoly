#!/usr/bin/env python3
"""Génère les textures de décor (assets/textures/*.png) : PNG gris clair qui seront teintés par le matériau.
Sans dépendance : écrit le PNG à la main (zlib).   Utilisation : python3 tools/gen_textures.py"""
import os
import random
import struct
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "assets", "textures")
SIZE = 128

def write_png(path, pixels):
    raw = b"".join(b"\x00" + bytes(row) for row in pixels)
    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0)) \
        + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)

def make(name, shade, tint=(1.0, 1.0, 1.0), noise=0.05, seed=1):
    rng = random.Random(seed)
    rows = []
    for y in range(SIZE):
        row = []
        for x in range(SIZE):
            v = shade(x, y) + rng.uniform(-noise, noise)
            v = max(0.0, min(1.0, v))
            row.extend((int(v * tint[0] * 255), int(v * tint[1] * 255), int(v * tint[2] * 255)))
        rows.append(row)
    write_png(os.path.join(OUT, name + ".png"), rows)

def concrete(x, y):          # dalles de béton, joints tous les 64 px
    if x % 64 < 2 or y % 64 < 2: return 0.55
    if x % 32 < 1 or y % 32 < 1: return 0.76
    return 0.86

def panel(x, y):             # panneaux de mur
    if y % 32 < 2: return 0.55
    if x % 64 < 2 and (y // 32) % 2 == 0: return 0.60
    if x % 64 < 2 and (y // 32) % 2 == 1 and x >= 32: return 0.60
    return 0.86

def stone(x, y):             # blocs de pierre décalés
    row = y // 32
    offset = 32 if row % 2 else 0
    if y % 32 < 2: return 0.52
    if (x + offset) % 64 < 2: return 0.56
    return 0.88 - 0.06 * ((x // 8 + y // 8) % 2)

def sand(x, y):              # sable : dunettes douces
    return 0.88 + 0.05 * (((x // 6) + (y // 10)) % 3 - 1)

def metal(x, y):             # plaques métalliques rivetées
    if x % 64 < 2 or y % 64 < 2: return 0.50
    if (x % 64) in (6, 7, 56, 57) and (y % 64) in (6, 7, 56, 57): return 0.98
    return 0.80

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    make("concrete", concrete, seed=1)
    make("panel", panel, seed=2)
    make("stone", stone, seed=3, noise=0.04)
    make("sand", sand, seed=4, noise=0.06)
    make("metal", metal, seed=5, noise=0.03)
    print("textures écrites dans", OUT)
