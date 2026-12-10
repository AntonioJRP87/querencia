"""Materials of the vertical slice models (spec 007b, T13): a coat made of two
tones mixed by a large noise, with a fine fractal noise multiplied at 35 % (the
guide of style), so that no volume is a flat colour. The same material works on
the surface and on the hair strands: on strands the tip is lighter than the
root. Everything is procedural and has no random element, so two generations
give the same material. Run inside Blender."""
import bpy

NOISE_MULTIPLY = 0.35  # how much the fine noise darkens the base colour
PATCH_SCALE = 7.0  # tiles^-1: size of the patches of the second tone
GRAIN_SCALE = 34.0  # tiles^-1: size of the fine grain
ROUGHNESS = 0.85


def _node(nodes, kind, x, y, **values):
    node = nodes.new(kind)
    node.location = (x, y)
    for name, value in values.items():
        setattr(node, name, value)
    return node


# A Mix node has float, vector and colour sockets with the same names; the
# colour ones are these (looking them up by name would return the float ones).
FACTOR, COLOR_A, COLOR_B, RESULT = 0, 6, 7, 2


def _mix(nodes, x, y, blend_type):
    return _node(nodes, "ShaderNodeMix", x, y, data_type="RGBA", blend_type=blend_type)


def _ramp(nodes, x, y, low, high):
    """A colour ramp that goes from ``low`` to ``high`` between 0.3 and 0.7."""
    ramp = _node(nodes, "ShaderNodeValToRGB", x, y)
    ramp.color_ramp.elements[0].position = 0.3
    ramp.color_ramp.elements[0].color = (low, low, low, 1.0)
    ramp.color_ramp.elements[1].position = 0.7
    ramp.color_ramp.elements[1].color = (high, high, high, 1.0)
    return ramp


def make_fur_material(
    name, color, alternative, grain_scale=GRAIN_SCALE, grain_strength=NOISE_MULTIPLY, bump=0.0,
    patch_contrast=0.0,
):
    """A coat of ``color`` mixed with ``alternative`` (linear RGB). The grain
    is ``grain_scale`` per tile and darkens at most ``grain_strength``; with
    ``bump`` above 0 the grain is also a relief that the light shows (cloth and
    skin, which have no hair to give them texture: the denoiser removes a fine
    grain and the image comes out flat, spec 008b T8)."""
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    tree = material.node_tree
    nodes, links = tree.nodes, tree.links
    for node in list(nodes):
        nodes.remove(node)

    coordinates = _node(nodes, "ShaderNodeTexCoord", -1200, 0)
    patches = _node(nodes, "ShaderNodeTexNoise", -950, 200, noise_dimensions="3D")
    patches.inputs["Scale"].default_value = PATCH_SCALE
    patches.inputs["Detail"].default_value = 4.0
    patches.inputs["Roughness"].default_value = 0.6
    grain = _node(nodes, "ShaderNodeTexNoise", -950, -150, noise_dimensions="3D")
    grain.inputs["Scale"].default_value = grain_scale
    grain.inputs["Detail"].default_value = 7.0
    grain.inputs["Roughness"].default_value = 0.6
    links.new(coordinates.outputs["Object"], patches.inputs["Vector"])
    links.new(coordinates.outputs["Object"], grain.inputs["Vector"])

    two_tones = _mix(nodes, -650, 250, "MIX")
    two_tones.inputs[COLOR_A].default_value = (*color, 1.0)
    two_tones.inputs[COLOR_B].default_value = (*alternative, 1.0)
    split = _ramp(nodes, -800, 380, 0.0, 1.0)
    links.new(patches.outputs["Fac"], split.inputs["Fac"])
    links.new(split.outputs["Color"], two_tones.inputs[FACTOR])

    # Fine fractal noise multiplied at 35 %.
    multiplied = _mix(nodes, -400, 100, "MULTIPLY")
    multiplied.inputs[FACTOR].default_value = grain_strength
    links.new(two_tones.outputs[RESULT], multiplied.inputs[COLOR_A])
    if patch_contrast > 0:
        edges = _node(nodes, "ShaderNodeValToRGB", -700, -150)
        edges.color_ramp.elements[0].position = 0.42
        edges.color_ramp.elements[0].color = (1.0 - patch_contrast,) * 3 + (1.0,)
        edges.color_ramp.elements[1].position = 0.58
        edges.color_ramp.elements[1].color = (1.0, 1.0, 1.0, 1.0)
        links.new(grain.outputs["Fac"], edges.inputs["Fac"])
        links.new(edges.outputs["Color"], multiplied.inputs[COLOR_B])
    else:
        links.new(grain.outputs["Fac"], multiplied.inputs[COLOR_B])

    # On hair: the root is darker than the tip (the intercept goes from 0 to 1;
    # on a surface it is 0, a constant that does not change the colour).
    strand = _node(nodes, "ShaderNodeHairInfo", -650, -250)
    tip = _ramp(nodes, -450, -250, 0.7, 1.0)
    links.new(strand.outputs["Intercept"], tip.inputs["Fac"])
    shaded = _mix(nodes, -150, 0, "MULTIPLY")
    shaded.inputs[FACTOR].default_value = 1.0
    links.new(multiplied.outputs[RESULT], shaded.inputs[COLOR_A])
    links.new(tip.outputs["Color"], shaded.inputs[COLOR_B])

    shader = _node(nodes, "ShaderNodeBsdfPrincipled", 150, 0)
    shader.inputs["Roughness"].default_value = ROUGHNESS
    links.new(shaded.outputs[RESULT], shader.inputs["Base Color"])
    if bump > 0:
        relief = _node(nodes, "ShaderNodeBump", -150, -250)
        relief.inputs["Strength"].default_value = bump
        links.new(grain.outputs["Fac"], relief.inputs["Height"])
        links.new(relief.outputs["Normal"], shader.inputs["Normal"])
    output = _node(nodes, "ShaderNodeOutputMaterial", 450, 0)
    links.new(shader.outputs["BSDF"], output.inputs["Surface"])
    material.diffuse_color = (*color, 1.0)
    return material


def signature(material):
    """What defines a material, as plain data: for each node its name, type and
    the default value of its inputs that are numbers or colours, and how many
    links the tree has. Two generations give the same signature."""
    rows = []
    for node in sorted(material.node_tree.nodes, key=lambda n: n.name):
        values = []
        for socket in node.inputs:
            value = getattr(socket, "default_value", None)
            if value is None or isinstance(value, str):
                continue
            try:
                values.append([socket.name, *[float(v) for v in value]])
            except TypeError:
                values.append([socket.name, float(value)])
        rows.append([node.name, node.bl_idname, values])
    rows.append(["links", len(material.node_tree.links)])
    return rows
