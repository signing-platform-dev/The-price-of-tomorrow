extends SceneTree
## Stage 43E art gate: authentic FBX-derived MIT people in REAL Market/Civic
## camera, but only inside this test. Never switches production NPCs.
const OUT := "res://artifacts/stage43e_godot_pilot"
const CASES := [
    {"source":"Male_Adult_07","scene":"free_roam","district":"market",
     "space":"outdoor","actor":"vendor"},
    {"source":"Business_Female_01","scene":"civic_roam","district":"civic",
     "space":"registry","actor":"petition_clerk"}
]

func _initialize() -> void:
    call_deferred("_verify")

func _fail(why: String) -> void:
    push_error("STAGE43E TRUE SOURCE AVATAR FAIL: "+why)
    quit(1)

func _settle(frames: int = 22) -> void:
    for i in range(frames):
        await process_frame
    await RenderingServer.frame_post_draw

func _photo(name: String) -> Image:
    await RenderingServer.frame_post_draw
    var pixels: Image = root.get_texture().get_image()
    if pixels == null or pixels.is_empty() or pixels.get_size() != Vector2i(1280,800):
        return null
    if pixels.save_png(ProjectSettings.globalize_path(OUT+"/"+name+".png")) != OK:
        return null
    return pixels

func _sample_changes(a: Image,b: Image) -> int:
    var changed := 0
    for y in range(95,720,3):
        for x in range(25,720,3):
            var aa: Color = a.get_pixel(x,y)
            var bb: Color = b.get_pixel(x,y)
            if (absf(aa.r-bb.r)+absf(aa.g-bb.g)+absf(aa.b-bb.b)) > 0.15:
                changed += 1
    return changed

func _describe_part(node: Node, data: Dictionary) -> void:
    if node is MeshInstance3D:
        var m: MeshInstance3D = node
        if m.mesh != null:
            data["meshes"] += 1
            for vertex in range(8):
                var corner: Vector3 = m.global_transform*m.get_aabb().get_endpoint(vertex)
                data["low"] = minf(float(data["low"]),corner.y)
                data["high"] = maxf(float(data["high"]),corner.y)
            for idx in range(m.mesh.get_surface_count()):
                var material: Material = m.get_surface_override_material(idx)
                if material == null:
                    material = m.mesh.surface_get_material(idx)
                if material is BaseMaterial3D and (material as BaseMaterial3D).albedo_texture != null:
                    data["textured_surfaces"] += 1
    if node is Skeleton3D:
        data["skeletons"] += 1
        data["bones"] = maxi(int(data["bones"]),(node as Skeleton3D).get_bone_count())
    for child in node.get_children():
        _describe_part(child,data)

func _data(avatar: Node3D) -> Dictionary:
    var info := {"meshes":0,"skeletons":0,"bones":0,"textured_surfaces":0,
        "low":INF,"high":-INF}
    _describe_part(avatar,info)
    return info

func _verify() -> void:
    root.size = Vector2i(1280,800)
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
    for test_case in CASES:
        var district: String = str(test_case["district"])
        var life := LifeState.new()
        life.new_game("Stage43E copyrighted-license art test","working")
        life.travel(district)
        var scene: PackedScene = load("res://godot/scenes/"+str(test_case["scene"])+".tscn")
        if scene == null:
            _fail("Actual walkable hub scene missing "+district)
            return
        var world: Variant = scene.instantiate()
        root.add_child(world)
        if str(test_case["space"]) != "outdoor" and not world.enter_room(str(test_case["space"])):
            _fail("Cannot enter real civic workplace")
            return
        var source_path: String = "res://godot/assets/rocketbox_pilot/"+str(test_case["source"])+".glb"
        var avatar_scene: Resource = load(source_path)
        if not (avatar_scene is PackedScene):
            _fail("No authentic imported high-quality rigged source asset "+source_path)
            return
        var contact: Dictionary = {}
        for item in world.market_people.visible_contacts(world.current_space):
            if str(item.get("id","")) == str(test_case["actor"]):
                contact = item
                break
        if contact.is_empty():
            _fail("No existing canonical Market/Civic human")
            return
        var actor: Node3D = contact["node"]
        var old: CharacterArt = actor.get_node_or_null("ArtRig") as CharacterArt
        if old == null or not old.visible:
            _fail("Prior original actor unavailable for exact A/B")
            return
        world.explorer.position = actor.position+Vector3(0.82,0,0.66)
        world._sync_camera()
        world._toggle_camera_mode()
        var snapshot: String = JSON.stringify(world.life.s)
        world._open_actor_dialogue(contact)
        if not world.dialogue_framing_active:
            _fail("Actual human could not be framed inside real world")
            return
        await _settle()
        var baseline: Image = await _photo(district+"_original_game_adult")
        if baseline == null:
            _fail("No genuine original before-shot "+district)
            return
        var avatar: Node3D = (avatar_scene as PackedScene).instantiate() as Node3D
        if avatar == null:
            _fail("Source avatar GLB has no Node3D root")
            return
        avatar.name = "Stage43E_OnlyPreview_Human"
        actor.add_child(avatar)
        old.visible = false
        var info: Dictionary = _data(avatar)
        var extent: float = float(info["high"])-float(info["low"])
        # Rocketbox FBX uses centimeter-oriented nested transform units.
        # The first true Godot run showed 80 real bones and 3 photographic
        # materials but 0.018m visual bounds BEFORE adjusting source scale.
        # Do not mistake that valid native unit mismatch for absent rigging.
        if extent < 0.0001 or int(info["bones"]) < 20 or int(info["textured_surfaces"]) < 1:
            _fail("Real source lacks valid human skeleton or photographic texture: "+str(info))
            return
        var normalization: float = 1.72/extent
        if normalization < 0.001 or normalization > 1000.0:
            _fail("FBX-to-GLB scale outside sensible source model bounds: "+str(info))
            return
        avatar.scale = Vector3.ONE * normalization
        await _settle(3)
        info = _data(avatar)
        if float(info["high"])-float(info["low"]) < 1.60 or \
                float(info["high"])-float(info["low"]) > 1.83:
            _fail("Source actor did not normalize to an adult height: "+str(info))
            return
        avatar.global_position.y += actor.global_position.y-float(info["low"])
        await _settle()
        var after: Image = await _photo(district+"_original_microsoft_rocketbox_rig")
        if after == null:
            _fail("No true GLB street-scene photo "+district)
            return
        var differences: int = _sample_changes(baseline,after)
        if differences < 350:
            _fail("Licensed realistic art invisible in actual city camera "+
                district+": "+str(differences))
            return
        if JSON.stringify(world.life.s) != snapshot:
            _fail("ART PREVIEW changed canonical week, money, life or actor agency")
            return
        print("STAGE43E REAL SOURCE HUMAN "+district+" image differences: "+
            str(differences)+" rig bones: "+str(info["bones"])+
            " textured surfaces: "+str(info["textured_surfaces"]))
        world.free()
        await _settle(4)
    # A source image differing from the old one can mean the old actor
    # simply disappeared. This test checks engine import, rig and framebuffer
    # evidence ONLY. A visible, believable human must be manually reviewed.
    print("STAGE43E TECHNICAL IMPORT / FRAME CAPTURE PASS: original GLB")
    print("has real bones/materials; screen-pixel delta is NOT proof that")
    print("the human appears correctly. Manual art QA currently REJECTED.")
    print("No production person was changed; never merge without visible")
    print("source person plus animation/rig retarget, in-world art approval.")
    quit(0)
