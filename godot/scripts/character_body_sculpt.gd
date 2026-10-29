extends RefCounted
class_name CharacterBodySculpt
## Stage 43C: genuine indexed/smoothed source-authored 3D anatomy, replacing
## cylinders and the spherical head on the EXISTING articulated CharacterArt.
## This is deliberately not a claim of realistic scans or a new skeleton.
## Shared immutable geometry across adults; no per-frame geometry building.

const SIDES := 16
static var cached_profiles: Dictionary = {}

static func mesh_for(kind: String, body_type: int) -> ArrayMesh:
	if not ["skull","torso","sleeve","trouser"].has(kind):
		return null
	var profile: int = clampi(body_type,0,2)
	var key: String = "%s_%d" % [kind,profile]
	if cached_profiles.has(key):
		return cached_profiles[key]
	var width: float = [0.93,1.0,1.08][profile]
	var depth: float = [1.05,1.0,0.97][profile]
	var rings: Array[Vector4] = []
	match kind:
		"skull":
			# x,y ellipse; slightly long jaw, broader temple, tapered chin.
			# Keep the real Stage41 eyes/nose/mouth in front of the facial surface.
			rings = [
				Vector4(0.244,0.065,0.055,0.010),
				Vector4(0.202,0.156,0.151,0.013),
				Vector4(0.142,0.208,0.180,0.008),
				Vector4(0.072,0.227,0.190,0.004),
				Vector4(0.008,0.227,0.196,0.000),
				Vector4(-0.065,0.217,0.192,0.003),
				Vector4(-0.131,0.188,0.169,0.014),
				Vector4(-0.190,0.144,0.123,0.022),
				Vector4(-0.232,0.080,0.075,0.034),
				Vector4(-0.240,0.008,0.012,0.034)]
		"torso":
			# Shoulder breadth and chest depth are independently profiled.
			# Older flat-ended cylinder had one radius for the whole adult.
			rings = [
				Vector4(0.350,0.094,0.105,0.028),
				Vector4(0.298,0.256,0.196,0.006),
				Vector4(0.212,0.321,0.237,0.0),
				Vector4(0.092,0.308,0.248,0.0),
				Vector4(-0.064,0.270,0.249,0.013),
				Vector4(-0.221,0.240,0.230,0.018),
				Vector4(-0.315,0.246,0.226,0.016),
				Vector4(-0.350,0.190,0.175,0.016),
				Vector4(-0.355,0.009,0.009,0.016)]
		"sleeve":
			rings = [
				Vector4(0.225,0.055,0.069,0.0),
				Vector4(0.191,0.114,0.113,0.0),
				Vector4(0.080,0.114,0.108,0.0),
				Vector4(-0.048,0.097,0.097,-0.012),
				Vector4(-0.144,0.089,0.084,-0.008),
				Vector4(-0.218,0.085,0.084,0.0),
				Vector4(-0.230,0.009,0.009,0.0)]
		"trouser":
			rings = [
				Vector4(0.290,0.071,0.083,0.0),
				Vector4(0.253,0.139,0.136,0.0),
				Vector4(0.148,0.132,0.127,0.0),
				Vector4(0.030,0.121,0.119,0.0),
				Vector4(-0.105,0.112,0.117,0.008),
				Vector4(-0.223,0.106,0.106,0.008),
				Vector4(-0.280,0.105,0.107,0.0),
				Vector4(-0.290,0.009,0.009,0.0)]
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in rings:
		for side in range(SIDES):
			var theta: float = TAU*float(side)/float(SIDES)
			var x: float = cos(theta)*ring.y*width
			var z: float = sin(theta)*ring.z*depth+ring.w
			builder.add_vertex(Vector3(x,ring.x,z))
	for index in range(rings.size()-1):
		for side in range(SIDES):
			var next_side: int = (side+1)%SIDES
			var a: int = index*SIDES+side
			var b: int = index*SIDES+next_side
			var c: int = (index+1)*SIDES+side
			var d: int = (index+1)*SIDES+next_side
			# Top-to-bottom rings, outward normal, shared vertex normals.
			builder.add_index(a)
			builder.add_index(b)
			builder.add_index(c)
			builder.add_index(b)
			builder.add_index(d)
			builder.add_index(c)
	builder.generate_normals()
	var result: ArrayMesh = builder.commit()
	cached_profiles[key] = result
	return result

static func info() -> Dictionary:
	return {"cached_meshes":cached_profiles.size(),"ring_segments":SIDES,
		"source_authored":true,"articulated_existing_pivots":true,
		"has_physics":false,"is_imported_human_scan":false}
