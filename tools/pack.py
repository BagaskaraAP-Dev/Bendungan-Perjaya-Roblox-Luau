# Copyright (C) 2026 Bagaskara Amukti Palapa
"""Mengemas folder src/ menjadi satu file place Roblox (.rbxlx).

Pemakaian:  python tools/pack.py [file_keluaran]

Aturan nama file di src/:
  Nama.client.luau -> LocalScript
  Nama.server.luau -> Script
  Nama.luau        -> ModuleScript
  init.luau        -> isi ModuleScript untuk folder itu sendiri
  meta.json        -> mengganti class folder, misalnya menjadi ScreenGui
"""
import itertools
import json
import sys
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "src"

SERVICES = {
    "Workspace": {
        "bool": {"StreamingEnabled": "true"},
        "int": {"StreamingMinRadius": "220", "StreamingTargetRadius": "900"},
    },
    "Lighting": {
        "bool": {"PrioritizeLightingQuality": "false", "GlobalShadows": "true"},
        "token": {"LightingStyle": "1"},  # 1 = Soft, bayangannya ringan untuk HP
    },
    "ReplicatedStorage": {},
    "ServerStorage": {},
    "ServerScriptService": {},
    "StarterGui": {"token": {"ScreenOrientation": "4"}},  # 4 = mengikuti putaran ponsel, tegak maupun mendatar
    "StarterPlayer": {"float": {"CameraMaxZoomDistance": "120"}},
    "SoundService": {},
    "TextChatService": {"token": {"ChatVersion": "1"}},  # 1 = sistem obrolan baru, 0 = lama
}

_ids = itertools.count(1)


def props_xml(props):
    rows = []
    for kind, values in props.items():
        for name, value in values.items():
            rows.append(f'<{kind} name="{name}">{escape(str(value))}</{kind}>')
    return "".join(rows)


def item(class_name, props, children=""):
    return (
        f'<Item class="{class_name}" referent="RBX{next(_ids):08X}">'
        f"<Properties>{props_xml(props)}</Properties>{children}</Item>\n"
    )


def script_item(class_name, name, path):
    return {
        "class": class_name,
        "props": {"string": {"Name": name}, "ProtectedString": {"Source": path.read_text(encoding="utf-8")}},
    }


def folder_children(folder):
    out = []
    for path in sorted(folder.iterdir()):
        if path.name in ("meta.json", "init.luau"):
            continue
        if path.is_dir():
            out.append(folder_item(path))
        elif path.name.endswith(".client.luau"):
            node = script_item("LocalScript", path.name[: -len(".client.luau")], path)
            out.append(item(node["class"], node["props"]))
        elif path.name.endswith(".server.luau"):
            node = script_item("Script", path.name[: -len(".server.luau")], path)
            out.append(item(node["class"], node["props"]))
        elif path.suffix == ".luau":
            node = script_item("ModuleScript", path.stem, path)
            out.append(item(node["class"], node["props"]))
    return "".join(out)


def folder_item(folder):
    init, meta = folder / "init.luau", folder / "meta.json"
    if init.exists():
        node = script_item("ModuleScript", folder.name, init)
        return item(node["class"], node["props"], folder_children(folder))
    class_name, props = "Folder", {}
    if meta.exists():
        data = json.loads(meta.read_text(encoding="utf-8"))
        class_name = data.pop("className")
        props = data
    props.setdefault("string", {})["Name"] = folder.name
    return item(class_name, props, folder_children(folder))


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "BendunganPerjaya-kode.rbxlx"
    body = []
    for service, props in SERVICES.items():
        folder = SRC / service
        children = folder_children(folder) if folder.is_dir() else ""
        body.append(item(service, {"string": {"Name": service}, **props}, children))
    out.write_text('<roblox version="4">\n' + "".join(body) + "</roblox>\n", encoding="utf-8")
    print(f"{out} ({out.stat().st_size / 1024:.0f} KB)")


if __name__ == "__main__":
    main()
