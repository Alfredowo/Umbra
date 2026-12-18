extends RefCounted

# Mejores puntuaciones de las partidas normales, guardadas entre sesiones.
const MAX_ENTRIES := 5
const SECTION := "records"
const DEFAULT_PATH := "user://umbral-records.cfg"

var path := ""
var entries: Array[Dictionary] = []

static func default_path() -> String:
	# Las pruebas sin pantalla no deben tocar los récords reales del jugador.
	return "" if DisplayServer.get_name() == "headless" else DEFAULT_PATH

func _init(records_path: String = "<default>") -> void:
	path = default_path() if records_path == "<default>" else records_path
	load_records()

func load_records() -> void:
	entries.clear()
	if path.is_empty():
		return
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	var stored: Variant = config.get_value(SECTION, "entries", [])
	if stored is Array:
		for item in stored:
			if item is Dictionary and item.has("score"):
				_insert(_sanitize(item))
	_trim()

func save_records() -> void:
	if path.is_empty():
		return
	var config := ConfigFile.new()
	config.set_value(SECTION, "entries", entries)
	var error := config.save(path)
	if error != OK:
		push_warning("No se pudieron guardar los récords: %s" % error_string(error))

static func _sanitize(item: Dictionary) -> Dictionary:
	return {
		"score": maxi(0, int(item.get("score", 0))),
		"seconds": maxi(0, int(item.get("seconds", 0))),
		"kills": maxi(0, int(item.get("kills", 0)))
	}

# Devuelve la posición (0 = mejor) donde entra la partida, o -1 si no alcanza el Top.
func add_record(score: int, seconds: int, kills: int = 0) -> int:
	if score <= 0:
		return -1
	var entry := _sanitize({"score": score, "seconds": seconds, "kills": kills})
	var position := _insert(entry)
	if position >= MAX_ENTRIES:
		entries.erase(entry)
		return -1
	_trim()
	save_records()
	return position

func _insert(entry: Dictionary) -> int:
	var position := entries.size()
	for index in entries.size():
		if _is_better(entry, entries[index]):
			position = index
			break
	entries.insert(position, entry)
	return position

# Mayor puntaje primero; con el mismo puntaje gana quien resistió más tiempo.
static func _is_better(candidate: Dictionary, other: Dictionary) -> bool:
	if candidate["score"] != other["score"]:
		return candidate["score"] > other["score"]
	return candidate["seconds"] > other["seconds"]

func _trim() -> void:
	if entries.size() > MAX_ENTRIES:
		entries.resize(MAX_ENTRIES)

func qualifies(score: int) -> bool:
	return score > 0 and (entries.size() < MAX_ENTRIES or score > int(entries.back()["score"]))

func best_score() -> int:
	return 0 if entries.is_empty() else int(entries[0]["score"])

func clear() -> void:
	entries.clear()
	save_records()

static func format_time(seconds: int) -> String:
	return "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]

static func format_score(value: int) -> String:
	var digits := str(maxi(0, value))
	var formatted := ""
	for index in digits.length():
		formatted += digits.substr(index, 1)
		if index < digits.length() - 1 and (digits.length() - index - 1) % 3 == 0:
			formatted += ","
	return formatted

# Texto del Top; `highlight` marca la partida recién terminada.
func format_lines(highlight: int = -1) -> String:
	var lines: Array[String] = []
	for index in entries.size():
		var entry := entries[index]
		var marker := "▶ " if index == highlight else "   "
		lines.append("%s%d.  %s PTS  ·  %s" % [marker, index + 1, format_score(entry["score"]), format_time(entry["seconds"])])
	return "\n".join(lines)
