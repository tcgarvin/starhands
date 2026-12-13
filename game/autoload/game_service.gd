class_name GameService
extends Node
## The one door between the client and the game's authority.
## Today the authority is local (this file + a save in user://). Later a
## RemoteGameService implements the same calls against a server, so screens
## must only talk to `Game`, never to the save file or to each other's state.
##
## Rules for callers: treat every result as a snapshot (it is a copy), and
## react to `state_changed` instead of polling.

signal state_changed

const SAVE_VERSION := 1
const START_CREDITS := 120

var save_path := "user://save.json"
var persist := true
var _state: Dictionary = {}

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--no-save" in args:
		persist = false
	if "--fresh" in args or not persist:
		_state = _new_state()
	else:
		load_or_new()

# --- clock -----------------------------------------------------------------

## Game time in unix seconds. The dev time-advance shifts it forward, so
## every rule that reads the clock sees skipped time as real time passing.
func now() -> int:
	return int(Time.get_unix_time_from_system()) + int(_state.get("clock_offset", 0))

func advance_time(seconds: int) -> void:
	_state["clock_offset"] = int(_state.get("clock_offset", 0)) + seconds
	_commit()

# --- profile ---------------------------------------------------------------

func has_profile() -> bool:
	return _state.get("profile") != null

func sign_on(player_name: String, portrait := 0) -> void:
	var n := player_name.strip_edges().to_upper().left(12)
	if n == "":
		n = "HAND"
	_state["profile"] = {"name": n, "portrait": portrait, "joined": now()}
	_state["ship"] = {"name": "MOTH", "hull": "TUG"}
	_add_ledger("SIGN-ON BONUS", START_CREDITS)
	_commit()

func get_state() -> Dictionary:
	return _state.duplicate(true)

func credits() -> int:
	return int(_state.get("credits", 0))

# --- persistence -------------------------------------------------------------

func load_or_new() -> void:
	_state = _new_state()
	if not FileAccess.file_exists(save_path):
		return
	var txt := FileAccess.get_file_as_string(save_path)
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary and int(parsed.get("version", 0)) == SAVE_VERSION:
		_state = parsed
	# Older or broken saves are ignored for now; migrations come with real data.

func reset() -> void:
	_state = _new_state()
	_commit()

func _new_state() -> Dictionary:
	return {"version": SAVE_VERSION, "profile": null, "credits": 0, "ship": null,
		"ledger": [], "clock_offset": 0}

func _add_ledger(what: String, amount: int) -> void:
	_state["credits"] = int(_state.get("credits", 0)) + amount
	_state["ledger"].append({"t": now(), "what": what, "amount": amount})

func _commit() -> void:
	if persist:
		var f := FileAccess.open(save_path, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(_state))
	state_changed.emit()
