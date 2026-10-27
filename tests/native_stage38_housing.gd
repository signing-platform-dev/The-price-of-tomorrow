extends SceneTree
## Stage 38 native acceptance: actual housing payments, saved rent debt, time
## costs, eviction, family-shared relief and read-only weekly receipts.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE38 FAIL: " + why)
	quit(1)

func _verify() -> void:
	var tenant := LifeState.new()
	tenant.new_game("Stage38 Housing","working")
	tenant.travel("home")
	var empty: Dictionary = HouseholdHousing.record(tenant)
	if str(empty.get("mode","")) != "shared" or int(empty.get("arrears",-1)) != 0:
		_fail("New lives did not start with ordinary, already-funded shared housing.")
		return
	var initial: String = JSON.stringify(tenant.s)
	var offer: Dictionary = tenant.housing_quote("move_private")
	if not bool(offer.get("allowed",false)) or JSON.stringify(tenant.s) != initial:
		_fail("Housing quote mutated money, time, RNG or saved life.")
		return
	var previous_cash: int = int(tenant.s["stats"]["money"])
	var previous_time: int = int(tenant.s["focus"])
	var seed: int = int(tenant.s["seed"])
	var moved: String = tenant.housing_action("move_private")
	var charged_upfront: int = int(offer["cash_due_now"])
	if not moved.contains("independent room") or str(HouseholdHousing.record(tenant)["mode"]) != "private" or \
			int(tenant.s["stats"]["money"]) != previous_cash-charged_upfront or \
			int(tenant.s["focus"]) != previous_time-1 or int(tenant.s["seed"]) != seed:
		_fail("Housing move failed to take only real setup cash/time, or altered luck.")
		return
	if tenant.housing_quote("move_private")["allowed"]:
		_fail("Repeat leasing of an existing room is incorrectly available.")
		return
	tenant.end_week()
	var record: Dictionary = HouseholdHousing.record(tenant)
	var paid: int = int(record.get("lifetime_premium_paid",0))
	if paid <= 0 or int(record.get("arrears",0)) != 0:
		_fail("Actual private rent was not charged exactly once after normal living costs.")
		return
	var state_after_rent: String = JSON.stringify(tenant.s)
	if HouseholdHousing.charge_week(tenant) != "" or JSON.stringify(tenant.s) != state_after_rent:
		_fail("Duplicate weekly housing settlement minted a second payment or social result.")
		return
	# No cash may become a fictitious rent payment. Arrears survive eviction.
	tenant.s["stats"]["money"] = 0
	tenant.end_week()
	var missed_one: int = int(HouseholdHousing.record(tenant)["arrears"])
	if missed_one <= 0 or str(HouseholdHousing.record(tenant)["mode"]) != "private":
		_fail("First unpaid private rent did not become an outstanding obligation.")
		return
	tenant.end_week()
	var evicted: Dictionary = HouseholdHousing.record(tenant)
	if str(evicted["mode"]) != "shared" or int(evicted["evictions"]) != 1 or \
			int(evicted["arrears"]) <= missed_one:
		_fail("Repeated nonpayment did not end occupancy while preserving rent debt.")
		return
	tenant.travel("home")
	tenant.s["stats"]["money"] = int(evicted["arrears"])+50
	var due: int = int(evicted["arrears"])
	var paid_before: int = int(evicted["lifetime_premium_paid"])
	var cleared: String = tenant.housing_action("settle_arrears")
	if not cleared.contains("actually outstanding") or int(evicted["arrears"]) != 0 or \
			int(evicted["lifetime_premium_paid"]) != paid_before+due or \
			int(tenant.s["stats"]["money"]) != 50:
		_fail("Documented housing rent debt did not settle against exact real cash.")
		return
	# Relatives contribute to costs, while caregiving remains an ACTUAL
	# player decision. No forced time debit is hidden inside next-week logic.
	var family := LifeState.new()
	family.new_game("Stage38 Care","working")
	family.travel("home")
	if int(family.s["stats"]["family"]) < 1:
		family.s["stats"]["family"] = 2
	var snapshot: String = JSON.stringify(family.s)
	var family_offer: Dictionary = family.housing_quote("share_family")
	if not bool(family_offer.get("allowed",false)) or JSON.stringify(family.s) != snapshot:
		_fail("Relatives' offer was unavailable or altered life merely by inspection.")
		return
	var family_cash_before: int = int(family.s["stats"]["money"])
	var moved_family: String = family.housing_action("share_family")
	if not moved_family.contains("shared roof") or int(family.s["stats"]["money"]) != family_cash_before:
		_fail("Co-housing awarded fictitious cash or did not change residency.")
		return
	var next_preview: Dictionary = WeekReckoning.preview(family)
	if int(next_preview["estimated_household_cost"]) >= 125 or \
			str(next_preview.get("housing_mode","")) != "family":
		_fail("Week preview concealed actual household-cost relief.")
		return
	var frozen: String = JSON.stringify(family.s)
	var care_offer: Dictionary = family.housing_quote("provide_care")
	if not bool(care_offer.get("allowed",false)) or JSON.stringify(family.s) != frozen:
		_fail("Voluntary family care quote was unavailable or mutated the life.")
		return
	var mira_relation_before: int = int(family.s["relations"].get("mira",0))
	var mira_memories_before: int = family.s["npcs"]["mira"]["memories"].size()
	var care_cash: int = int(family.s["stats"]["money"])
	var care_focus: int = int(family.s["focus"])
	var care_seed: int = int(family.s["seed"])
	var care_message: String = family.housing_action("provide_care")
	if not care_message.contains("chose") or \
			int(family.s["focus"]) != care_focus-1 or \
			int(family.s["stats"]["money"]) != care_cash or \
			int(family.s["seed"]) != care_seed or \
			bool(family.housing_quote("provide_care").get("allowed",false)) or \
			int(family.s["relations"].get("mira",0)) != mini(20,mira_relation_before+1) or \
			family.s["npcs"]["mira"]["memories"].size() != mira_memories_before+1:
		_fail("Family care was not a single conserved voluntary time decision.")
		return
	var preview_done: Dictionary = WeekReckoning.preview(family)
	if not bool(preview_done.get("housing_care_given_this_cycle",false)):
		_fail("Forecast ignored care already voluntarily contributed.")
		return
	var check: String = JSON.stringify(family.s)
	WeekReckoning.preview(family)
	if JSON.stringify(family.s) != check:
		_fail("Week forecast secretly changed money, relationships or luck.")
		return
	family.end_week()
	if int(family.s["economy"]["weekly_household_cost"]) >= 125:
		_fail("Relatives did not reduce actual living costs.")
		return
	family.end_week()
	family.end_week()
	var family_record: Dictionary = HouseholdHousing.record(family)
	if str(family_record.get("mode","")) != "family" or \
			int(family_record["family_attention_weeks"]) != 1 or \
			int(family_record["missed_care_cycles"]) != 0 or \
			int(family.s["focus"]) != int(family.s["max_focus"]):
		_fail("The fourth-week reckoning ignored contributed care or took time automatically.")
		return
	# Deliberately skipping two caregiving obligations is not morally graded:
	# relatives respond to actual unmet labor demands and can revoke lodging.
	var neglect := LifeState.new()
	neglect.new_game("Stage38 Neglect","working")
	neglect.travel("home")
	neglect.s["stats"]["family"] = maxi(2,int(neglect.s["stats"]["family"]))
	neglect.housing_action("share_family")
	for i in range(7):
		neglect.end_week()
	var neglected_memories: Array = neglect.s["npcs"]["mira"]["memories"]
	if neglected_memories.size() < 3 or \
			not str(neglected_memories[0].get("text","")).contains("withdrew shelter"):
		_fail("The family's refusal was not remembered by a named NPC.")
		return
	var withdrawn: Dictionary = HouseholdHousing.record(neglect)
	if str(withdrawn["mode"]) != "shared" or \
			int(withdrawn.get("family_invitation_withdrawn",0)) != 1 or \
			int(withdrawn.get("family_blocked_until_week",0)) <= int(neglect.s["week"]) or \
			int(withdrawn["family_attention_weeks"]) != 0 or \
			int(neglect.s["focus"]) != int(neglect.s["max_focus"]):
		_fail("Neglect did not trigger autonomous loss of housing without forced time or new money.")
		return
	if bool(neglect.housing_quote("share_family").get("allowed",false)):
		_fail("Relatives immediately offered an exploitably free room after withdrawing it.")
		return
	# Migration must not rewrite original finances, story or external debts.
	var legacy := LifeState.new()
	legacy.s = family.s.duplicate(true)
	legacy.s.erase("household_housing")
	var original_money: int = int(legacy.s["stats"]["money"])
	var original_ledger: String = JSON.stringify(legacy.s["finance"]["ledger"])
	var original_seed: int = int(legacy.s["seed"])
	legacy._migrate_street()
	if str(HouseholdHousing.record(legacy)["mode"]) != "shared" or \
			int(legacy.s["stats"]["money"]) != original_money or \
			JSON.stringify(legacy.s["finance"]["ledger"]) != original_ledger or \
			int(legacy.s["seed"]) != original_seed:
		_fail("Older save migration created or destroyed paid money or commitments.")
		return
	print("STAGE38 PASS: conserved housing cash/time, read-only quotes,")
	print("private rent, persistent eviction debt, CHOSEN care, relative agency and migration.")
	quit(0)
