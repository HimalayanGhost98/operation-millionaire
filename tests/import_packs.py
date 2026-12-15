"""Exercise archive transfer with synthetic files in a disposable project."""
import json
import pathlib
import subprocess
import sys
import tempfile
import zipfile

importer = pathlib.Path(__file__).resolve().parents[1] / "tools/import_free_packs.py"
packs = {
    "Downtown City MegaKit": "Exports/glTF (Godot)",
    "Universal Base Characters": "Godot - UE",
    "Universal Animation Library": "Unreal-Godot",
}
payload = bytes(range(256))
model = {"asset": {"version": "2.0"}, "buffers": [{"uri": "test%20buffer.bin", "byteLength": 256}]}

with tempfile.TemporaryDirectory() as tmp:
    root = pathlib.Path(tmp)
    output = root / "assets/quaternius"
    for case in ("license", "truncated", "complete"):
        for name, folder in packs.items():
            with zipfile.ZipFile(root / f"{name}[Standard].zip", "w") as archive:
                archive.writestr("License.txt", "fixture")
                archive.writestr(f"{folder}/../escape.gltf", "invalid")
                if case == "license" and name.startswith("Universal Animation"):
                    continue
                archive.writestr(f"{folder}/test.gltf", json.dumps(model))
                archive.writestr(f"{folder}/test buffer.bin", payload[:8] if case == "truncated" else payload)
        result = subprocess.run([sys.executable, importer, root], cwd=root, capture_output=True)
        if case == "complete":
            assert result.returncode == 0, result.stderr
            assert [p.read_bytes() for p in output.rglob("*.bin")] == [payload] * 3
            assert not list(output.rglob("escape.gltf"))
        else:
            assert result.returncode != 0 and not output.exists()
print("Archive fixture tests passed")
