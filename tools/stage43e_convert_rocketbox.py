"""Blender background FBX -> embedded-texture GLB + neutral studio QA PNG.
Only imports EXACT pinned MIT sources from tools/stage43e_fetch_sources.py.
No synthetic faces. Does not attach unretargeted source animations to game."""
import bpy
import hashlib
import json
import math
import os
import pathlib
import sys
from mathutils import Vector

root = pathlib.Path(__file__).resolve().parent.parent
manifest = json.loads((root / "tools/stage43e_sources.json").read_text())
raw = root / ".cache/stage43e_raw"
output = root / "godot/assets/rocketbox_pilot"
qa = root / "artifacts/stage43e_rocketbox_preview"
output.mkdir(parents=True, exist_ok=True)
qa.mkdir(parents=True, exist_ok=True)

def bounds_world(meshes):
    pts = [obj.matrix_world @ Vector(corner) for obj in meshes
           for corner in obj.bound_box]
    return (Vector([min(p[i] for p in pts) for i in range(3)]),
            Vector([max(p[i] for p in pts) for i in range(3)]))

def face_material(material, image, opaque=True):
    if not material:
        return
    material.use_nodes = True
    nodes = material.node_tree.nodes
    bsdf = next((n for n in nodes if n.type == "BSDF_PRINCIPLED"), None)
    if bsdf is None:
        bsdf = nodes.new("ShaderNodeBsdfPrincipled")
    color_socket = bsdf.inputs.get("Base Color")
    if not color_socket:
        return
    for link in list(color_socket.links):
        material.node_tree.links.remove(link)
    node = nodes.new("ShaderNodeTexImage")
    node.image = image
    material.node_tree.links.new(node.outputs["Color"], color_socket)
    if not opaque:
        # Microsoft source opacity_color.tga is the actual creator-supplied
        # hair/eyelash material. The imported FBX used a magenta placeholder.
        # Use true source RGBA, not a synthetic dark patch or fixed tint.
        alpha = bsdf.inputs.get("Alpha")
        if alpha is not None:
            for link in list(alpha.links):
                material.node_tree.links.remove(link)
            material.node_tree.links.new(node.outputs["Alpha"], alpha)
        if hasattr(material,"blend_method"):
            material.blend_method="CLIP"
        if hasattr(material,"alpha_threshold"):
            material.alpha_threshold=0.42
    if "Roughness" in bsdf.inputs:
        bsdf.inputs["Roughness"].default_value = 0.78
    if "Metallic" in bsdf.inputs:
        bsdf.inputs["Metallic"].default_value = 0.0

def camera_preview(meshes, target_file):
    lo, hi = bounds_world(meshes)
    center = (lo + hi) * 0.5
    height = max(0.1, hi.z - lo.z)
    bpy.ops.object.camera_add(location=(center.x+height*0.9,
                                        center.y-height*2.5,
                                        center.z+height*0.47))
    cam = bpy.context.object
    aim = Vector((center.x,center.y,center.z+height*0.04))
    cam.rotation_euler = (aim-cam.location).to_track_quat("-Z","Y").to_euler()
    bpy.context.scene.camera = cam
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = height * 1.55
    for x,y,z,power in [(-2,-3,5,1200),(3,2,4,950)]:
        bpy.ops.object.light_add(type="AREA", location=(center.x+x,center.y+y,center.z+z))
        bpy.context.object.data.energy = power
        bpy.context.object.data.shape = "DISK"
        bpy.context.object.data.size = 4
    world = bpy.context.scene.world
    if world is None:
        world = bpy.data.worlds.new("NeutralStudio")
        bpy.context.scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.18,0.20,0.23,1.0)
        bg.inputs["Strength"].default_value = 0.65
    scene = bpy.context.scene
    # Ubuntu Blender 4.0.2 uses BLENDER_EEVEE; NEXT is only in newer builds.
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x=840
    scene.render.resolution_y=1000
    scene.render.resolution_percentage=100
    scene.render.image_settings.file_format="PNG"
    scene.render.filepath=str(target_file)
    scene.render.film_transparent=False
    bpy.ops.render.render(write_still=True)
    for obj in list(bpy.context.scene.objects):
        if obj.type in ("CAMERA","LIGHT"):
            bpy.data.objects.remove(obj,do_unlink=True)

for source in manifest["avatars"]:
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    path = raw / source["id"]
    fbx = path / "Export" / (source["id"]+".fbx")
    if not fbx.is_file():
        raise RuntimeError("Missing SHA-pinned FBX for "+source["id"])
    bpy.ops.import_scene.fbx(filepath=str(fbx), use_anim=True)
    bpy.context.view_layer.update()
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    arms = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
    print("IMPORTED_CHARACTER",source["id"],"mesh",len(meshes),"armatures",
          len(arms),"mesh_names",[o.name for o in meshes],
          "material_names",[m.name for m in bpy.data.materials],flush=True)
    if not meshes or not arms:
        raise RuntimeError("Rejected FBX lacking true mesh or Armature "+source["id"])
    # The FBX may carry four multiple-detail mesh copies. Do NOT display
    # all LOD meshes simultaneously: retain midpoly where available,
    # otherwise highest useful single body.
    lod = ["ultralowpoly","lowpoly","midpoly","hipoly"]
    matches = {part:[m for m in meshes if part in m.name.lower()] for part in lod}
    chosen = "midpoly" if matches["midpoly"] else (
        "hipoly" if matches["hipoly"] else "")
    if chosen:
        for piece in meshes:
            if any(tag in piece.name.lower() for tag in lod) and chosen not in piece.name.lower():
                bpy.data.objects.remove(piece,do_unlink=True)
        meshes = [o for o in bpy.context.scene.objects if o.type=="MESH"]
    if not meshes:
        raise RuntimeError("LOD selection removed the whole figure")
    textures = sorted(path.glob("Textures/*.tga"))
    head = next((p for p in textures if "head_color" in p.name),None)
    body = next((p for p in textures if "body_color" in p.name),None)
    opacity = next((p for p in textures if "opacity_color" in p.name),None)
    if head is None or body is None or opacity is None:
        raise RuntimeError("No pinned photographic face/body/transparency texture")
    images = {}
    for name,file in [("head",head),("body",body),("opacity",opacity)]:
        image = bpy.data.images.load(str(file),check_existing=False)
        image.scale(1024,1024)
        image.filepath_raw=str(qa/(source["id"]+"_"+name+".png"))
        image.file_format="PNG"
        image.save()
        image.pack()
        images[name]=image
    # FBX includes creator-authored many material slots; keep their
    # identities and exact source UVs, wire in same-asset color maps where
    # the original FBX has a missing external 3dsMax image path.
    material_assignments = []
    for mat in bpy.data.materials:
        label = mat.name.lower()
        if "opacity" in label or "hair" in label or "lash" in label:
            key="opacity"
        elif any(token in label for token in ["head","face","eyelid","ear","nose","lip"]):
            key="head"
        elif any(token in label for token in ["body","skin","hand","arm","leg","torso"]):
            key="body"
        else:
            # Export unmatched creator materials as they came from FBX;
            # never dye clothing as skin or invent an image selection.
            key=None
        if key:
            face_material(mat,images[key], opaque=(key!="opacity"))
        material_assignments.append({"material":mat.name,"image":key})
    bpy.context.view_layer.update()
    lower,upper=bounds_world(meshes)
    extent=upper-lower
    if max(extent) < 0.001:
        raise RuntimeError("Imported FBX collapsed to a zero-sized mesh")
    camera_preview(meshes,qa/(source["id"]+"_blender_studio.png"))
    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects:
        if obj.type in {"MESH","ARMATURE","EMPTY"}:
            obj.select_set(True)
    bpy.context.view_layer.objects.active = arms[0]
    outfile=output/(source["id"]+".glb")
    bpy.ops.export_scene.gltf(filepath=str(outfile),export_format="GLB",
        use_selection=True,export_animations=True,
        export_apply=False,export_yup=True)
    payload=outfile.read_bytes()
    if len(payload)<35000:
        raise RuntimeError("Export looks like placeholder instead of human GLB")
    record={"id":source["id"],"source":"microsoft/Microsoft-Rocketbox",
            "source_license":"MIT","fbx_bytes":fbx.stat().st_size,
            "export_sha256":hashlib.sha256(payload).hexdigest(),
            "export_bytes":len(payload),"mesh_nodes":len(meshes),
            "armatures":len(arms),"fbx_dimensions_m":[round(float(d),4) for d in extent],
            "lod_selection":chosen or "source_default",
            "material_assignments":material_assignments,
            "studio_png":source["id"]+"_blender_studio.png",
            "no_production_npc_switched":True}
    (qa/(source["id"]+"_qa.json")).write_text(json.dumps(record,indent=2))
    print("ROCKETBOX_CONVERTED",json.dumps(record),flush=True)
print("STAGE43E_SOURCE_ASSETS_BUILT: review actual studio PNGs before Godot integration")
