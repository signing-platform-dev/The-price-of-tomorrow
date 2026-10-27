extends RefCounted
class_name NPCDialogue
## Authored conversation contexts for the actual nine distinct NPCs.
## All story responses are *interpretations* of canonical LifeState
## outcomes, not alternate RNG, generated trust points or scripted wins.
const PATH := "res://data/npc_dialogue.json"
var life: LifeState
var characters: Dictionary = {}

func _init(game: LifeState) -> void:
	life = game
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if raw is Dictionary:
		characters = raw.get("characters",{})

func character_line(id: String) -> String:
	var script: Dictionary = characters.get(id,{})
	if script.is_empty() or not life.s.get("npcs",{}).has(id):
		return "They watch you approach, weighing how much of the day remains."
	var relation: int = int(life.s.get("relations",{}).get(id,0))
	var npc: Dictionary = life.s["npcs"][id]
	var previous: Array = npc.get("memories",[])
	var line: String = str(script.get("opening",""))
	if relation <= -3:
		line = str(script.get("guarded",line))
	elif relation >= 3 and not previous.is_empty():
		line = str(script.get("trusted",line))
	if id in ["nia","tarek"] and 			str(life.s.get("city",{}).get("market_society",{}).get("credit_terms","ordinary")) == "tight":
		line += " The market's tighter credit terms shadow this conversation."
	var due: Dictionary = NPCReciprocity.pending(life.s,id)
	if not due.is_empty():
		line += " An earlier introduction remains unsettled until week %d." % int(due["due_week"])
	return line

func react(id: String, action: String, canonical: String) -> String:
	var script: Dictionary = characters.get(id,{})
	if script.is_empty():
		return canonical
	var tag := ""
	if action == "listen":
		tag = "listen_receptive" if canonical.begins_with("They share") else 			("listen_guarded" if canonical.begins_with("They remain guarded") else "")
	elif action == "request":
		tag = "request_granted" if canonical.begins_with("A favor is granted") else 			("request_refused" if canonical.begins_with("They refuse") else "")
	elif action == "challenge":
		tag = "challenge_documented" if canonical.begins_with("Your evidence") else 			("challenge_failed" if canonical.begins_with("The confrontation") else "")
	elif action == "reciprocate" and canonical.begins_with("You set aside"):
		tag = "trusted"
	var authored: String = str(script.get(tag,""))
	if authored == "":
		return canonical
	var result: String = str(script.get("name",id.capitalize())) + ': "' + authored + '"'
	if not canonical.is_empty():
		result += "\nResult: " + canonical
	return result

func relationship_summary(id: String) -> String:
	var actor: Dictionary = life.s.get("npcs",{}).get(id,{})
	var memories: Array = actor.get("memories",[])
	var display := "No previous conversation recorded."
	if not memories.is_empty():
		var last: Dictionary = memories[0]
		display = "Last encounter W%d: %s — %s" % [
			int(last.get("week",0)),str(last.get("approach","")).capitalize(),
			str(last.get("text",""))]
	var debt: Dictionary = NPCReciprocity.pending(life.s,id)
	if not debt.is_empty():
		display += "\nReciprocity: help with correspondence before week %d. Cost NC %d and 1 time, or trust may diminish." % [
			int(debt["due_week"]),NPCReciprocity.COST_NC]
	return display
