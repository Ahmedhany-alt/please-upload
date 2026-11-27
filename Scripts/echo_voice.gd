extends Node

var voice_id: String = ""
var voice_enabled: bool = true
var voice_ready: bool = false

var voice_volume: int = 100
var voice_pitch: float = 1.0
var voice_rate: float = 1.35


func _ready() -> void:
	for attempt in range(20):
		var voices: PackedStringArray = DisplayServer.tts_get_voices_for_language("en")

		if not voices.is_empty():
			voice_id = voices[0]
			voice_ready = true
			print("ECHO TTS READY: ", voice_id)
			return

		await get_tree().create_timer(0.25).timeout
	print("ECHO TTS: No English voices were found.")
	print("AVAILABLE VOICES: ", DisplayServer.tts_get_voices())


func speak(message: String) -> void:
	if not voice_enabled:
		return

	if not voice_ready or voice_id.is_empty():
		push_warning("ECHO TTS: Voice is not ready. Cannot speak yet.")
		return

	var clean_message: String = remove_bbcode(message).strip_edges()

	if clean_message.is_empty():
		return

	DisplayServer.tts_speak(
		clean_message,
		voice_id,
		voice_volume,
		voice_pitch,
		voice_rate,
		0,
		false
	)


func speak_batch(messages: PackedStringArray) -> void:
	var combined_message: String = " ".join(messages)
	speak(combined_message)


func remove_bbcode(message: String) -> String:
	var regex := RegEx.new()
	regex.compile("\\[/?[a-zA-Z][^\\]]*\\]")
	return regex.sub(message, "", true)


func stop_speaking() -> void:
	DisplayServer.tts_stop()


func set_voice_enabled(enabled: bool) -> void:
	voice_enabled = enabled

	if not voice_enabled:
		stop_speaking()


func set_voice_rate(rate: float) -> void:
	voice_rate = clampf(rate, 0.1, 10.0)


func set_voice_volume(volume: int) -> void:
	voice_volume = clampi(volume, 0, 100)


func set_voice_pitch(pitch: float) -> void:
	voice_pitch = clampf(pitch, 0.0, 2.0)
