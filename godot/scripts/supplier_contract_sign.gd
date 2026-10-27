extends Node3D
class_name SupplierContractSign
## Read-only Stage 28 evidence of an actual signed cooperative obligation.
## Never creates parcels, transactions, customers, collision, or saved state.
const LOCATION := Vector3(72.0,2.45,-4.04)
var status_board: MeshInstance3D
var status_label: Label3D
var face_material: StandardMaterial3D
var snapshot: Dictionary = {}
var refresh_count := 0

func construct() -> void:
	name = "PhysicalCooperativeOrderNotice"
	position = LOCATION
	var backing := BoxMesh.new()
	backing.size = Vector3(3.25,1.70,0.065)
	var mesh := MeshInstance3D.new()
	mesh.name = "SupplierContractNoticeBacking"
	mesh.mesh = backing
	var frame := StandardMaterial3D.new()
	frame.albedo_color = Color("#bfa678")
	frame.roughness = 0.88
	mesh.material_override = frame
	add_child(mesh)
	status_board = MeshInstance3D.new()
	status_board.name = "ActualContractStatusFace"
	var face := BoxMesh.new()
	face.size = Vector3(3.09,1.55,0.073)
	status_board.mesh = face
	status_board.position.z = 0.047
	face_material = StandardMaterial3D.new()
	face_material.albedo_color = Color("#24473b")
	face_material.roughness = 0.87
	status_board.material_override = face_material
	add_child(status_board)
	status_label = Label3D.new()
	status_label.name = "ActualCooperativeAccountNotice"
	status_label.position = Vector3(0,0,0.10)
	status_label.font_size = 32
	status_label.pixel_size = 0.0062
	status_label.outline_size = 6
	status_label.modulate = Color("#fff4d8")
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status_label.no_depth_test = false
	add_child(status_label)

func sync_state(life: LifeState) -> void:
	if life == null or status_label == null:
		return
	var s: Dictionary = life.s
	var book: Dictionary = MarketSupplierCommitment.record(life)
	var pending: Dictionary = book.get("pending",{})
	var week: int = int(s.get("week",0))
	snapshot = {"week":week,"pending":not pending.is_empty(),
		"delivery_count":int(book.get("delivered",0)),
		"defaults":int(book.get("defaulted",0)),
		"blocked_until":int(book.get("blocked_until_week",0)),
		"quarantined":not book.get("quarantined_pending",{}).is_empty(),
		"balance":int(pending.get("balance",0)),
		"due_week":int(pending.get("due_week",0)),
		"order_id":int(pending.get("id",0)),
		"units":int(pending.get("units",0)),
		"quality":str(pending.get("quality","")),
		"extension_count":int(pending.get("extension_count",0)),
		"extension_fee_paid":int(pending.get("extension_fee_paid",0))}
	if not book.get("quarantined_pending",{}).is_empty():
		status_label.text = "COOPERATIVE · ACCOUNT REVIEW\nHistoric contract terms incomplete\nNo delivery, payment or refund issued\nSee the clerk for recorded concerns"
		face_material.albedo_color = Color("#673e43")
	elif not pending.is_empty():
		if int(pending.get("balance",0)) == 0:
			status_label.text = "COOPERATIVE · PREPAID ORDER\n#%d · %d %s bundles\nPAID IN FULL · WEEK %d DELIVERY\nBinding purchase; no refund" % [
				int(pending.get("id",0)),int(pending.get("units",0)),
				str(pending.get("quality","")).to_upper(),int(pending.get("due_week",0))]
			face_material.albedo_color = Color("#315949")
		else:
			status_label.text = "COOPERATIVE · YOUR SIGNED ORDER\n#%d · %d %s bundles\nNC %d DUE WEEK %d\nDeposit cannot be refunded" % [
				int(pending.get("id",0)),int(pending.get("units",0)),
				str(pending.get("quality","")).to_upper(),int(pending.get("balance",0)),
				int(pending.get("due_week",0))]
			if int(pending.get("extension_count",0)) > 0:
				# Keep the same four text rows on the narrow original notice.
				status_label.text = status_label.text.replace("Deposit cannot be refunded","EXTENDED ONCE · NO REFUND")
			face_material.albedo_color = Color("#625039")
	elif week < int(book.get("blocked_until_week",0)):
		status_label.text = "COOPERATIVE · CONTRACT RESTRICTED\nMissed supplier balance\nNo forward orders until Week %d\nAsk the clerk about your account" % int(book["blocked_until_week"])
		face_material.albedo_color = Color("#634039")
	else:
		status_label.text = "COOPERATIVE · SUPPLIER ACCOUNTS\nNo outstanding forward order\nDelivered: %d  ·  Defaults: %d\nSpeak to clerk for paid terms" % [
			int(book.get("delivered",0)),int(book.get("defaulted",0))]
		face_material.albedo_color = Color("#24473b")
	refresh_count += 1

func diagnostics() -> Dictionary:
	var result: Dictionary = snapshot.duplicate(true)
	result["installed"] = status_label != null
	result["status_text"] = status_label.text if status_label != null else ""
	result["refreshes"] = refresh_count
	result["read_only"] = true
	result["adds_collision"] = false
	return result
