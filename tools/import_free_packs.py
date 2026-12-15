"""Import the Godot exports from the three original Quaternius archives.
Run with Python 3: python tools/import_free_packs.py /path/to/archives
Preserves relative texture and buffer paths; does not import FBX/OBJ duplicates.
"""
import pathlib, zipfile, sys, shutil
root = pathlib.Path(sys.argv[1])
out = pathlib.Path("assets/quaternius")
packs = {
    "Downtown City MegaKit[Standard].zip": ("city", ("Exports/glTF (Godot)/",)),
    "Universal Base Characters[Standard].zip": ("characters", ("/Godot - UE/", "/glTF (Godot)/", "/glTF (Godot -Unreal)/")),
    "Universal Animation Library[Standard].zip": ("animations", ("/Unreal-Godot/",)),
}
for name, (dest, markers) in packs.items():
    count = 0
    with zipfile.ZipFile(root / name) as archive:
        for entry in archive.infolist():
            p = pathlib.PurePosixPath(entry.filename)
            if entry.is_dir() or p.is_absolute() or ".." in p.parts:
                continue
            if not (any(m in entry.filename for m in markers) or "license" in p.name.lower()):
                continue
            target = out / dest / p
            target.parent.mkdir(parents=True, exist_ok=True)
            with archive.open(entry) as src, target.open("wb") as dst:
                shutil.copyfileobj(src, dst)
            count += 1
    if not count:
        raise RuntimeError(f"No assets imported from {name}")
    print(f"{dest}: {count} files")
