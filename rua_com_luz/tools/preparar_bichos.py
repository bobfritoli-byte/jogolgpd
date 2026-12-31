"""Prepara cachorros e gatos do Modo História (Quaternius, Ultimate Animated Animals, CC0).

Uso: python3 tools/preparar_bichos.py <pasta com ShibaInu.gltf e Husky.gltf>
O caramelo e o malhado são recoloridos; o gato é esculpido a partir do Shiba:
focinho curto, corpo fino, patas curtas e rabo comprido. Cores ficam nos vértices.
"""
import pathlib, sys
import bpy
from mathutils import Vector

DE = pathlib.Path(sys.argv[1])
SAIDA = pathlib.Path(__file__).resolve().parent.parent / "assets" / "bichos"
SAIDA.mkdir(exist_ok=True)
CARAMELO = {"Main": (0.74, 0.54, 0.34), "Main_Light": (0.90, 0.79, 0.62), "Black": (0.10, 0.07, 0.06)}
BICHOS = {
    "caramelo": {"de": "ShibaInu", "alto": 0.60, "cores": CARAMELO},
    "malhado": {"de": "Husky", "alto": 0.62, "cores": {"Material": (0.24, 0.23, 0.26), "Material.001": (0.86, 0.85, 0.82), "Material.006": (0.08, 0.07, 0.08)}},
    "gato_preto": {"de": "ShibaInu", "alto": 0.36, "gato": True, "cores": {"Main": (0.21, 0.20, 0.27), "Main_Light": (0.27, 0.26, 0.33), "Black": (0.30, 0.18, 0.20), "Eyes_White": (0.95, 0.85, 0.2), "Eyes_Pupil": (0.95, 0.85, 0.2)}},
    "gato_laranja": {"de": "ShibaInu", "alto": 0.36, "gato": True, "cores": {"Main": (0.80, 0.55, 0.32), "Main_Light": (0.96, 0.86, 0.70), "Black": (0.75, 0.42, 0.40), "Eyes_White": (0.45, 0.85, 0.4), "Eyes_Pupil": (0.45, 0.85, 0.4)}},
}
FICAM = {"Idle": "parado", "Idle_2": "parado2", "Walk": "andar", "Gallop": "correr", "Eating": "cheirar"}


def virar_gato(arm, malha):
    """Mexe nos vértices em repouso. Aqui a frente é -Y e o alto é Z."""
    W = malha.matrix_world.copy(); I = W.inverted()
    nomes = {g.index: g.name for g in malha.vertex_groups}
    def osso(n):
        b = arm.data.bones[n]; return arm.matrix_world @ b.head_local, arm.matrix_world @ b.tail_local
    cab, _ = osso("Head")
    rabo = [osso(f"Tail{i}") for i in (1, 2, 3)]
    for v in malha.data.vertices:
        c = W @ v.co
        p = {nomes[g.group]: g.weight for g in v.groups}
        t = sum(p.values()) or 1
        orelha = sum(w for n, w in p.items() if n.startswith("Ear")) / t
        cabeca = (p.get("Head", 0)) / t + orelha
        cauda = sum(w for n, w in p.items() if n.startswith("Tail")) / t
        perna = sum(w for n, w in p.items() if "Leg" in n or "FFB" in n) / t
        if cabeca > 0.5:
            d = c - cab
            frente = -d.y
            if frente > 0.42:      # achata o focinho
                frente = 0.42 + (frente - 0.42) * 0.34
                d.x *= 1.12
            d.y = -frente
            if orelha < 0.5:
                d.x *= 1.06
            c = cab + d * 0.92
        elif cauda > 0.5:          # afina em volta do osso
            melhor = min((((c - a) - (b - a) * max(0, min(1, (c - a).dot(b - a) / (b - a).length_squared))) for a, b in rabo), key=lambda q: q.length)
            c = c - melhor * 0.62
        elif perna > 0.5:
            pass
        else:                      # barriga mais fina
            c.x *= 0.86
        v.co = I @ c


for nome, d in BICHOS.items():
    if sys.argv[2:] and nome not in sys.argv[2:]:
        continue
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(DE / f"{d['de']}.gltf"))
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
    partes = [o for o in bpy.data.objects if o.type == "MESH" and any(m.type == "ARMATURE" for m in o.modifiers)]
    for o in [o for o in bpy.data.objects if o.type == "MESH" and o not in partes]:
        bpy.data.objects.remove(o)
    arm.data.pose_position = "REST"
    bpy.context.view_layer.update()
    malha = partes[0]
    if d.get("gato"):
        virar_gato(arm, malha)
    me = malha.data
    while me.color_attributes:
        me.color_attributes.remove(me.color_attributes[0])
    cor = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    for p in me.polygons:
        m = me.materials[p.material_index]
        c = d["cores"].get(m.name.split(".0")[0] if m.name not in d["cores"] else m.name)
        if c is None:
            b = m.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value
            c = tuple(x ** (1 / 2.2) for x in b[:3])
        listra = 1.0
        if nome == "gato_laranja" and m.name == "Main":
            y = (malha.matrix_world @ p.center).y
            listra = 0.76 if y > -0.9 and int(y * 3.4 + 40) % 2 else 1.0  # sem listra no rosto
        for l in p.loop_indices:
            cor.data[l].color_srgb = (*[x * listra for x in c], 1)
        p.use_smooth = True
    me.color_attributes.active_color = cor
    me.materials.clear(); me.materials.append(bpy.data.materials.new("bicho"))
    for p in me.polygons:
        p.material_index = 0
    alto = max((malha.matrix_world @ v.co).z for v in me.vertices)
    arm.scale = arm.scale * (d["alto"] / alto)
    arm.data.pose_position = "POSE"
    arm.animation_data_clear() if arm.animation_data and not arm.animation_data.nla_tracks else None
    for a in list(bpy.data.actions):
        base = a.name.split("|")[-1].replace("AnimalArmature_", "").split("_ShibaInu")[0]
        base = next((k for k in sorted(FICAM, key=len, reverse=True) if base == k or a.name.startswith(k + "_AnimalArmature")), None)
        print("  acao", a.name, "->", base)
        if base: a.name = FICAM[base]
    ad = arm.animation_data
    for tr in list(ad.nla_tracks) if ad else []:
        if not tr.strips or tr.strips[0].action.name not in FICAM.values():
            ad.nla_tracks.remove(tr)
        else:
            tr.name = tr.strips[0].action.name
    for a in list(bpy.data.actions):
        if a.name not in FICAM.values():
            bpy.data.actions.remove(a)
    bpy.ops.export_scene.gltf(filepath=str(SAIDA / f"{nome}.glb"), export_format="GLB", export_yup=True, export_animations=True,
        export_animation_mode="NLA_TRACKS", export_materials="NONE", export_vertex_color="ACTIVE", export_optimize_animation_size=True,
        export_force_sampling=True, export_frame_step=2, export_tangents=False, export_morph=False)
    print(nome, sum(len(p.vertices) - 2 for p in me.polygons), "triangulos")
(SAIDA / "LICENCA.txt").write_text("Cachorros e gatos: Ultimate Animated Animals, de Quaternius (quaternius.com).\nLicenca CC0 1.0, dominio publico. Recoloridos; os gatos foram esculpidos a partir do cachorro.\nRefeitos por tools/preparar_bichos.py.\n", encoding="utf8")
