# Operation Millionaire asset provenance

Quaternius provided three free Standard editions under CC0 1.0. The release uses selected exports, not the source ZIPs. Licenses accompany the derived files in `assets/quaternius`.

| Pack | Shipped subset |
| --- | --- |
| Downtown City MegaKit | Three buildings, planter, AC unit and resized diffuse maps |
| Universal Base Characters | Two full-body rigs, two hairstyles and vertex-colored outfits |
| Universal Animation Library | Idle, walk, jog, driver, seated and talking clips |

To rebuild, install Pillow and run `python3 tools/game_assets.py /path/to/archives` with the three Standard archives. The script maps rotation tracks by bone name. Game code handles translation. Use Godot 4.4.1 to reimport and retain the checked-in mobile texture settings.

[Kenney Car Kit 3.1](https://kenney.nl/assets/car-kit) is CC0. The files came from [this pinned mirror](https://github.com/Arslan12216775/kenney_car-kit/tree/153591d606970058a4d0e44aeadf435c2d3f89ed/Models/GLB%20format). Only the sedan, SUV, sports sedan, truck, van, taxi and [license](../assets/kenney/License.txt) were copied. The license expressly permits commercial use. The motorcycle is original procedural geometry. V10 used synthesized vehicle, surf and footstep audio. See below for the recordings used since V11.

The main street grid is a compressed interpretation of the Virginia Beach Oceanfront. The separate map previews use [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) data under ODbL. No new surveyed locations or accurate travel times are asserted.

## Coastal audio
Unmodified Ogg recordings in assets/coast from [Minetest Game](https://github.com/luanti-org/minetest_game/tree/master/mods). Each file retains its media license.

- Wood footsteps by Mito551 under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
- Hard steps by [Erdie](https://freesound.org/people/Erdie/sounds/41579/) and water step by [AGFX](https://freesound.org/people/AGFX/packs/1253/) under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).
- Water by [Yuval](https://freesound.org/people/Yuval/sounds/197023/), sand steps by [worthahep88](https://freesound.org/people/worthahep88/sounds/319224/) and glass doors by [SkeetMasterFunk69](https://freesound.org/people/SkeetMasterFunk69/sounds/235546/) under [CC0](https://creativecommons.org/publicdomain/zero/1.0/).

## V11.2 recordings and models

- [Wildfire Games](http://www.wildfiregames.com/), © 2009. [0 A.D. ambient recordings](https://github.com/0ad/0ad/tree/master/binaries/data/mods/public/audio/ambient) under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). The redistributed wave_21, wavecrash_21, wind_11 and market (amb_trade_10) Ogg files retain CC BY-SA 3.0. Converted to mono and downsampled, with fades on wind and market and a 30-second wind excerpt.
- [Laughing gull, Larus atricilla](https://commons.wikimedia.org/wiki/File:Larus_atricilla.ogg) by Tony Phillips under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/), resampled to mono 24 kHz as gull.ogg.
- [Godot Truck Town engine.wav](https://github.com/godotengine/godot-demo-projects/blob/64e8cd6dd1495acf1dfa1461d632b9b18abeab0e/3d/truck_town/vehicles/engine.wav) under the [MIT license](TRUCK-TOWN-LICENSE.md). Original WAV with forward looping.
- Original code generates the fishing ratchet and register cues. Original vector artwork and geometric models use the five provided images as visual references. The game contains no copies of the photographs. The restaurant uses a fictional name.

## V12 road vehicles and animation

- [Car Concept](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/CarConcept), © 2024 Darmstadt Graphics Group GmbH, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The Sport GT body and shared wheel geometry in `assets/motors/fleet.glb` are adaptations. We reduced triangle counts, removed branding textures, license plate, emblem and hidden components, separated the wheels, replaced materials, and reindexed the mesh. No Khronos graphics, logos or brand endorsements are included. The remaining car shells and finish shader are original. The textures and material variants of the source GLB are unnecessary. Rebuild using Blender 4.3 and Python with NumPy.

```sh
blender -b -P tools/reduce_concept.py -- CarConcept.glb /tmp/concept.json
python3 tools/fleet.py /tmp/concept.json
```

- The distant traffic hatchback is the CC0 hatchback-sports model from the pinned Kenney Car Kit 3.1 mirror above. Existing Kenney cars are retained for distant traffic.
- The original Quaternius Standard archives supply ten additional CC0 clips for both character rigs. The importer retains rotations. Foot height, direction and upper-body adjustments happen in the game.
- Three horns and impact_2.wav from [Godot Truck Town](https://github.com/godotengine/godot-demo-projects/tree/64e8cd6dd1495acf1dfa1461d632b9b18abeab0e/3d/truck_town/vehicles) use the same [MIT license](TRUCK-TOWN-LICENSE.md) as the engine sample.
