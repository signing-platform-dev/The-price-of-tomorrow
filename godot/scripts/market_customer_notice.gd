extends Node3D
class_name MarketCustomerNotice
## Stage 34: a readable 3D consumer receipts notice on the real market
## premises. Source-backed, read-only, with no collision or phantom buyer.
var panel: MeshInstance3D
var heading: Label3D
var details: Label3D
var backing: StandardMaterial3D
var state_cache: Dictionary = {}
var refreshes := 0

func construct() -> void:
	name = "TrueCustomerReceiptNotice"
	position = Vector3(-8.15,3.15,-10.24)
	var shape := BoxMesh.new()
	shape.size = Vector3(3.70,1.45,0.07)
	panel = MeshInstance3D.new()
	panel.name = "CustomerAccountBacking"
	panel.mesh = shape
	backing = StandardMaterial3D.new()
	backing.albedo_color = Color("#3c4d50")
	backing.roughness = 0.94
	panel.material_override = backing
	add_child(panel)
	heading = Label3D.new()
	heading.name = "PaidSalesNotPredictions"
	heading.position = Vector3(0,0.48,0.075)
	heading.font_size = 27
	heading.pixel_size = 0.005
	heading.outline_size = 6
	heading.modulate = Color("#ffe2a6")
	heading.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(heading)
	details = Label3D.new()
	details.name = "ActualReceiptAndOpenClaim"
	details.position = Vector3(0,-0.19,0.082)
	details.font_size = 23
	details.pixel_size = 0.0049
	details.outline_size = 5
	details.modulate = Color("#eef3e9")
	details.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(details)

func sync_state(life: LifeState) -> void:
	if life == null or details == null:
		return
	var report: Dictionary = MarketCustomerReceipts.snapshot(life)
	state_cache = report.duplicate(true)
	var last: Dictionary = report.get("last_real_ticket",{})
	var concern: Dictionary = report.get("oldest_unresolved",{})
	heading.text = "MARKET CUSTOMER · REAL SALES"
	var sales_line: String = "No documented local paid sale yet"
	if not last.is_empty():
		sales_line = "PAID TICKET #%d · %d PARCELS · NC %d" % [
			int(last.get("id",0)),int(last.get("units",0)),
			int(last.get("cash_received",0))]
	var complaint_line: String = "No pending customer quality concern"
	if not concern.is_empty():
		complaint_line = "OPEN CONCERN #%d · %s · %s" % [
			int(concern.get("id",0)),str(concern.get("kind","")).to_upper(),
			str(concern.get("status","open")).to_upper()]
	var last_remedy: Dictionary = report.get("last_remedy",{})
	var remedy_line := "NO CUSTOMER REMEDY YET"
	if not last_remedy.is_empty():
		remedy_line = "CASE #%d · %s · NC %d REFUND · %d PAID ITEM" % [
			int(last_remedy.get("ticket_id",0)),
			str(last_remedy.get("action","")).replace("_customer","").to_upper(),
			int(last_remedy.get("cash_paid",0)),
			int(last_remedy.get("stock_given",0))]
	details.text = "%s\n%s\n%d UNRESOLVED · NOT PROVEN FAULT\n%s" % [
		sales_line,complaint_line,int(report.get("unresolved_claims",0)),remedy_line]
	backing.albedo_color = Color("#705044") if int(report.get("unresolved_claims",0)) > 0 else Color("#3c4d50")
	refreshes += 1

func diagnostics() -> Dictionary:
	var result: Dictionary = state_cache.duplicate(true)
	result["installed"] = panel != null and heading != null and details != null
	result["text"] = details.text if details != null else ""
	result["collision_shapes"] = 0
	result["refreshes"] = refreshes
	result["read_only"] = true
	return result
