"""Fetch OSM Oceanfront geometry; preserve coordinates and attribution.
Run: python tools/import_oceanfront.py
"""
import json, math, urllib.request, urllib.parse
from pathlib import Path

BBOX = "36.830,-75.990,36.864,-75.969"
QUERY = f'[out:json][timeout:90];(way["highway"]({BBOX});way["building"]({BBOX});way["man_made"="pier"]({BBOX});way["natural"="coastline"]({BBOX}););out geom;'
ORIGIN = (36.846, -75.974)
def project(lat, lon):
    return [round((lon-ORIGIN[1])*111320*math.cos(math.radians(ORIGIN[0])),2), round((ORIGIN[0]-lat)*111320,2)]
def main():
    req = urllib.request.Request("https://overpass-api.de/api/interpreter", data=urllib.parse.urlencode({"data":QUERY}).encode(), headers={"User-Agent":"OperationMillionaireMapImporter/1.0"})
    with urllib.request.urlopen(req, timeout=120) as response:
        raw=json.load(response)
    features=[]
    for e in raw.get("elements",[]):
        points=[project(p["lat"],p["lon"]) for p in e.get("geometry",[])]
        if len(points)<2: continue
        tags=e.get("tags",{})
        features.append({"id":e["id"],"tags":tags,"points":points})
    if not any("highway" in f["tags"] for f in features) or not any("building" in f["tags"] for f in features):
        raise RuntimeError("Incomplete map response")
    dest=Path(__file__).resolve().parents[1]/"data"/"oceanfront.json"
    dest.parent.mkdir(exist_ok=True)
    temp=dest.with_suffix(".tmp")
    temp.write_text(json.dumps({"attribution":"© OpenStreetMap contributors, ODbL","origin":ORIGIN,"units":"meters","features":features},separators=(",",":")))
    temp.replace(dest)
    print(f"Imported {len(features)} features to {dest}")
if __name__=="__main__":
    main()
