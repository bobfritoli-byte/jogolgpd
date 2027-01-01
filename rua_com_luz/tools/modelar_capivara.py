"""Modela a capivara da fonte (e a laranja na cabeça dela).

    python3 tools/modelar_capivara.py      # precisa de: pip install bpy

Gera assets/bichos/capivara.glb com cor por vértice. Frente em +Z, chão em y = 0.
"""
import math, os
import bpy
from mathutils import Vector

SAIDA = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "bichos", "capivara.glb")
bpy.ops.wm.read_factory_settings(use_empty=True)
# elipsoides: (x, y, z) com y para cima e z para a frente; (rx, ry, rz)
CORPO = [((0, .40, -.22), (.24, .25, .30)), ((0, .42, .06), (.235, .24, .30)), ((0, .47, .30), (.19, .20, .22)),
         ((0, .60, .46), (.145, .16, .17)), ((0, .66, .60), (.125, .125, .16)), ((0, .635, .74), (.105, .11, .12)), ((0, .615, .80), (.098, .098, .07))]
for l in (-1, 1):
    CORPO += [((l * .15, .28, -.34), (.11, .17, .14)), ((l * .155, .13, -.34), (.062, .14, .07)), ((l * .155, .035, -.29), (.065, .035, .10)),
              ((l * .13, .27, .24), (.085, .16, .095)), ((l * .13, .13, .25), (.055, .14, .06)), ((l * .13, .032, .29), (.060, .032, .09)),
              ((l * .088, .775, .47), (.030, .042, .022))]
for c, r in CORPO:
    bpy.ops.mesh.primitive_uv_sphere_add(segments=18, ring_count=12, location=(c[0], -c[2], c[1]))
    bpy.context.object.scale = (r[0], r[2], r[1])
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active = bpy.context.object
bpy.ops.object.join()
o = bpy.context.object
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
m = o.modifiers.new("une", "REMESH"); m.mode = "VOXEL"; m.voxel_size = .02
bpy.ops.object.modifier_apply(modifier="une")
m = o.modifiers.new("alisa", "SMOOTH"); m.factor = .55; m.iterations = 9
bpy.ops.object.modifier_apply(modifier="alisa")
m = o.modifiers.new("dec", "DECIMATE"); m.ratio = min(1.0, 2600 / len(o.data.polygons))
bpy.ops.object.modifier_apply(modifier="dec")
for l in (-1, 1):      # olhos e narinas
    for c, r in (((l * .108, .705, .60), .017), ((l * .035, .665, .862), .011)):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=8, ring_count=6, radius=r, location=(c[0], -c[2], c[1]))
bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=.052, location=(0, -.52, .818))
bpy.ops.mesh.primitive_cone_add(vertices=5, radius1=.03, radius2=.004, depth=.012, location=(.01, -.52, .872))
pecas = {p.name: p for p in bpy.data.objects}
def pintar(p, cor):
    a = p.data.color_attributes.new("Cor", "BYTE_COLOR", "CORNER")
    for poli in p.data.polygons:
        poli.use_smooth = True
        for i in poli.loop_indices:
            v = p.data.vertices[p.data.loops[i].vertex_index].co
            a.data[i].color_srgb = (*cor(v), 1)
def pelo(v):
    x, y, z = v.x, v.z, -v.y
    g = .5 + .5 * math.sin(x * 61 + z * 47) * math.sin(y * 53 - z * 31)
    c = Vector((.66, .47, .30)) * (1.0 + .16 * (g - .5))
    c = c.lerp(Vector((.74, .57, .40)), max(0, min(1, (.34 - y) / .2)) * .6 if z < .4 else 0)
    c = c.lerp(Vector((.40, .28, .20)), max(0, min(1, (z - .74) / .09)) * .75)           # focinho
    c = c.lerp(Vector((.36, .26, .19)), max(0, min(1, (.16 - y) / .1)))                     # patas
    return tuple(c)
pintar(o, pelo)
for n, p in pecas.items():
    if p is o: continue
    z = -p.location.y
    if "Cone" in n: pintar(p, lambda v: (.22, .48, .18))
    elif p.location.z > .78: pintar(p, lambda v: (.98, .52, .10))
    else: pintar(p, lambda v: (.03, .02, .02))
bpy.ops.object.select_all(action="SELECT"); bpy.context.view_layer.objects.active = o
bpy.ops.object.join()
o = bpy.context.object; o.data.materials.clear()
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
o.name = "capivara"
print("capivara triangulos", sum(len(p.vertices) - 2 for p in o.data.polygons))
bpy.ops.export_scene.gltf(filepath=SAIDA, export_format="GLB", export_yup=True, export_materials="NONE", export_vertex_color="ACTIVE", export_all_vertex_colors=True, use_selection=True)
