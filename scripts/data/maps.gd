class_name Maps
## The four maps. Each run is played on one map: special events at levels 25
## and 75, the map's boss at 50 and its final boss at 100 (beating it wins the
## run and unlocks the next map).

const LIST := [
	{
		"id": "spires", "name": "NIGHT SPIRES", "bg": "bg_stage1",
		"tint": Color(1, 1, 1), "enemy_tint": Color(1, 1, 1),
		"events": ["gauntlet", "swarm"], "boss": "grimbeak", "final": "hollow_king",
		"bullet": Color("cba6f7"), "accent": Color("89b4fa"),
		"blurb": "Where it all started. Crows, spires and GRIMBEAK.",
	},
	{
		"id": "aero", "name": "AERO LAGOON", "bg": "bg_aero",
		"tint": Color(0.75, 1.15, 1.45), "enemy_tint": Color(0.8, 1.1, 1.35),
		"events": ["bubbles", "tide"], "boss": "globule", "final": "tidecaller",
		"bullet": Color("89dceb"), "accent": Color("74c7ec"),
		"blurb": "Glossy skies, bubbles and very angry dolphins.",
	},
	{
		"id": "castle", "name": "PALE CASTLE", "bg": "bg_castle",
		"tint": Color(1.15, 0.7, 0.75), "enemy_tint": Color(1.2, 0.75, 0.8),
		"events": ["bats", "bloodmoon"], "boss": "countess", "final": "pale_lord",
		"bullet": Color("e64553"), "accent": Color("f38ba8"),
		"blurb": "Pale halls, bats and something thirsty.",
	},
	{
		"id": "heaven", "name": "WRATH OF HEAVEN", "bg": "bg_heaven",
		"tint": Color(1.3, 1.2, 1.45), "enemy_tint": Color(1.25, 1.15, 1.4),
		"events": ["feathers", "judgement"], "boss": "seraph", "final": "archangel",
		"bullet": Color("f5e0dc"), "accent": Color("cba6f7"),
		"blurb": "The angels have seen what you did. They are furious.",
	},
]

const BOSS_NAMES := {
	"grimbeak": "GRIMBEAK", "hollow_king": "HOLLOW KING",
	"globule": "GLOBULE", "tidecaller": "TIDECALLER",
	"countess": "THE COUNTESS", "pale_lord": "THE PALE LORD",
	"seraph": "SERAPH", "archangel": "THE ARCHANGEL",
}

const EVENT_NAMES := {
	"gauntlet": "GAUNTLET!  OBSTACLES EVERYWHERE",
	"swarm": "ELITE SWARM!  SURVIVE",
	"bubbles": "BUBBLE STORM!",
	"tide": "RISING TIDE!  THREAD THE CURRENT",
	"bats": "BAT SWARM!",
	"bloodmoon": "BLOOD MOON RISES",
	"feathers": "FEATHER RAIN!",
	"judgement": "JUDGEMENT!  LEAVE THE LIT LANES",
}


static func current() -> Dictionary:
	return LIST[clampi(RunState.map, 0, LIST.size() - 1)]


static func count() -> int:
	return LIST.size()
