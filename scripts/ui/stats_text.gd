class_name StatsText
## Turns RunState stats into readable text for the stats screen and upgrade cards.

const LABELS := {
	"bullet_damage": "Bullet damage",
	"fire_interval": "Fire rate",
	"projectiles": "Bullets per shot",
	"pierce": "Pierce",
	"hammer_damage": "Hammer damage",
	"hammer_cooldown": "Hammer cooldown",
	"hammer_reach": "Hammer reach",
	"magnet": "Pickup range",
	"volatile": "Volatile",
}


static func fmt(stat: String, v: float) -> String:
	match stat:
		"fire_interval":
			return "%.1f/s" % (1.0 / v)
		"hammer_cooldown":
			return "%.2fs" % v
		"hammer_reach":
			return "%d%%" % roundi(v * 100.0)
		"magnet", "projectiles", "pierce", "volatile":
			return "%d" % roundi(v)
	return "%.1f" % v


static func rows() -> Array:
	var out: Array = []
	out.append(["Hearts", "%.1f / %d" % [RunState.hearts, int(RunState.max_hearts)]])
	for stat in LABELS:
		out.append([LABELS[stat], fmt(stat, RunState.stat(stat))])
	out.append(["Style XP bonus", "x%.2f" % Style.xp_mult()])
	out.append(["Hammer chain", "%d / 6" % (RunState.hammer_chain % 6)])
	return out


static func preview(u: UpgradeData) -> String:
	if u.mode == "heal":
		return "Hearts  %.1f → %.1f" % [RunState.hearts, min(RunState.max_hearts, RunState.hearts + u.amount)]
	var now := RunState.stat(u.stat)
	var next := now + u.amount if u.mode == "add" else now * u.amount
	return "%s  %s → %s" % [LABELS.get(u.stat, u.stat), fmt(u.stat, now), fmt(u.stat, next)]
