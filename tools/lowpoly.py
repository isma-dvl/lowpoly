#!/usr/bin/env python3
"""
lowpoly.py - petite bibliothèque pour créer des modèles low-poly en code
et les exporter en .glb (glTF binaire), sans aucune dépendance (Python 3 seul).

Conventions (identiques à Godot) :
  - 1 unité = 1 mètre, Y vers le haut, l'AVANT d'un objet est -Z.
  - Les couleurs se donnent en sRGB (comme dans l'éditeur Godot) : (r, g, b) entre 0 et 1.
  - Chaque pièce est un noeud nommé avec son propre matériau nommé : tout reste modifiable
    ensuite dans Godot ou Blender (déplacer, recolorer, supprimer une pièce...).
  - Un noeud vide (marker) sert de point d'accroche : "Muzzle", "LeftHand", "RightHand"...
"""
import json
import math
import os
import struct
from itertools import combinations

# ----------------------------------------------------------------- maths 3D

def sub(a, b): return (a[0] - b[0], a[1] - b[1], a[2] - b[2])
def add(a, b): return (a[0] + b[0], a[1] + b[1], a[2] + b[2])
def mul(a, k): return (a[0] * k, a[1] * k, a[2] * k)
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def length(a): return math.sqrt(dot(a, a))
def normalize(a):
    l = length(a)
    return (a[0] / l, a[1] / l, a[2] / l) if l > 1e-12 else (0.0, 0.0, 0.0)

def euler_to_quat(rx, ry, rz):
    """Degrés -> quaternion (x, y, z, w). Ordre : X puis Y puis Z (axes du monde)."""
    def axis_quat(axis, deg):
        h = math.radians(deg) / 2.0
        s = math.sin(h)
        return (axis[0] * s, axis[1] * s, axis[2] * s, math.cos(h))
    def qmul(a, b):
        ax, ay, az, aw = a
        bx, by, bz, bw = b
        return (aw * bx + ax * bw + ay * bz - az * by,
                aw * by - ax * bz + ay * bw + az * bx,
                aw * bz + ax * by - ay * bx + az * bw,
                aw * bw - ax * bx - ay * by - az * bz)
    q = axis_quat((1, 0, 0), rx)
    q = qmul(axis_quat((0, 1, 0), ry), q)
    q = qmul(axis_quat((0, 0, 1), rz), q)
    return q

def srgb_to_linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

# ----------------------------------------------------------------- maillages

class Mesh:
    """Maillage à facettes plates : liste de faces (normale, [points])."""

    def __init__(self, faces):
        self.faces = faces

    @staticmethod
    def hull(points, eps=1e-6):
        """Enveloppe convexe d'un nuage de points -> maillage à faces planes."""
        pts = []
        seen = set()
        for p in points:
            key = (round(p[0], 6), round(p[1], 6), round(p[2], 6))
            if key not in seen:
                seen.add(key)
                pts.append((float(p[0]), float(p[1]), float(p[2])))
        n = len(pts)
        center = (sum(p[0] for p in pts) / n, sum(p[1] for p in pts) / n, sum(p[2] for p in pts) / n)
        planes = []  # (normale sortante, d)
        for i, j, k in combinations(range(n), 3):
            nrm = cross(sub(pts[j], pts[i]), sub(pts[k], pts[i]))
            l = length(nrm)
            if l < eps:
                continue
            nrm = (nrm[0] / l, nrm[1] / l, nrm[2] / l)
            d = dot(nrm, pts[i])
            above = below = False
            for p in pts:
                s = dot(nrm, p) - d
                if s > 1e-5:
                    above = True
                elif s < -1e-5:
                    below = True
                if above and below:
                    break
            if above and below:
                continue
            if above:  # tous les points sont au-dessus : on retourne pour que la normale sorte
                nrm = (-nrm[0], -nrm[1], -nrm[2])
                d = -d
            if dot(nrm, center) - d > 0:  # sécurité : la normale doit regarder vers l'extérieur
                nrm = (-nrm[0], -nrm[1], -nrm[2])
                d = -d
            duplicate = False
            for (pn, pd) in planes:
                if abs(dot(pn, nrm) - 1.0) < 1e-5 and abs(pd - d) < 1e-5:
                    duplicate = True
                    break
            if not duplicate:
                planes.append((nrm, d))
        faces = []
        for nrm, d in planes:
            coplanar = [p for p in pts if abs(dot(nrm, p) - d) < 1e-5]
            if len(coplanar) < 3:
                continue
            c = (sum(p[0] for p in coplanar) / len(coplanar), sum(p[1] for p in coplanar) / len(coplanar),
                 sum(p[2] for p in coplanar) / len(coplanar))
            helper = (1, 0, 0) if abs(nrm[0]) < 0.9 else (0, 1, 0)
            u = normalize(cross(helper, nrm))
            v = cross(nrm, u)
            coplanar.sort(key=lambda p: math.atan2(dot(sub(p, c), v), dot(sub(p, c), u)))
            faces.append((nrm, coplanar))
        return Mesh(faces)

    def triangles(self):
        """Renvoie (positions, normales, indices) à plat : une face = ses propres sommets."""
        positions, normals, indices = [], [], []
        for nrm, poly in self.faces:
            base = len(positions)
            for p in poly:
                positions.append(p)
                normals.append(nrm)
            for i in range(1, len(poly) - 1):
                indices.extend((base, base + i, base + i + 1))
        return positions, normals, indices


# ----------------------------------------------------------------- primitives

def box(sx, sy, sz):
    hx, hy, hz = sx / 2, sy / 2, sz / 2
    return Mesh.hull([(x * hx, y * hy, z * hz) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)])

def chamfer_box(sx, sy, sz, b):
    """Boîte aux arêtes biseautées (b = taille du biseau) : bien plus 'finie' qu'un cube."""
    hx, hy, hz = sx / 2, sy / 2, sz / 2
    b = min(b, hx * 0.9, hy * 0.9, hz * 0.9)
    pts = []
    for x in (-1, 1):
        for y in (-1, 1):
            for z in (-1, 1):
                pts.append((x * hx, y * (hy - b), z * (hz - b)))
                pts.append((x * (hx - b), y * hy, z * (hz - b)))
                pts.append((x * (hx - b), y * (hy - b), z * hz))
    return Mesh.hull(pts)

def frustum(bottom_x, bottom_z, top_x, top_z, h):
    """Boîte effilée (base et sommet de tailles différentes)."""
    pts = []
    for x in (-1, 1):
        for z in (-1, 1):
            pts.append((x * bottom_x / 2, -h / 2, z * bottom_z / 2))
            pts.append((x * top_x / 2, h / 2, z * top_z / 2))
    return Mesh.hull(pts)

def cylinder(radius, height, sides=8, radius_top=None, axis="y", twist=0.0):
    """Cylindre (ou cône tronqué) à `sides` côtés. axis : 'x', 'y' ou 'z'."""
    rt = radius if radius_top is None else radius_top
    pts = []
    for i in range(sides):
        a = 2 * math.pi * (i + twist) / sides
        pts.append((math.cos(a) * radius, -height / 2, math.sin(a) * radius))
        pts.append((math.cos(a) * rt, height / 2, math.sin(a) * rt))
    if axis == "z":
        pts = [(p[0], p[2], p[1]) for p in pts]
    elif axis == "x":
        pts = [(p[1], p[0], p[2]) for p in pts]
    return Mesh.hull(pts)

def sphere(radius, rings=3, sides=10, squash=1.0, hemisphere=False):
    """Sphère low-poly (rings = anneaux de chaque côté de l'équateur)."""
    pts = []
    lat_min = 0 if hemisphere else -rings
    for r in range(lat_min, rings + 1):
        lat = (math.pi / 2) * r / rings
        y = math.sin(lat) * radius * squash
        ring_r = math.cos(lat) * radius
        if abs(ring_r) < 1e-6:
            pts.append((0.0, y, 0.0))
            continue
        for i in range(sides):
            a = 2 * math.pi * i / sides
            pts.append((math.cos(a) * ring_r, y, math.sin(a) * ring_r))
    return Mesh.hull(pts)

def wedge(sx, sy, sz):
    """Prisme triangulaire (rampe) : bas plat, pente montant vers -Z."""
    hx, hz = sx / 2, sz / 2
    pts = []
    for x in (-1, 1):
        pts.extend([(x * hx, 0, -hz), (x * hx, 0, hz), (x * hx, sy, -hz)])
    return Mesh.hull(pts)

# ----------------------------------------------------------------- modèle / glTF

class Node:
    def __init__(self, name, mesh=None, material=None, pos=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
        self.name = name
        self.mesh = mesh
        self.material = material
        self.pos = pos
        self.rot = rot
        self.scale = scale
        self.children = []


class Model:
    def __init__(self, name):
        self.root = Node(name)
        self.materials = {}

    def mat(self, name, color, metallic=0.0, roughness=0.8, emissive=None):
        self.materials[name] = {"color": color, "metallic": metallic, "roughness": roughness, "emissive": emissive}
        return name

    def add(self, parent, name, mesh, material, pos=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
        node = Node(name, mesh, material, pos, rot, scale)
        (parent or self.root).children.append(node)
        return node

    def group(self, parent, name, pos=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
        node = Node(name, pos=pos, rot=rot, scale=scale)
        (parent or self.root).children.append(node)
        return node

    def marker(self, parent, name, pos=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
        """Point d'accroche (noeud vide) : Muzzle, LeftHand, RightHand, Attach..."""
        return self.group(parent, name, pos, rot, scale)

    def collision_box(self, pos, size, rot=(0, 0, 0), name="ColBox"):
        """Zone de collision parallélépipédique (le jeu la lit : 'scale' = dimensions en mètres)."""
        return self.group(None, name, pos, rot, size)

    def collision_cylinder(self, pos, diameter, height, name="ColCyl"):
        """Zone de collision cylindrique verticale."""
        return self.group(None, name, pos, (0, 0, 0), (diameter, height, diameter))

    def no_collision(self):
        """Décor sans collision (lampes suspendues...)."""
        return self.group(None, "ColNone")

    # ---------------------------------------------------------- export
    def save(self, path):
        gltf_nodes, gltf_meshes, accessors, views = [], [], [], []
        blob = bytearray()
        mat_names = list(self.materials.keys())

        def add_view(data, target=None):
            while len(blob) % 4:
                blob.append(0)
            view = {"buffer": 0, "byteOffset": len(blob), "byteLength": len(data)}
            if target:
                view["target"] = target
            blob.extend(data)
            views.append(view)
            return len(views) - 1

        def build_node(node):
            index = len(gltf_nodes)
            entry = {"name": node.name}
            gltf_nodes.append(entry)
            if tuple(node.pos) != (0, 0, 0):
                entry["translation"] = [float(c) for c in node.pos]
            if tuple(node.rot) != (0, 0, 0):
                entry["rotation"] = [float(c) for c in euler_to_quat(*node.rot)]
            if tuple(node.scale) != (1, 1, 1):
                entry["scale"] = [float(c) for c in node.scale]
            if node.mesh is not None:
                positions, normals, indices = node.mesh.triangles()
                pos_bytes = b"".join(struct.pack("<3f", *p) for p in positions)
                nrm_bytes = b"".join(struct.pack("<3f", *n) for n in normals)
                use16 = len(positions) < 65535
                idx_bytes = struct.pack("<%d%s" % (len(indices), "H" if use16 else "I"), *indices)
                pv = add_view(pos_bytes, 34962)
                nv = add_view(nrm_bytes, 34962)
                iv = add_view(idx_bytes, 34963)
                mins = [min(p[i] for p in positions) for i in range(3)]
                maxs = [max(p[i] for p in positions) for i in range(3)]
                accessors.append({"bufferView": pv, "componentType": 5126, "count": len(positions), "type": "VEC3", "min": mins, "max": maxs})
                pa = len(accessors) - 1
                accessors.append({"bufferView": nv, "componentType": 5126, "count": len(normals), "type": "VEC3"})
                na = len(accessors) - 1
                accessors.append({"bufferView": iv, "componentType": 5123 if use16 else 5125, "count": len(indices), "type": "SCALAR"})
                ia = len(accessors) - 1
                gltf_meshes.append({"name": node.name, "primitives": [{
                    "attributes": {"POSITION": pa, "NORMAL": na}, "indices": ia,
                    "material": mat_names.index(node.material)}]})
                entry["mesh"] = len(gltf_meshes) - 1
            kids = [build_node(c) for c in node.children]
            if kids:
                entry["children"] = kids
            return index

        root_index = build_node(self.root)
        materials = []
        for name in mat_names:
            m = self.materials[name]
            lin = [srgb_to_linear(c) for c in m["color"][:3]]
            alpha = m["color"][3] if len(m["color"]) > 3 else 1.0
            entry = {"name": name, "pbrMetallicRoughness": {
                "baseColorFactor": lin + [alpha], "metallicFactor": m["metallic"], "roughnessFactor": m["roughness"]}}
            if m["emissive"] is not None:
                entry["emissiveFactor"] = [srgb_to_linear(c) for c in m["emissive"]]
            if alpha < 1.0:
                entry["alphaMode"] = "BLEND"
            materials.append(entry)

        document = {
            "asset": {"version": "2.0", "generator": "LowPoly tools (tools/lowpoly.py)"},
            "scene": 0, "scenes": [{"nodes": [root_index]}], "nodes": gltf_nodes, "meshes": gltf_meshes,
            "materials": materials, "accessors": accessors, "bufferViews": views,
            "buffers": [{"byteLength": len(blob)}]}
        json_bytes = json.dumps(document, separators=(",", ":")).encode("utf-8")
        while len(json_bytes) % 4:
            json_bytes += b" "
        while len(blob) % 4:
            blob.append(0)
        total = 12 + 8 + len(json_bytes) + 8 + len(blob)
        os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
        with open(path, "wb") as f:
            f.write(struct.pack("<4sII", b"glTF", 2, total))
            f.write(struct.pack("<I4s", len(json_bytes), b"JSON"))
            f.write(json_bytes)
            f.write(struct.pack("<I4s", len(blob), b"BIN\x00"))
            f.write(bytes(blob))
        return total
