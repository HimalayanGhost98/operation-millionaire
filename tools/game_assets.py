"""Build the mobile subset from the three Standard ZIPs. Requires Pillow."""
from io import BytesIO
from pathlib import Path
import json
import struct
import sys
from zipfile import ZipFile
from PIL import Image

out = Path("assets/quaternius")
out.mkdir(parents=True, exist_ok=True)


def pack(title, key):
    archive = ZipFile(Path(sys.argv[1]) / (title + "[Standard].zip"))
    license_path = next(n for n in archive.namelist() if 'license' in n.lower() and n.endswith('.txt'))
    lines = archive.read(license_path).decode('utf-8-sig').splitlines()
    (out / (key + '.txt')).write_text('\n'.join(line.rstrip() for line in lines).strip() + '\n')
    return archive


def load(archive, suffix):
    path = next(n for n in archive.namelist() if n.endswith(suffix))
    folder = path.rsplit('/', 1)[0] + '/'
    data = json.loads(archive.read(path))
    binary = bytearray(archive.read(folder + data['buffers'][0]['uri']))
    # Keep only diffuse maps. Share resized textures between buildings.
    images = []
    for material in data['materials']:
        material.pop('normalTexture', None)
        pbr = material['pbrMetallicRoughness']
        pbr.pop('metallicRoughnessTexture', None)
        pbr['metallicFactor'] = 0
        tex = pbr.get('baseColorTexture')
        if tex is not None:
            uri = data['images'][data['textures'][tex['index']]['source']]['uri']
            image = Image.open(BytesIO(archive.read(folder + uri)))
            image.thumbnail((512, 512), Image.Resampling.LANCZOS)
            filename = Path(uri).stem + '.jpg'
            image.convert('RGB').save(out / filename, quality=87)
            tex['index'] = len(images)
            images.append({'uri': filename})
    data['images'] = images
    data['textures'] = [{'source': i} for i in range(len(images))]
    for mesh in data['meshes']:
        for primitive in mesh['primitives']:
            attrs = primitive['attributes']
            for key in list(attrs):
                if key.startswith('COLOR') or (key.startswith('TEXCOORD') and key != 'TEXCOORD_0'):
                    del attrs[key]
    return data, binary


def save(name, data, binary):
    data['buffers'] = [{'byteLength': len(binary), 'uri': name + '.bin'}]
    (out / (name + '.bin')).write_bytes(binary)
    (out / (name + '.gltf')).write_text(json.dumps(data, separators=(',', ':')) + '\n')


def append(data, binary, blob, accessor):
    binary.extend(bytes(-len(binary) % 4))
    data['bufferViews'].append(dict(buffer=0, byteOffset=len(binary), byteLength=len(blob)))
    binary.extend(blob)
    data['accessors'].append(dict(accessor, bufferView=len(data['bufferViews']) - 1))
    return len(data['accessors']) - 1


def outfit(data, binary, alternate=False):
    attrs = data['meshes'][2]['primitives'][0]['attributes']
    pos = data['accessors'][attrs['POSITION']]
    start = data['bufferViews'][pos['bufferView']]['byteOffset']
    colors = bytearray()
    for x, y, z in struct.iter_unpack('<fff', binary[start:start + 12 * pos['count']]):
        color = (255, 255, 255)
        if y < .12:
            color = (12, 14, 25)
        elif y < 1.02:
            color = (10, 31, 76)
        elif y < (1.49 if alternate else 1.52) and abs(x) < .72:
            color = (155, 38, 62) if alternate else (5, 117, 160)
        elif y > 1.75 or (y > 1.57 and z < -.015):
            color = (9, 6, 6)
        colors.extend((*color, 255))
    attrs['COLOR_0'] = append(data, binary, colors, dict(componentType=5121, normalized=True,
                                                        count=pos['count'], type='VEC4'))


def animate(data, binary, archive):
    glb = archive.read(next(n for n in archive.namelist() if n.endswith('Unreal-Godot/UAL1_Standard.glb')))
    end = 20 + struct.unpack_from('<I', glb, 12)[0]
    src = json.loads(glb[20:end])
    buf = glb[end + 8:]
    bones = {n['name']: i for i, n in enumerate(data['nodes'])}
    data['animations'] = []
    copied = {}

    def transfer(index):
        if index not in copied:
            acc = src['accessors'][index]
            view = src['bufferViews'][acc['bufferView']]
            start = view.get('byteOffset', 0)
            copied[index] = append(data, binary, buf[start:start + view['byteLength']], acc)
        return copied[index]

    for clip in src['animations']:
        if clip['name'] not in ('Idle_Loop', 'Walk_Loop', 'Jog_Fwd_Loop', 'Driving_Loop', 'Sitting_Idle_Loop', 'Idle_Talking_Loop',
                                'Crouch_Fwd_Loop', 'Crouch_Idle_Loop', 'Sprint_Loop', 'Jump_Loop',
                                'Jump_Start', 'Jump_Land', 'Sitting_Enter', 'Sitting_Exit', 'Interact',
                                'PickUp_Table'):
            continue
        channels, samplers = [], []
        for channel in clip['channels']:
            target = channel['target']
            bone = src['nodes'][target['node']]['name']
            # Preserve character bone lengths and let gameplay control world motion.
            if target['path'] != 'rotation' or bone not in bones:
                continue
            sampler = clip['samplers'][channel['sampler']]
            channels.append(dict(sampler=len(samplers), target=dict(node=bones[bone], path='rotation')))
            samplers.append(dict(input=transfer(sampler['input']), output=transfer(sampler['output'])))
        assert len(channels) >= 20
        data['animations'].append(dict(name=clip['name'], channels=channels, samplers=samplers))
    assert len(data['animations']) == 16


city = pack('Downtown City MegaKit', 'city')
for name, model in [('brick', 'Building_Small_1'), ('tower', 'Building_Medium_2_001'), ('hotel', 'Building_Large_2'), ('planter', 'Prop_Planter_Single'), ('cooler', 'Prop_ACUnit')]:
    save(name, *load(city, 'Exports/glTF (Godot)/' + model + '.gltf'))
actor, raw = load(pack('Universal Base Characters', 'characters'), 'Godot - UE/Superhero_Male_FullBody.gltf')
outfit(actor, raw)
animate(actor, raw, pack('Universal Animation Library', 'animations'))
save('resident', actor, raw)

characters = pack('Universal Base Characters', 'characters')
for style in ('SimpleParted', 'Buns'):
    save(style, *load(characters, f'Origin at 0/glTF (Godot)/Hair_{style}.gltf'))
actor, raw = load(characters, 'Godot - UE/Superhero_Female_FullBody.gltf')
outfit(actor, raw, True)
animate(actor, raw, pack('Universal Animation Library', 'animations'))
save('associate', actor, raw)
