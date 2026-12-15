"""Run in Blender 4.3 with -- CarConcept.glb concept.json. See docs/ASSETS.md."""
import bpy
from mathutils import Vector
import sys
import json

src, dst = sys.argv[-2:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
groups = {"GT": [], "Alloy": []}
for obj in list(bpy.context.scene.objects):
    name = obj.name
    if obj.type != "MESH" or name.startswith(("Engine","BodyWindshieldWiper","BodyHoodInterior","InteriorSteeringEmblem","License","Axle")):
        continue
    wheel = name.startswith(("Wheel","Mesh_"))
    if wheel and not (name.startswith("WheelRearL") or name == "Mesh_93"):
        continue
    mod = obj.modifiers.new("Mobile", "DECIMATE")
    mod.ratio = min(1., max(45./len(obj.data.polygons), .061 if wheel or name.startswith("Interior") else .145))
    if name == "Mesh_93": mod.ratio=.7
    node = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
    mesh = node.to_mesh()
    mesh.calc_loop_triangles()
    for tri in mesh.loop_triangles:
        material = mesh.materials[tri.material_index].name
        code = 2
        if material.startswith("Paint 1"): code=0
        if material.startswith("Paint 2"): code=1
        if material == "Glass": code=3
        if material in ("Rim1","Hardware","Mirror","Disc"): code=4
        if material=="Headlight": code=5
        if material=="Brakelight": code=6
        if material=="Signallight": code=7
        if material.startswith("Tire"): code=8
        if material=="Brake": code=9
        if material=="Rim2": code=10
        for i,loop in zip(tri.vertices,tri.loops):
            v = obj.matrix_world @ mesh.vertices[i].co
            n = (obj.matrix_world.to_3x3().inverted().transposed() @ mesh.corner_normals[loop].vector).normalized()
            if wheel: v -= Vector((.979,1.31,.382))
            else: v.y+=.09
            groups["Alloy" if wheel else "GT"].append([round(t,5) for t in (v.x,v.z,-v.y,n.x,n.z,-n.y,code)])
    node.to_mesh_clear()
for key,values in groups.items():
    print(key,len(values)//3,[(min(x[i] for x in values),max(x[i] for x in values)) for i in range(3)])
with open(dst,"w") as f: json.dump(groups,f)
