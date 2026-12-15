"""Import the Godot exports from the three original Quaternius archives.
Run with Python 3: python tools/import_free_packs.py /path/to/archives
Preserves relative texture and buffer paths; does not import FBX/OBJ duplicates.
"""
import json, pathlib, zipfile, sys, shutil, tempfile
from urllib.parse import unquote
root = pathlib.Path(sys.argv[1])
out = pathlib.Path("assets/quaternius")
packs = {
    "Downtown City MegaKit[Standard].zip": ("city", ("Exports/glTF (Godot)/",)),
    "Universal Base Characters[Standard].zip": ("characters", ("/Godot - UE/", "/glTF (Godot)/", "/glTF (Godot -Unreal)/")),
    "Universal Animation Library[Standard].zip": ("animations", ("/Unreal-Godot/",)),
}
def validate(folder):
    models = [p for p in folder.rglob("*") if p.suffix.lower() in {".gltf", ".glb"}]
    if not models:
        raise ValueError(f"No Godot models found in {folder.name}")
    for path in models:
        if path.suffix.lower() == ".glb":
            with path.open("rb") as stream:
                header = stream.read(12)
            if header[:8] != b"glTF\x02\x00\x00\x00" or int.from_bytes(header[8:], "little") != path.stat().st_size:
                raise ValueError(f"Invalid GLB header: {path}")
            continue
        model = json.loads(path.read_bytes())
        if model["asset"]["version"] != "2.0":
            raise ValueError(f"Expected glTF 2.0: {path}")
        for source in model.get("buffers", []) + model.get("images", []):
            uri = source.get("uri", "")
            if not uri or uri.startswith("data:"):
                continue
            resource = (path.parent / unquote(uri)).resolve()
            resource.relative_to(folder.resolve())
            if not resource.is_file() or resource.stat().st_size < source.get("byteLength", 1):
                raise ValueError(f"Missing or incomplete dependency {uri} in {path}")
    print(f"{folder.name}: {len(models)} models")


# Validate all three archives before writing any project files.
with tempfile.TemporaryDirectory() as temporary:
    staging = pathlib.Path(temporary)
    for name, (dest, markers) in packs.items():
        with zipfile.ZipFile(root / name) as archive:
            for entry in archive.infolist():
                p = pathlib.PurePosixPath(entry.filename)
                if entry.is_dir() or p.is_absolute() or ".." in p.parts or "\\" in entry.filename:
                    continue
                if not (any(m in "/" + entry.filename for m in markers) or "license" in p.name.lower()):
                    continue
                target = staging / dest / p
                target.parent.mkdir(parents=True, exist_ok=True)
                with archive.open(entry) as src, target.open("xb") as dst:
                    shutil.copyfileobj(src, dst)
        validate(staging / dest)
    shutil.copytree(staging, out, dirs_exist_ok=True)
