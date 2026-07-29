extends Node

signal scripts_updated
signal script_received(script_index: int)

const PATH: String = "user://scripts"

var scripts: Array[PackedStringArray] = [] ## [[Title, Text], ...]


func _ready() -> void:
	if FileAccess.file_exists(PATH):
		var file: FileAccess = FileAccess.open(PATH, FileAccess.READ)
		scripts = file.get_var()
		scripts_updated.emit()


func on_script_received(text: String) -> void:
	var title: String = text.get_slice('\n', 0)
	var script: String = text.trim_prefix(title).strip_edges()

	if title.is_empty() and script.is_empty():
		return
	while scripts.size() >= 10:
		scripts.remove_at(0)
	scripts.append([title, script])

	_save_to_disk()
	scripts_updated.emit()
	script_received.emit(scripts.size() - 1)


func delete_script(index: int) -> void:
	scripts.remove_at(index)
	_save_to_disk()
	scripts_updated.emit()


func _save_to_disk() -> void:
	var file: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	var _err: int = file.store_var(scripts)


func _find_script(script: PackedStringArray, title: String) -> bool:
	return script[0] == title


func _add_from_clipboard() -> void:
	on_script_received("Clipboard\n" + DisplayServer.clipboard_get())
