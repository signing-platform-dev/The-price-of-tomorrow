extends SceneTree
## Stage 10 imported CC0 model acceptance: actual Godot OBJ resources,
## original authored triangle topology, physical-market integration,
## visual quality presets and surviving canonical economy.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("3D Stage 10 FAIL: " + message)
	quit(1)

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("Kenney Quality Acceptance","working")
	life.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Existing real 3D market scene did not load.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for n in range(5):
		await physics_frame
	var vendor: KenneyMarketSet = world.get_node_or_null("KenneyLicensedMarketArt")
	if vendor == null:
		_fail("Actual approved third-party market model integration is missing.")
		return
	var report: Dictionary = world.stage10_diagnostics()
	var art: Dictionary = report.get("licensed_asset_scene",{})
	if art.get("author","") != "Kenney" or art.get("license","") != "CC0-1.0":
		_fail("Third-party model authorship/license metadata is untraceable.")
		return
	if int(art.get("resource_count",0)) != 4 or 			int(art.get("scene_model_instances",0)) != 8:
		_fail("Expected four imported OBJ mesh files reused in eight placements.")
		return
	if int(art.get("source_mesh_triangle_count",0)) < 1000:
		_fail("Imported scene still only contains original basic BoxMesh placeholders.")
		return
	if int(art.get("physics_bodies",-1)) != 0:
		_fail("Decorative assets added new non-navigated physical collisions.")
		return
	var filename_map: Array[String] = [
		"building-type-h.obj","planter.obj","fence-1x3.obj","tree-small.obj"]
	for name_value in filename_map:
		var source_uri: String = "res://godot/assets/kenney_city_suburban/" + name_value
		var asset: Resource = load(source_uri)
		if not asset is Mesh or (asset as Mesh).get_surface_count() < 1:
			_fail("Kenney licensed OBJ did not import as a working native mesh: " + name_value)
			return
	var residential: Node3D = vendor.get_node_or_null("CC0 Kenney Private Residence")
	if residential == null or residential is not MeshInstance3D:
		_fail("High-detail building not present in the physical residential block.")
		return
	if (residential as MeshInstance3D).mesh.get_aabb().size.x < 0.8:
		_fail("Authored professional object geometry appears empty.")
		return
	var old_focus: int = int(world.life.s["focus"])
	var old_money: int = int(world.life.s["stats"]["money"])
	var old_week: int = int(world.life.s["week"])
	world.call("_cycle_graphics_profile") # Balanced -> High
	if not vendor.visible or world.graphics_profile != "High":
		_fail("High graphics does not show rights-cleared high-detail meshes.")
		return
	world.call("_cycle_graphics_profile") # High -> Low
	if vendor.visible or world.graphics_profile != "Low":
		_fail("Low graphics refuses to hide optional detailed models.")
		return
	world.call("_cycle_graphics_profile") # Low -> Balanced
	if not vendor.visible or world.graphics_profile != "Balanced":
		_fail("Balanced graphics did not restore imported Kenney model displays.")
		return
	if int(world.life.s["stats"]["money"]) != old_money or 			int(world.life.s["focus"]) != old_focus or 			int(world.life.s["week"]) != old_week:
		_fail("Importing licensed art mutated the money/time/one-life game.")
		return
	if int(world.call("interior_count")) != 3 or not world.call("enter_room","cooperative"):
		_fail("Art overlay broke the doors and gameplay-enabled cooperative interior.")
		return
	if not world.call("leave_room"):
		_fail("High-poly art prevented exit to the real Old Market outdoors.")
		return
	var ledger: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/art_manifest.json"))
	if not ledger is Dictionary:
		_fail("Rights ledger did not decode.")
		return
	var source_assets: Array = []
	for imported in ledger.get("outside_assets",[]):
		if str(imported.get("author","")) == "Kenney":
			source_assets.append(imported)
	if source_assets.size() != 4:
		_fail("Every new third-party mesh needs an independent provenance row.")
		return
	for asset in source_assets:
		if str(asset.get("license","")) != "CC0-1.0" or 				str(asset.get("author","")) != "Kenney" or 				not str(asset.get("official_pack","")).begins_with("https://kenney.nl/") or 				str(asset.get("upstream_blob_sha","")).length() != 40:
			_fail("Third-party licensed asset lacks original author, CC0 or upstream checksum.")
			return
		if not FileAccess.file_exists("res://" + str(asset.get("repository_path",""))):
			_fail("Provenance row has a missing vendor file.")
			return
	var back := LifeState.new()
	if int(back.s["stats"]["money"]) != old_money or int(back.s["week"]) != old_week:
		_fail("Unrelated economy/society state was corrupted across art stage save.")
		return
	world.free()
	print("3D Stage 10 PASS: four genuine imported Kenney meshes, eight placed art")
	print("instances, authored triangle geometry, CC0 source ledger, graphics and life.")
	quit(0)
