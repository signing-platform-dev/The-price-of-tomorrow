extends NavigationRegion3D
class_name MarketNavigation
## Stage 4: deterministic, obstruction-aware Godot NavigationMesh for the Old
## Market exterior. The polygon grid excludes all Stage 2 shopfronts, street
## stalls and the transit shelter. Routes are resolved by NavigationServer3D,
## not straight-line cosmetic motion or unrestricted player teleports.

const STEP := 1.0
const START := -21
const CELLS := 42
const FLOOR_HEIGHT := 0.12

var traversable_cells := 0
var excluded_cells := 0

func build() -> void:
	var mesh := NavigationMesh.new()
	mesh.agent_radius = 0.28
	mesh.agent_height = 1.7
	var vertices := PackedVector3Array()
	for iz in range(CELLS + 1):
		for ix in range(CELLS + 1):
			vertices.append(Vector3(
					float(START + ix) * STEP,
					FLOOR_HEIGHT,
					float(START + iz) * STEP))
	mesh.vertices = vertices
	for iz in range(CELLS):
		for ix in range(CELLS):
			var cx := float(START + ix) * STEP + STEP * 0.5
			var cz := float(START + iz) * STEP + STEP * 0.5
			if not is_walkable(Vector3(cx, 0, cz)):
				excluded_cells += 1
				continue
			var low := iz * (CELLS + 1) + ix
			# CCW from above (+Y normal). Adjacent cells share actual indices.
			mesh.add_polygon(PackedInt32Array([
				low, low + CELLS + 1, low + CELLS + 2, low + 1
			]))
			traversable_cells += 1
	navigation_mesh = mesh
	enabled = true
	navigation_layers = 1

func is_walkable(point: Vector3) -> bool:
	var x := point.x
	var z := point.z
	if absf(x) > 20.7 or absf(z) > 20.7:
		return false
	# Buildings are the 10 x 9 blocks centered at +-14 in X/Z. Their front
	# collision, floor and windows are handled by Stage 2 MarketKit.
	if absf(x) > 8.55 and absf(z) > 9.05:
		return false
	# Raised outdoor market stalls occupy four corners near +-8.2, +-8.3.
	if absf(absf(x) - 8.2) < 1.95 and absf(absf(z) - 8.3) < 1.58:
		return false
	# Transit shelter, solid bus body and side walk-up clearance.
	if absf(x - 3.9) < 1.10 and absf(z + 7.0) < 2.05:
		return false
	# Solid bench/planter furniture from MarketKit.
	for bx in [-6.25, 6.25]:
		for bz in [-14.4, 14.4]:
			if absf(x - bx) < 1.35 and absf(z - bz) < 0.83:
				return false
			if absf(x - (bx - 1.6)) < 0.96 and absf(z - bz) < 0.86:
				return false
	# Standing tree trunks are narrow but should not be walked through.
	for bx in [-7.4, 7.4]:
		if absf(x - bx) < 0.64 and absf(z - 16.0) < 0.64:
			return false
	return true

func route(from: Vector3, to: Vector3) -> PackedVector3Array:
	var nav_map: RID = get_navigation_map()
	if NavigationServer3D.map_get_iteration_id(nav_map) == 0:
		return PackedVector3Array()
	var start := Vector3(from.x, FLOOR_HEIGHT, from.z)
	var finish := Vector3(to.x, FLOOR_HEIGHT, to.z)
	# No direct-line fallback: a missing map or blocked destination must fail
	# closed so characters cannot clip through walls.
	return NavigationServer3D.map_get_path(nav_map, start, finish, true)

func valid_path(path: PackedVector3Array) -> bool:
	return path.size() >= 2

func nav_ready() -> bool:
	return NavigationServer3D.map_get_iteration_id(get_navigation_map()) > 0
