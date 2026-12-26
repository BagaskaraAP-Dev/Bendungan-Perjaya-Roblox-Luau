# Copyright (C) 2026 Bagaskara Amukti Palapa
"""Membaca BendunganPerjaya.rbxlx dan menulis semua part ke format ringan untuk browser.

Pemakaian: python ekspor_part.py ../BendunganPerjaya.rbxlx data
Keluaran:  data/part.bin (36 byte per part) dan data/part.json (jumlah per bentuk, papan tulisan, lampu)
"""
import base64
import json
import struct
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

import numpy as np

SHAPES = ["box", "wedge", "corner", "cylinder", "ball"]
PARTS = {"Part", "WedgePart", "CornerWedgePart", "SpawnLocation"}
WALLS = {"Batas"}  # dinding tak terlihat di tepi map


def prop(item, name):
    for p in item.find("Properties"):
        if p.get("name") == name:
            return p
    return None


def text(item, name, default=""):
    p = prop(item, name)
    return default if p is None or p.text is None else p.text


def frame(p):
    v = {c.tag: float(c.text) for c in p}
    m = np.eye(4)
    m[:3, 3] = v["X"], v["Y"], v["Z"]
    for r in range(3):
        for c in range(3):
            m[r, c] = v[f"R{r}{c}"]
    return m


def quaternion(m):
    t = m[0, 0] + m[1, 1] + m[2, 2]
    if t > 0:
        s = np.sqrt(t + 1) * 2
        return (m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, s / 4
    i = int(np.argmax([m[0, 0], m[1, 1], m[2, 2]]))
    j, k = (i + 1) % 3, (i + 2) % 3
    s = np.sqrt(max(1 + m[i, i] - m[j, j] - m[k, k], 1e-12)) * 2
    q = [0, 0, 0, (m[k, j] - m[j, k]) / s]
    q[i], q[j], q[k] = s / 4, (m[j, i] + m[i, j]) / s, (m[k, i] + m[i, k]) / s
    return tuple(q)


def attributes(item):
    raw = text(item, "AttributesSerialize").strip()
    if not raw:
        return {}
    data, out, at = base64.b64decode(raw), {}, 4
    for _ in range(struct.unpack_from("<I", data)[0]):
        n = struct.unpack_from("<I", data, at)[0]
        key, at = data[at + 4:at + 4 + n].decode(), at + 4 + n
        kind, at = data[at], at + 1
        if kind != 2:
            break
        n = struct.unpack_from("<I", data, at)[0]
        out[key], at = data[at + 4:at + 4 + n].decode(), at + 4 + n
    return out


def read(item):
    kind, name = item.get("class"), text(item, "Name")
    size = [float(c.text) for c in prop(item, "size")]
    shape = {"WedgePart": 1, "CornerWedgePart": 2}.get(kind)
    if shape is None:
        shape = {"0": 4, "1": 0, "2": 3}[text(item, "shape", "1")]
    if shape == 3:
        size = [size[0], min(size[1:]), min(size[1:])]
    elif shape == 4:
        size = [min(size)] * 3
    color = int(text(item, "Color3uint8", "4288914085")) & 0xFFFFFF
    return {
        "name": name, "shape": shape, "size": size, "color": color,
        "at": frame(prop(item, "CFrame")), "clear": float(text(item, "Transparency", "0")),
        "shadow": text(item, "CastShadow", "true") == "true",
    }


def main(source, target):
    root = ET.parse(source).getroot()
    parts, signs, lights, spots, vehicles = [], [], [], [], {}

    def walk(item, path):
        kind, name = item.get("class"), text(item, "Name", "?")
        if kind in PARTS and name not in WALLS:
            part = read(item)
            tpl = attributes(item).get("Template")
            if tpl:
                spots.append((tpl, part["at"]))
            for child in item.findall("Item"):
                if child.get("class") == "SurfaceGui":
                    lines = []
                    for label in child.findall("Item"):
                        c = prop(label, "TextColor3")
                        rgb = [round(float(v.text) * 255) for v in c] if c is not None else [250, 246, 236]
                        ud = {v.tag: float(v.text) for v in prop(label, "Size")}
                        ps = {v.tag: float(v.text) for v in prop(label, "Position")}
                        lines.append([text(label, "Text"), round(ps["YS"], 3), round(ud["YS"], 3), rgb])
                    signs.append({"face": int(text(child, "Face")), "at": part["at"], "size": part["size"], "lines": lines})
                elif child.get("class") == "PointLight":
                    lights.append([round(v, 2) for v in part["at"][:3, 3]] + [float(text(child, "Range", "8"))])
            if part["clear"] < 0.95:
                parts.append(part)
        for child in item.findall("Item"):
            walk(child, path + [name])

    for service in root.findall("Item"):
        if service.get("class") == "Workspace":
            for child in service.findall("Item"):
                if child.get("class") == "Folder":
                    walk(child, [])
        elif service.get("class") == "ServerStorage":
            for folder in service.findall("Item"):
                if text(folder, "Name") == "Kendaraan":
                    for model in folder.findall("Item"):
                        vehicles[text(model, "Name")] = [
                            read(p) for p in model.iter("Item") if p.get("class") in PARTS
                        ]

    # Kendaraan ditaruh di titik parkirnya, sama seperti VehicleServer di dalam game
    for tpl, at in spots:
        for piece in vehicles[tpl]:
            if piece["clear"] < 0.95:
                parts.append({**piece, "at": at @ piece["at"]})

    # Urutan: per bentuk, lalu yang membuat bayangan lebih dulu
    def group(p):
        if p["name"] == "Sheet":
            return 3
        if p["name"] in ("Bulb", "HeadLamp"):
            return 2
        if p["name"] == "Window":
            return 4
        return 0 if p["shadow"] else 1

    parts.sort(key=lambda p: (group(p), p["shape"]))
    runs, blob = [], bytearray()
    for p in parts:
        key = [group(p), SHAPES[p["shape"]]]
        if not runs or runs[-1][:2] != key:
            runs.append(key + [0])
        runs[-1][2] += 1
        q = quaternion(p["at"][:3, :3])
        c = p["color"]
        blob += struct.pack("<6f4h", *p["at"][:3, 3], *p["size"], *(round(max(-1, min(1, v)) * 32767) for v in q))
        blob += struct.pack("<4B", c >> 16 & 255, c >> 8 & 255, c & 255, 0)
    out = Path(target)
    (out / "part.bin").write_bytes(blob)
    for s in signs:
        s["at"] = [round(float(v), 4) for v in s["at"].T.flatten()]
        s["size"] = [round(v, 3) for v in s["size"]]
    (out / "part.json").write_text(json.dumps({"runs": runs, "signs": signs, "lights": [[float(v) for v in l] for l in lights]}, ensure_ascii=False))
    print(len(parts), "part", runs, len(signs), "papan", len(lights), "lampu", len(blob), "byte")


main(sys.argv[1], sys.argv[2])
