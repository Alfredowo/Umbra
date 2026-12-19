extends SceneTree

const RecordsScript := preload("res://scripts/records.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var records := RecordsScript.new("")
	assert(records.entries.is_empty())
	assert(records.add_record(0, 30) == -1, "Una partida sin puntos no entra al Top")
	assert(records.add_record(500, 40, 3) == 0)
	assert(records.add_record(900, 20, 5) == 0)
	assert(records.add_record(700, 50, 4) == 1)
	assert(records.add_record(700, 90, 6) == 1, "Con el mismo puntaje gana quien resistió más")
	assert(records.entries.map(func(entry: Dictionary) -> int: return entry["score"]) == [900, 700, 700, 500])
	assert(records.entries[1]["seconds"] == 90)
	assert(records.add_record(100, 10) == 4)
	assert(records.entries.size() == RecordsScript.MAX_ENTRIES)
	assert(records.add_record(50, 99) == -1, "Un puntaje por debajo del Top no se guarda")
	assert(records.entries.size() == RecordsScript.MAX_ENTRIES)
	assert(records.qualifies(101) and not records.qualifies(100) and not records.qualifies(0))
	assert(records.add_record(2000, 5) == 0)
	assert(records.entries.size() == RecordsScript.MAX_ENTRIES and records.entries.back()["score"] == 500)
	assert(records.best_score() == 2000)
	assert(RecordsScript.format_time(75) == "01:15")
	assert(RecordsScript.format_score(1234567) == "1,234,567")
	var lines := records.format_lines(0).split("\n")
	assert(lines.size() == 5 and lines[0].begins_with("▶ 1.") and lines[1].begins_with("   2."))
	assert("2,000 PTS" in lines[0] and "00:05" in lines[0])

	var path := "user://codex-records-test.cfg"
	var persisted := RecordsScript.new(path)
	persisted.clear()
	assert(persisted.add_record(1500, 70, 8) == 0)
	assert(persisted.add_record(800, 30, 2) == 1)
	var reloaded := RecordsScript.new(path)
	assert(reloaded.entries.size() == 2 and reloaded.entries[0]["score"] == 1500 and reloaded.entries[1]["seconds"] == 30)
	var damaged := ConfigFile.new()
	damaged.set_value("records", "entries", [{"score": "300", "seconds": -4}, "basura", {"sin_puntaje": 1}, {"score": 900}])
	damaged.save(path)
	var recovered := RecordsScript.new(path)
	assert(recovered.entries.size() == 2 and recovered.entries[0]["score"] == 900 and recovered.entries[1]["seconds"] == 0, "Los datos dañados se sanean")
	var no_file := RecordsScript.new("user://codex-records-missing.cfg")
	assert(no_file.entries.is_empty())

	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene.records.path = ""
	scene.records.entries.clear()
	assert(not scene.records_label.visible, "Sin récords no se muestra el Top en el menú")
	scene._start_game()
	scene.score = 1200
	scene.game_elapsed = 61.0
	scene.kill_count = 7
	scene.player.health = 1
	scene.player.take_hit(5)
	scene.on_player_hit()
	assert(scene.over and scene.run_record_rank == 0)
	assert(scene.records.entries.size() == 1 and scene.records.entries[0]["score"] == 1200 and scene.records.entries[0]["seconds"] == 61)
	assert("NUEVO RÉCORD" in scene.help_label.text)
	assert(scene.records_label.visible and "1,200" in scene.records_label.text and "▶" in scene.records_label.text)
	scene._on_action_pressed()
	assert(not scene.records_label.visible, "El Top se oculta durante la partida")
	scene.score = 300
	scene.game_elapsed = 20.0
	scene.player.health = 1
	scene.player.invulnerability_timer = 0.0
	scene.player.take_hit(5)
	scene.on_player_hit()
	assert(scene.run_record_rank == 1 and "Récord n.º 2" in scene.help_label.text)
	scene._return_to_menu()
	assert(not scene.records_label.visible, "El menú inicial ya no muestra la lista de récords")
	assert(scene.records_button.visible and scene.records_button.text == "RÉCORDS")
	assert(not scene.records_screen.visible and scene.records.entries.size() == 2)
	scene._open_records()
	assert(scene.records_screen.visible and "1,200" in scene.records_list_label.text and "300" in scene.records_list_label.text)
	scene._close_records()
	assert(not scene.records_screen.visible)
	var saved_entries: Array = scene.records.entries.duplicate(true)
	scene.records.entries.clear()
	assert(scene.records_screen_text() == "Todavía no hay partidas registradas.")
	scene.records.entries.append_array(saved_entries)
	scene._start_game(true)
	assert(not scene.records_button.visible and not scene.records_screen.visible)
	scene.score = 99999
	scene.player.health = 1
	scene.player.invulnerability_timer = 0.0
	scene.player.take_hit(5)
	scene.on_player_hit()
	assert(scene.run_record_rank == -1 and scene.records.entries.size() == 2, "La sala de pruebas no registra récords")
	assert(not scene.records_label.visible)
	scene.free()
	var absolute := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(absolute)
	print("Godot records tests passed")
	quit()
