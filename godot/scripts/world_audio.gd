extends Node
class_name WorldAudio
## Authored, original procedural PCM audio. Audio defaults off (opt in).
## No embedded third-party samples, songs, voices, or external downloads.
const RATE := 16000
const PI2 := TAU

var ambience: AudioStreamPlayer
var effects: AudioStreamPlayer
var enabled := false
var hub := "market"
var played_effects := 0
var sounds: Dictionary = {}

func setup(district: String, allow_sound: bool = false) -> void:
	hub = district
	ambience = AudioStreamPlayer.new()
	ambience.name = "OriginalAmbientLoop"
	ambience.volume_db = -25.0
	add_child(ambience)
	effects = AudioStreamPlayer.new()
	effects.name = "OriginalFeedback"
	effects.volume_db = -11.0
	effects.max_polyphony = 3
	add_child(effects)
	sounds["market"] = _generate_clip("market",2.0,true)
	sounds["civic"] = _generate_clip("civic",2.0,true)
	sounds["campus"] = _generate_clip("campus",2.0,true)
	sounds["home"] = _generate_clip("home",2.0,true)
	sounds["harbor"] = _generate_clip("harbor",2.0,true)
	sounds["press"] = _generate_clip("press",2.0,true)
	sounds["footstep"] = _generate_clip("footstep",0.15,false)
	sounds["confirm"] = _generate_clip("confirm",0.24,false)
	sounds["decline"] = _generate_clip("decline",0.26,false)
	ambience.stream = sounds.get(hub,sounds["market"])
	set_enabled(allow_sound)

func _generate_clip(kind: String, duration: float, looped: bool) -> AudioStreamWAV:
	var frames := int(duration * float(RATE))
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / float(RATE)
		var phase: float = TAU * t
		# Hash-based steady noise, not RNG: audio never advances story/economy
		# randomness, and end-of-loop edges are softly enveloped.
		var hash_value := (i * 1103515245 + 12345) & 0x7fffffff
		var noise := (float(hash_value % 65521) / 32760.5) - 1.0
		var sound := 0.0
		if kind == "market":
			sound = 0.32 * sin(phase * 64.0) + 0.20 * sin(phase * 112.0) + noise * 0.15
			sound *= 0.40 + 0.12 * sin(phase * 1.0)
		elif kind == "civic":
			sound = (0.40 * sin(phase * 88.0) + 0.15 * sin(phase * 132.0))
			sound *= 0.28 + 0.12 * sin(phase * 0.5)
		elif kind == "campus":
			sound = (0.28 * sin(phase * 110.0) + 0.18 * sin(phase * 165.0))
			sound *= 0.34 + 0.07 * sin(phase * 0.5)
		elif kind == "home":
			# Modest, non-identifiable shared courtyard sounds. No spoken
			# dialogue, stock recordings or synthetic story effects.
			sound = 0.15 * sin(phase * 69.0) + 0.13 * sin(phase * 103.0)
			sound += noise * 0.08
			sound *= 0.27 + 0.08 * sin(phase * 0.5)
		elif kind == "harbor":
			# Original low harbor wind and distant working machinery only;
			# sound does not claim anybody is actually paid a wage.
			sound = 0.18*sin(phase*47.0)+0.07*sin(phase*91.0)+noise*0.10
			sound *= 0.26+0.09*sin(phase*0.5)
		elif kind == "press":
			sound = 0.16*sin(phase*84.0)+0.09*sin(phase*124.0)+noise*0.08
			sound *= 0.30+0.07*sin(phase*0.5)
		elif kind == "footstep":
			sound = noise * 0.64 + sin(phase * 89.0) * 0.22
			sound *= pow(maxf(0.0, 1.0 - t / duration),2.3)
		elif kind == "confirm":
			sound = 0.46 * sin(phase * 520.0) + 0.23 * sin(phase * 780.0)
			sound *= maxf(0.0,1.0-t / duration)
		elif kind == "decline":
			sound = 0.42 * sin(phase * 185.0) + 0.19 * sin(phase * 129.0)
			sound *= maxf(0.0,1.0-t / duration)
		if looped:
			var edge: float = minf(1.0, minf(t, duration-t) / 0.08)
			sound *= maxf(0.0,edge)
		else:
			sound *= minf(1.0,t / 0.006)
		var quantized := clampi(roundi(sound * 22500.0), -32767, 32767)
		var unsigned := quantized & 0xffff
		bytes[i * 2] = unsigned & 0xff
		bytes[i * 2 + 1] = (unsigned >> 8) & 0xff
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.stereo = false
	clip.data = bytes
	if looped:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_begin = 0
		clip.loop_end = frames
	return clip

func set_enabled(active: bool) -> void:
	enabled = active
	if ambience == null:
		return
	if active:
		if not ambience.playing:
			ambience.play()
	else:
		ambience.stop()
		effects.stop()

func sound_status() -> String:
	return "ON" if enabled else "OFF"

func cue(kind: String) -> void:
	if not enabled or effects == null or not sounds.has(kind):
		return
	effects.stream = sounds[kind]
	effects.play()
	played_effects += 1

func change_hub(next_hub: String) -> void:
	hub = next_hub if ["market","civic","campus","home","harbor","press"].has(next_hub) else "market"
	if ambience != null:
		ambience.stream = sounds[hub]
		if enabled:
			ambience.play()

func clip_samples(kind: String) -> int:
	if not sounds.has(kind):
		return 0
	var clip: AudioStreamWAV = sounds[kind]
	return clip.data.size() / 2
