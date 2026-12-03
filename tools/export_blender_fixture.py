"""Run only in a disposable Blender process, with --factory-startup."""
import bpy
import pathlib
import sys

def main():
    try:
        import numpy
    except ImportError as exc:
        raise SystemExit("Blender Python requires NumPy for GLB export. On Ubuntu install python3-numpy and verify import numpy inside Blender.") from exc
    args = sys.argv[sys.argv.index("--") + 1:]
    if len(args) != 1:
        raise SystemExit("Expected one output GLB path")
    output = pathlib.Path(args[0]).resolve()
    if output.suffix.lower() != ".glb" or output.exists():
        raise SystemExit("Output must be a new .glb file")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mesh = bpy.data.meshes.new("GenesisTriangle")
    mesh.from_pydata([(0, 0, 0), (1, 0, 0), (0, 1, 0)], [], [(0, 1, 2)])
    mesh.update()
    uv = mesh.uv_layers.new(name="UVMap")
    for loop in mesh.loops:
        uv.data[loop.index].uv = [(0, 0), (1, 0), (0, 1)][loop.vertex_index]
    obj = bpy.data.objects.new("GenesisTriangle", mesh)
    bpy.context.scene.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    material = bpy.data.materials.new("GenesisCopper")
    material.use_nodes = True
    material.use_backface_culling = True
    shader = material.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (0.5, 0.25, 0.1, 1.0)
    shader.inputs["Metallic"].default_value = 0.75
    shader.inputs["Roughness"].default_value = 0.3
    mesh.materials.append(material)
    result = bpy.ops.export_scene.gltf(
        filepath=str(output), export_format="GLB",
        use_selection=True, export_normals=True, export_texcoords=True,
        export_materials="EXPORT", export_yup=True, export_animations=False,
    )
    if "FINISHED" not in result or not output.is_file():
        raise RuntimeError("GLB export failed")
    print("Blender", bpy.app.version_string, "exported", output)

if __name__ == "__main__":
    main()
