"""Import selected ambientCG CC0 materials using its public API."""
import json, pathlib, urllib.request, zipfile, io
ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "materials"
OUT.mkdir(parents=True, exist_ok=True)
manifest = []
for asset in ("Asphalt012", "Concrete034", "Bricks059"):
    url = f"https://ambientcg.com/api/v2/full_json?id={asset}&include=downloadData"
    with urllib.request.urlopen(url, timeout=60) as response:
        data = json.load(response)
    item = data["foundAssets"][0]
    downloads = item["downloadFolders"]["default"]["downloadFiletypeCategories"]["zip"]["downloads"]
    choice = next(d for d in downloads if d.get("attribute") == "1K-JPG")
    request = urllib.request.Request(choice["downloadLink"], headers={"User-Agent": "OperationMillionaire/1.0 (CC0 asset importer)", "Accept": "application/zip, application/octet-stream"})
    print(f"Downloading {asset}: {choice['downloadLink']}", flush=True)
    with urllib.request.urlopen(request, timeout=120) as response:
        archive = zipfile.ZipFile(io.BytesIO(response.read()))
    color = next(n for n in archive.namelist() if n.lower().endswith("_color.jpg"))
    target = OUT / (asset + ".jpg")
    target.write_bytes(archive.read(color))
    manifest.append({"file": target.name, "source": f"https://ambientcg.com/view?id={asset}", "license": "CC0-1.0"})
(OUT / "sources.json").write_text(json.dumps(manifest, indent=2))
