class_name TouchLayout
extends RefCounted
# التخطيط متناسب مع الشاشة، مع فصل واضح بين مناطق التحكم والكاميرا.

const REFERENCE_HEIGHT := 720.0

static func scale_for(size: Vector2) -> float:
	return clampf(minf(size.x, size.y) / REFERENCE_HEIGHT, 0.6, 2.2)


static func compute(size: Vector2) -> Dictionary:
	var s := scale_for(size)
	var margin := 24.0 * s
	var jr := 82.0 * s
	var joystick_center := Vector2(margin + jr + 18.0 * s, size.y - margin - jr)
	var attack := Vector2(size.x - margin - 68.0 * s, size.y - margin - 68.0 * s)
	return {
		"scale": s,
		"screen_size": size,
		"joystick": {"center": joystick_center, "radius": jr},
		"buttons": {
			"attack": {"center": attack, "radius": 58.0 * s},
			"jump": {"center": attack + Vector2(-18.0, -122.0) * s, "radius": 43.0 * s},
			"run": {"center": attack + Vector2(-126.0, 4.0) * s, "radius": 40.0 * s},
			"interact": {"center": attack + Vector2(-122.0, -108.0) * s, "radius": 40.0 * s},
		},
	}


# الضوابط لها الأولوية. أي مساحة متبقية في النصف الأيمن مخصصة لتدوير الكاميرا.
static func hit_test(layout: Dictionary, pos: Vector2) -> String:
	for k in ["attack", "jump", "run", "interact"]:
		var b: Dictionary = layout["buttons"][k]
		if pos.distance_to(b["center"]) <= float(b["radius"]) * 1.12:
			return k

	var j: Dictionary = layout["joystick"]
	if pos.distance_to(j["center"]) <= float(j["radius"]) * 1.45:
		return "joystick"

	var screen: Vector2 = layout.get("screen_size", Vector2.ZERO)
	if screen.x > 0.0 and pos.x >= screen.x * 0.43:
		return "camera"
	return ""
