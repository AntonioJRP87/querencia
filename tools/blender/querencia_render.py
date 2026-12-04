"""Querencia · escena plantilla de render isométrico (QUER-31 / QUER-145 / QUER-146).
Requisitos: Python 3.13 y el paquete bpy 5.3 (pip install bpy).
Uso:  python3 querencia_render.py setup   -> escena_plantilla.blend limpia (cámara, luz y suelo de sombra)
      python3 querencia_render.py test    -> pruebas de tile y objeto en ./out (no toca la plantilla)
Render de modelos reales, direcciones y atlas: ver export_sprites.py y LEEME.md.
Convenciones: 1 unidad Blender = 1 tile lógico (arista 1 m). Z arriba. Sin giro de cámara.
"""
import bpy, math, sys, os, bmesh
from mathutils import Vector

TILE_W, TILE_H = 128, 64          # px lógicos del rombo
SCALE = 2                          # se renderiza al doble
TILE_PX = TILE_W * SCALE           # 256 px de ancho de rombo en el render
PPU = TILE_PX / math.sqrt(2)       # px por unidad: el rombo de una arista 1 mide 1.414 de ancho
CANVAS = 512                       # lienzo del sprite (px)
ORTHO = CANVAS / PPU               # = 2.828
ELEV = math.radians(30)            # sin(30°)=0.5 -> rombo 2:1
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def build_scene():
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 48
    sc.cycles.use_denoising = False
    sc.render.resolution_x = sc.render.resolution_y = CANVAS
    sc.render.resolution_percentage = 100
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.view_settings.view_transform = "Standard"      # sin tonemapping: color fiel
    sc.view_settings.look = "None"
    sc.render.filter_size = 0.8
    # cámara ortográfica fija, común a todos los modelos
    cam = bpy.data.objects.new("CamIso", bpy.data.cameras.new("CamIso"))
    sc.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = ORTHO
    cam.data.clip_start, cam.data.clip_end = 0.1, 100
    d = 20.0
    cam.rotation_euler = (math.radians(90) - ELEV, 0, math.radians(45))
    fwd = cam.rotation_euler.to_quaternion() @ Vector((0, 0, -1))
    sc.camera = cam
    # pivote del sprite: el origen (centro de la base del objeto) cae en el centro del lienzo
    cam.location = -fwd * d
    # luz neutra: mundo gris uniforme + sol blanco suave
    w = bpy.data.worlds.new("Neutro"); sc.world = w; w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.62, 0.62, 0.62, 1); bg.inputs[1].default_value = 1.0
    sun = bpy.data.objects.new("Sol", bpy.data.lights.new("Sol", "SUN"))
    sc.collection.objects.link(sun)
    sun.data.color = (1, 1, 1); sun.data.energy = 2.6; sun.data.angle = math.radians(6)
    # luz principal desde arriba-izquierda de la pantalla: la sombra cae hacia abajo-derecha
    sun.rotation_euler = (math.radians(48), 0, math.radians(-95))
    # suelo receptor de sombra (invisible para la cámara salvo la sombra)
    bpy.ops.mesh.primitive_plane_add(size=12, location=(0, 0, 0))
    g = bpy.context.active_object; g.name = "SueloSombra"
    g.is_shadow_catcher = True
    return sc, cam, sun, g

def make_tile(name="Tile"):
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0, 0, 0))
    t = bpy.context.active_object; t.name = name
    m = bpy.data.materials.new("TileMat"); m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.42, 0.52, 0.22, 1)
    t.data.materials.append(m)
    return t

def make_test_object(name="ObjetoPrueba"):
    """Cubo 1x1x1 con tejado a dos aguas: caja de referencia para medir escala y sombra."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    for v in bm.verts: v.co.z += 0.5
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    m = bpy.data.materials.new("MadPrueba"); m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.55, 0.36, 0.2, 1)
    m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.8
    o.data.materials.append(m)
    return o

def clean_shadow(p):
    """Sombra como sprite aparte: RGB negro, solo el alfa lleva la sombra (se tiñe en juego con el tinte de la estación)."""
    img = bpy.data.images.load(p); px = list(img.pixels)
    for i in range(0, len(px), 4):
        a = px[i + 3]; a = 0.0 if a < 0.03 else a
        px[i] = px[i + 1] = px[i + 2] = 0.0; px[i + 3] = a
    img.pixels = px; img.filepath_raw = p; img.file_format = "PNG"; img.save(); bpy.data.images.remove(img)

def render_pair(sc, ground, obj_list, path):
    """Dos pasadas: <path>.png (objeto sin suelo) y <path>_sombra.png (solo sombra)."""
    # 1) objeto
    ground.hide_render = True
    for o in obj_list: o.hide_render = False; o.visible_camera = True
    sc.render.filepath = path + ".png"; bpy.ops.render.render(write_still=True)
    # 2) sombra: el objeto proyecta pero no se ve
    ground.hide_render = False
    for o in obj_list: o.visible_camera = False
    sc.render.filepath = path + "_sombra.png"; sc.cycles.samples = 128; bpy.ops.render.render(write_still=True); sc.cycles.samples = 48
    for o in obj_list: o.visible_camera = True
    clean_shadow(path + "_sombra.png")

def setup():
    reset(); sc, cam, sun, g = build_scene()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(os.path.dirname(OUT), "escena_plantilla.blend"))

def test():
    os.makedirs(OUT, exist_ok=True)
    reset(); sc, cam, sun, g = build_scene()
    tile = make_tile(); g.hide_render = True
    sc.render.filepath = os.path.join(OUT, "prueba_tile.png"); bpy.ops.render.render(write_still=True)
    tile.hide_render = True
    o = make_test_object(); o.location = (0, 0, 0)
    render_pair(sc, g, [o], os.path.join(OUT, "prueba_objeto"))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(os.path.dirname(OUT), "escena_pruebas.blend"))

if __name__ == "__main__":
    a = sys.argv[1:] or ["setup"]
    {"setup": setup, "test": test}[a[0]]()
