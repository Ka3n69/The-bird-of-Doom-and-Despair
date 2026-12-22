extends Node
## Pixel art sprites (ENDESGA 32), drawn at an integer scale with nearest filtering.
## Every sheet is a horizontal strip: [path, frames, frame width, frame height, ms per frame].

const SCALE := 3.0
const SHEETS := {
	"afterburn_fire": ["res://assets/pixel/fx/afterburn_fire.png", 4, 16, 16, 80],
	"beam_cap": ["res://assets/pixel/fx/beam_cap.png", 2, 12, 12, 60],
	"beam_segment": ["res://assets/pixel/fx/beam_segment.png", 2, 8, 12, 60],
	"bullet_enemy": ["res://assets/pixel/fx/bullet_enemy.png", 2, 10, 10, 120],
	"bullet_parryable": ["res://assets/pixel/fx/bullet_parryable.png", 4, 16, 16, 90],
	"bullet_player": ["res://assets/pixel/fx/bullet_player.png", 2, 10, 6, 80],
	"explosion": ["res://assets/pixel/fx/explosion.png", 7, 32, 32, 70],
	"explosion_big": ["res://assets/pixel/fx/explosion_big.png", 7, 64, 64, 80],
	"feather": ["res://assets/pixel/fx/feather.png", 4, 10, 10, 90],
	"gem_gold": ["res://assets/pixel/fx/gem_gold.png", 2, 10, 10, 300],
	"gem_xp": ["res://assets/pixel/fx/gem_xp.png", 2, 10, 10, 300],
	"gravity_well": ["res://assets/pixel/fx/gravity_well.png", 4, 48, 48, 80],
	"hammer_smear": ["res://assets/pixel/fx/hammer_smear.png", 3, 48, 48, 60],
	"hit_spark": ["res://assets/pixel/fx/hit_spark.png", 4, 16, 16, 50],
	"mine": ["res://assets/pixel/fx/mine.png", 2, 12, 12, 250],
	"muzzle_flash": ["res://assets/pixel/fx/muzzle_flash.png", 3, 16, 16, 40],
	"overdrive_aura": ["res://assets/pixel/fx/overdrive_aura.png", 4, 48, 48, 80],
	"parry_flash": ["res://assets/pixel/fx/parry_flash.png", 4, 24, 24, 50],
	"rocket": ["res://assets/pixel/fx/rocket.png", 2, 14, 8, 60],
	"screech": ["res://assets/pixel/fx/screech.png", 3, 32, 32, 70],
	"shield_bubble": ["res://assets/pixel/fx/shield_bubble.png", 2, 48, 48, 200],
	"shockwave": ["res://assets/pixel/fx/shockwave.png", 5, 48, 48, 60],
	"smoke_puff": ["res://assets/pixel/fx/smoke_puff.png", 4, 10, 10, 90],
	"grit_fly": ["res://assets/pixel/birds/grit_fly_sheet.png", 4, 32, 32, 90],
	"grit_idle": ["res://assets/pixel/birds/grit_idle.png", 1, 32, 32, 100],
	"boomer_fly": ["res://assets/pixel/birds/boomer_fly_sheet.png", 4, 32, 32, 90],
	"boomer_idle": ["res://assets/pixel/birds/boomer_idle.png", 1, 32, 32, 100],
	"zip_fly": ["res://assets/pixel/birds/zip_fly_sheet.png", 4, 32, 32, 90],
	"grimbeak_attack": ["res://assets/pixel/enemies/grimbeak_attack.png", 2, 64, 64, 120],
	"grimbeak_enraged_attack": ["res://assets/pixel/enemies/grimbeak_enraged_attack.png", 2, 64, 64, 120],
	"grimbeak_enraged_idle": ["res://assets/pixel/enemies/grimbeak_enraged_idle.png", 2, 64, 64, 200],
	"grimbeak_enraged_lunge": ["res://assets/pixel/enemies/grimbeak_enraged_lunge.png", 1, 64, 64, 100],
	"grimbeak_idle": ["res://assets/pixel/enemies/grimbeak_idle.png", 2, 64, 64, 200],
	"grimbeak_lunge": ["res://assets/pixel/enemies/grimbeak_lunge.png", 1, 64, 64, 100],
	"normie_elite_fly": ["res://assets/pixel/enemies/normie_elite_fly.png", 4, 24, 24, 110],
	"normie_fly": ["res://assets/pixel/enemies/normie_fly.png", 4, 24, 24, 110],
	"shooter_elite_fly": ["res://assets/pixel/enemies/shooter_elite_fly.png", 4, 24, 24, 110],
	"shooter_fly": ["res://assets/pixel/enemies/shooter_fly.png", 4, 24, 24, 110],
	"sniper_elite_fly": ["res://assets/pixel/enemies/sniper_elite_fly.png", 4, 24, 24, 110],
	"sniper_fly": ["res://assets/pixel/enemies/sniper_fly.png", 4, 24, 24, 110],
	"spinner_elite_fly": ["res://assets/pixel/enemies/spinner_elite_fly.png", 3, 28, 28, 70],
	"spinner_fly": ["res://assets/pixel/enemies/spinner_fly.png", 3, 28, 28, 70],
	"splitter_elite_fly": ["res://assets/pixel/enemies/splitter_elite_fly.png", 4, 28, 28, 110],
	"splitter_fly": ["res://assets/pixel/enemies/splitter_fly.png", 4, 28, 28, 110],
	"tank_elite_fly": ["res://assets/pixel/enemies/tank_elite_fly.png", 4, 32, 32, 110],
	"tank_fly": ["res://assets/pixel/enemies/tank_fly.png", 4, 32, 32, 110],
	"warden_elite_fly": ["res://assets/pixel/enemies/warden_elite_fly.png", 4, 32, 32, 110],
	"warden_fly": ["res://assets/pixel/enemies/warden_fly.png", 4, 32, 32, 110],
	"chain_link": ["res://assets/pixel/obstacles/chain_link.png", 1, 6, 6, 100],
	"crusher_face_plate": ["res://assets/pixel/obstacles/crusher_face_plate.png", 1, 28, 4, 100],
	"crusher_spikes_down": ["res://assets/pixel/obstacles/crusher_spikes_down.png", 1, 24, 8, 100],
	"crusher_spikes_up": ["res://assets/pixel/obstacles/crusher_spikes_up.png", 1, 24, 8, 100],
	"crusher_tile": ["res://assets/pixel/obstacles/crusher_tile.png", 1, 24, 16, 100],
	"pillar_slider_spikes_down": ["res://assets/pixel/obstacles/pillar_slider_spikes_down.png", 1, 26, 8, 100],
	"pillar_slider_spikes_up": ["res://assets/pixel/obstacles/pillar_slider_spikes_up.png", 1, 26, 8, 100],
	"pillar_slider_tile": ["res://assets/pixel/obstacles/pillar_slider_tile.png", 1, 26, 16, 100],
	"pillar_spikes_down": ["res://assets/pixel/obstacles/pillar_spikes_down.png", 1, 26, 8, 100],
	"pillar_spikes_up": ["res://assets/pixel/obstacles/pillar_spikes_up.png", 1, 26, 8, 100],
	"pillar_tile": ["res://assets/pixel/obstacles/pillar_tile.png", 1, 26, 16, 100],
	"saw_blade": ["res://assets/pixel/obstacles/saw_blade.png", 2, 32, 32, 100],
	"saw_hub": ["res://assets/pixel/obstacles/saw_hub.png", 1, 10, 10, 100],
	"stomper_face_plate": ["res://assets/pixel/obstacles/stomper_face_plate.png", 1, 34, 4, 100],
	"stomper_spikes_down": ["res://assets/pixel/obstacles/stomper_spikes_down.png", 1, 30, 8, 100],
	"stomper_spikes_up": ["res://assets/pixel/obstacles/stomper_spikes_up.png", 1, 30, 8, 100],
	"stomper_tile": ["res://assets/pixel/obstacles/stomper_tile.png", 1, 30, 16, 100],
	"tunnel_wall_tile": ["res://assets/pixel/obstacles/tunnel_wall_tile.png", 1, 16, 16, 100],
	"zapper_beam_off": ["res://assets/pixel/obstacles/zapper_beam_off.png", 2, 8, 8, 120],
	"zapper_beam_on": ["res://assets/pixel/obstacles/zapper_beam_on.png", 2, 8, 8, 100],
	"zapper_node": ["res://assets/pixel/obstacles/zapper_node.png", 2, 12, 12, 100],
	"bouncer_shot": ["res://assets/pixel/items/bouncer_shot.png", 2, 8, 8, 100],
	"chest": ["res://assets/pixel/items/chest.png", 2, 20, 16, 250],
	"feather_icon": ["res://assets/pixel/items/feather_icon.png", 1, 9, 9, 100],
	"gate_strip_cyan": ["res://assets/pixel/items/gate_strip_cyan.png", 1, 8, 16, 100],
	"gate_strip_gold": ["res://assets/pixel/items/gate_strip_gold.png", 1, 8, 16, 100],
	"gate_strip_pink": ["res://assets/pixel/items/gate_strip_pink.png", 1, 8, 16, 100],
	"gate_strip_white": ["res://assets/pixel/items/gate_strip_white.png", 1, 8, 16, 100],
	"heart_empty": ["res://assets/pixel/items/heart_empty.png", 1, 9, 8, 100],
	"heart_full": ["res://assets/pixel/items/heart_full.png", 1, 9, 8, 100],
	"heart_half": ["res://assets/pixel/items/heart_half.png", 1, 9, 8, 100],
	"homer_ring": ["res://assets/pixel/items/homer_ring.png", 4, 48, 48, 100],
	"nuke": ["res://assets/pixel/items/nuke.png", 2, 16, 16, 150],
	"grit_ember_fly": ["res://assets/pixel/skins/grit_ember_fly_sheet.png", 4, 32, 32, 90],
	"grit_ember_idle": ["res://assets/pixel/skins/grit_ember_idle.png", 1, 32, 32, 100],
	"grit_void_fly": ["res://assets/pixel/skins/grit_void_fly_sheet.png", 4, 32, 32, 90],
	"grit_void_idle": ["res://assets/pixel/skins/grit_void_idle.png", 1, 32, 32, 100],
	"boomer_army_fly": ["res://assets/pixel/skins/boomer_army_fly_sheet.png", 4, 32, 32, 90],
	"boomer_army_idle": ["res://assets/pixel/skins/boomer_army_idle.png", 1, 32, 32, 100],
	"boomer_gold_fly": ["res://assets/pixel/skins/boomer_gold_fly_sheet.png", 4, 32, 32, 90],
	"boomer_gold_idle": ["res://assets/pixel/skins/boomer_gold_idle.png", 1, 32, 32, 100],
	"zip_neon_fly": ["res://assets/pixel/skins/zip_neon_fly_sheet.png", 4, 32, 32, 90],
	"zip_neon_idle": ["res://assets/pixel/skins/zip_neon_idle.png", 1, 32, 32, 100],
	"zip_ghost_fly": ["res://assets/pixel/skins/zip_ghost_fly_sheet.png", 4, 32, 32, 90],
	"zip_ghost_idle": ["res://assets/pixel/skins/zip_ghost_idle.png", 1, 32, 32, 100],
	"bg_stage1_far": ["res://assets/pixel/bg/bg_stage1_far.png", 1, 240, 428, 100],
	"bg_stage1_mid": ["res://assets/pixel/bg/bg_stage1_mid.png", 1, 240, 428, 100],
	"bg_stage1_near": ["res://assets/pixel/bg/bg_stage1_near.png", 1, 240, 428, 100],
	"bg_factory_far": ["res://assets/pixel/tutorial/bg_factory_far.png", 1, 240, 428, 100],
	"bg_factory_mid": ["res://assets/pixel/tutorial/bg_factory_mid.png", 1, 240, 428, 100],
	"bg_factory_near": ["res://assets/pixel/tutorial/bg_factory_near.png", 1, 240, 428, 100],
	"conveyor_tile": ["res://assets/pixel/tutorial/conveyor_tile.png", 4, 16, 28, 80],
	"hoop_passed": ["res://assets/pixel/tutorial/hoop_passed.png", 2, 48, 48, 160],
	"hoop_unpassed": ["res://assets/pixel/tutorial/hoop_unpassed.png", 2, 48, 48, 160],
	"panel_9slice": ["res://assets/pixel/tutorial/panel_9slice.png", 1, 24, 24, 100],
	"bg_aero_far": ["res://assets/pixel/maps/bg_aero_far.png", 1, 240, 428, 100],
	"bg_aero_mid": ["res://assets/pixel/maps/bg_aero_mid.png", 1, 240, 428, 100],
	"bg_aero_near": ["res://assets/pixel/maps/bg_aero_near.png", 1, 240, 428, 100],
	"bg_castle_far": ["res://assets/pixel/maps/bg_castle_far.png", 1, 240, 428, 100],
	"bg_castle_mid": ["res://assets/pixel/maps/bg_castle_mid.png", 1, 240, 428, 100],
	"bg_castle_near": ["res://assets/pixel/maps/bg_castle_near.png", 1, 240, 428, 100],
	"bg_heaven_far": ["res://assets/pixel/maps/bg_heaven_far.png", 1, 240, 428, 100],
	"bg_heaven_mid": ["res://assets/pixel/maps/bg_heaven_mid.png", 1, 240, 428, 100],
	"bg_heaven_near": ["res://assets/pixel/maps/bg_heaven_near.png", 1, 240, 428, 100],
	"globule_attack": ["res://assets/pixel/bosses/globule_attack.png", 2, 64, 64, 130],
	"globule_enraged_attack": ["res://assets/pixel/bosses/globule_enraged_attack.png", 2, 64, 64, 130],
	"globule_enraged_idle": ["res://assets/pixel/bosses/globule_enraged_idle.png", 2, 64, 64, 220],
	"globule_idle": ["res://assets/pixel/bosses/globule_idle.png", 2, 64, 64, 220],
	"globule_split": ["res://assets/pixel/bosses/globule_split.png", 2, 32, 32, 200],
	"globule_split_enraged": ["res://assets/pixel/bosses/globule_split_enraged.png", 2, 32, 32, 200],
	"hollow_king_attack": ["res://assets/pixel/bosses/hollow_king_attack.png", 2, 96, 96, 130],
	"hollow_king_enraged_attack": ["res://assets/pixel/bosses/hollow_king_enraged_attack.png", 2, 96, 96, 130],
	"hollow_king_enraged_idle": ["res://assets/pixel/bosses/hollow_king_enraged_idle.png", 2, 96, 96, 220],
	"hollow_king_idle": ["res://assets/pixel/bosses/hollow_king_idle.png", 2, 96, 96, 220],
	"tidecaller_attack": ["res://assets/pixel/bosses/tidecaller_attack.png", 2, 96, 96, 130],
	"tidecaller_enraged_attack": ["res://assets/pixel/bosses/tidecaller_enraged_attack.png", 2, 96, 96, 130],
	"tidecaller_enraged_idle": ["res://assets/pixel/bosses/tidecaller_enraged_idle.png", 2, 96, 96, 220],
	"tidecaller_enraged_leap": ["res://assets/pixel/bosses/tidecaller_enraged_leap.png", 1, 96, 96, 100],
	"tidecaller_idle": ["res://assets/pixel/bosses/tidecaller_idle.png", 2, 96, 96, 220],
	"tidecaller_leap": ["res://assets/pixel/bosses/tidecaller_leap.png", 1, 96, 96, 100],
	"archangel_attack": ["res://assets/pixel/bosses/archangel_attack.png", 2, 96, 96, 130],
	"archangel_enraged_attack": ["res://assets/pixel/bosses/archangel_enraged_attack.png", 2, 96, 96, 130],
	"archangel_enraged_idle": ["res://assets/pixel/bosses/archangel_enraged_idle.png", 2, 96, 96, 220],
	"archangel_idle": ["res://assets/pixel/bosses/archangel_idle.png", 2, 96, 96, 220],
	"coffin_tile": ["res://assets/pixel/bosses/coffin_tile.png", 1, 24, 16, 100],
	"countess_attack": ["res://assets/pixel/bosses/countess_attack.png", 2, 64, 64, 130],
	"countess_enraged_attack": ["res://assets/pixel/bosses/countess_enraged_attack.png", 2, 64, 64, 130],
	"countess_enraged_idle": ["res://assets/pixel/bosses/countess_enraged_idle.png", 2, 64, 64, 220],
	"countess_idle": ["res://assets/pixel/bosses/countess_idle.png", 2, 64, 64, 220],
	"cross_laser": ["res://assets/pixel/bosses/cross_laser.png", 2, 8, 8, 100],
	"feather_spear": ["res://assets/pixel/bosses/feather_spear.png", 2, 16, 6, 100],
	"halo_ring": ["res://assets/pixel/bosses/halo_ring.png", 4, 48, 48, 100],
	"pale_lord_attack": ["res://assets/pixel/bosses/pale_lord_attack.png", 2, 96, 96, 130],
	"pale_lord_enraged_attack": ["res://assets/pixel/bosses/pale_lord_enraged_attack.png", 2, 96, 96, 130],
	"pale_lord_enraged_idle": ["res://assets/pixel/bosses/pale_lord_enraged_idle.png", 2, 96, 96, 220],
	"pale_lord_idle": ["res://assets/pixel/bosses/pale_lord_idle.png", 2, 96, 96, 220],
	"seraph_attack": ["res://assets/pixel/bosses/seraph_attack.png", 2, 64, 64, 130],
	"seraph_enraged_attack": ["res://assets/pixel/bosses/seraph_enraged_attack.png", 2, 64, 64, 130],
	"seraph_enraged_idle": ["res://assets/pixel/bosses/seraph_enraged_idle.png", 2, 64, 64, 220],
	"seraph_idle": ["res://assets/pixel/bosses/seraph_idle.png", 2, 64, 64, 220],
	"teleport_mist": ["res://assets/pixel/bosses/teleport_mist.png", 4, 48, 48, 100],
	"aero_normie_elite_fly": ["res://assets/pixel/enemies/aero_normie_elite_fly.png", 4, 24, 24, 110],
	"aero_normie_fly": ["res://assets/pixel/enemies/aero_normie_fly.png", 4, 24, 24, 110],
	"aero_shooter_elite_fly": ["res://assets/pixel/enemies/aero_shooter_elite_fly.png", 4, 24, 24, 110],
	"aero_shooter_fly": ["res://assets/pixel/enemies/aero_shooter_fly.png", 4, 24, 24, 110],
	"aero_sniper_elite_fly": ["res://assets/pixel/enemies/aero_sniper_elite_fly.png", 4, 24, 24, 110],
	"aero_sniper_fly": ["res://assets/pixel/enemies/aero_sniper_fly.png", 4, 24, 24, 110],
	"aero_spinner_elite_fly": ["res://assets/pixel/enemies/aero_spinner_elite_fly.png", 3, 28, 28, 100],
	"aero_spinner_fly": ["res://assets/pixel/enemies/aero_spinner_fly.png", 3, 28, 28, 100],
	"aero_splitter_elite_fly": ["res://assets/pixel/enemies/aero_splitter_elite_fly.png", 4, 28, 28, 110],
	"aero_splitter_fly": ["res://assets/pixel/enemies/aero_splitter_fly.png", 4, 28, 28, 110],
	"aero_tank_elite_fly": ["res://assets/pixel/enemies/aero_tank_elite_fly.png", 4, 32, 32, 110],
	"aero_tank_fly": ["res://assets/pixel/enemies/aero_tank_fly.png", 4, 32, 32, 110],
	"aero_warden_elite_fly": ["res://assets/pixel/enemies/aero_warden_elite_fly.png", 4, 32, 32, 110],
	"aero_warden_fly": ["res://assets/pixel/enemies/aero_warden_fly.png", 4, 32, 32, 110],
	"castle_normie_elite_fly": ["res://assets/pixel/enemies/castle_normie_elite_fly.png", 4, 24, 24, 110],
	"castle_normie_fly": ["res://assets/pixel/enemies/castle_normie_fly.png", 4, 24, 24, 110],
	"castle_shooter_elite_fly": ["res://assets/pixel/enemies/castle_shooter_elite_fly.png", 4, 24, 24, 110],
	"castle_shooter_fly": ["res://assets/pixel/enemies/castle_shooter_fly.png", 4, 24, 24, 110],
	"castle_sniper_elite_fly": ["res://assets/pixel/enemies/castle_sniper_elite_fly.png", 4, 24, 24, 110],
	"castle_sniper_fly": ["res://assets/pixel/enemies/castle_sniper_fly.png", 4, 24, 24, 110],
	"castle_spinner_elite_fly": ["res://assets/pixel/enemies/castle_spinner_elite_fly.png", 3, 28, 28, 100],
	"castle_spinner_fly": ["res://assets/pixel/enemies/castle_spinner_fly.png", 3, 28, 28, 100],
	"castle_splitter_elite_fly": ["res://assets/pixel/enemies/castle_splitter_elite_fly.png", 4, 28, 28, 110],
	"castle_splitter_fly": ["res://assets/pixel/enemies/castle_splitter_fly.png", 4, 28, 28, 110],
	"castle_tank_elite_fly": ["res://assets/pixel/enemies/castle_tank_elite_fly.png", 4, 32, 32, 110],
	"castle_tank_fly": ["res://assets/pixel/enemies/castle_tank_fly.png", 4, 32, 32, 110],
	"castle_warden_elite_fly": ["res://assets/pixel/enemies/castle_warden_elite_fly.png", 4, 32, 32, 110],
	"castle_warden_fly": ["res://assets/pixel/enemies/castle_warden_fly.png", 4, 32, 32, 110],
	"heaven_normie_elite_fly": ["res://assets/pixel/enemies/heaven_normie_elite_fly.png", 4, 24, 24, 110],
	"heaven_normie_fly": ["res://assets/pixel/enemies/heaven_normie_fly.png", 4, 24, 24, 110],
	"heaven_shooter_elite_fly": ["res://assets/pixel/enemies/heaven_shooter_elite_fly.png", 4, 24, 24, 110],
	"heaven_shooter_fly": ["res://assets/pixel/enemies/heaven_shooter_fly.png", 4, 24, 24, 110],
	"heaven_sniper_elite_fly": ["res://assets/pixel/enemies/heaven_sniper_elite_fly.png", 4, 24, 24, 110],
	"heaven_sniper_fly": ["res://assets/pixel/enemies/heaven_sniper_fly.png", 4, 24, 24, 110],
	"heaven_spinner_elite_fly": ["res://assets/pixel/enemies/heaven_spinner_elite_fly.png", 3, 28, 28, 100],
	"heaven_spinner_fly": ["res://assets/pixel/enemies/heaven_spinner_fly.png", 3, 28, 28, 100],
	"heaven_splitter_elite_fly": ["res://assets/pixel/enemies/heaven_splitter_elite_fly.png", 4, 28, 28, 110],
	"heaven_splitter_fly": ["res://assets/pixel/enemies/heaven_splitter_fly.png", 4, 28, 28, 110],
	"heaven_tank_elite_fly": ["res://assets/pixel/enemies/heaven_tank_elite_fly.png", 4, 32, 32, 110],
	"heaven_tank_fly": ["res://assets/pixel/enemies/heaven_tank_fly.png", 4, 32, 32, 110],
	"heaven_warden_elite_fly": ["res://assets/pixel/enemies/heaven_warden_elite_fly.png", 4, 32, 32, 110],
	"heaven_warden_fly": ["res://assets/pixel/enemies/heaven_warden_fly.png", 4, 32, 32, 110],
	"gear_beam": ["res://assets/pixel/gear/gear_beam.png", 2, 32, 32, 160],
	"gear_bouncer": ["res://assets/pixel/gear/gear_bouncer.png", 2, 32, 32, 160],
	"gear_lightning": ["res://assets/pixel/gear/gear_lightning.png", 2, 32, 32, 160],
	"gear_mines": ["res://assets/pixel/gear/gear_mines.png", 2, 32, 32, 160],
	"gear_ring": ["res://assets/pixel/gear/gear_ring.png", 2, 32, 32, 160],
	"gear_rockets": ["res://assets/pixel/gear/gear_rockets.png", 2, 32, 32, 160],
	"gear_screech": ["res://assets/pixel/gear/gear_screech.png", 2, 32, 32, 160],
	"gear_shield": ["res://assets/pixel/gear/gear_shield.png", 2, 32, 32, 160],
	"gear_well": ["res://assets/pixel/gear/gear_well.png", 2, 32, 32, 160],
	"zip_idle": ["res://assets/pixel/birds/zip_idle.png", 1, 32, 32, 100],
}

var _tex := {}
var _icons := {}


## Rustic pixel font for every label and drawn string (OFL, see assets/fonts/LICENSE.txt).
const FONT_PATH := "res://assets/fonts/Jersey10-Regular.ttf"
const TITLE_FONT_PATH := "res://assets/fonts/Jacquard12-Regular.ttf"
var title_font: Font


func _ready() -> void:
	for k in SHEETS:
		_tex[k] = load(SHEETS[k][0])
	var f: FontFile = load(FONT_PATH)
	f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	f.hinting = TextServer.HINTING_NONE
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	ThemeDB.fallback_font = f
	var tf: FontFile = load(TITLE_FONT_PATH)
	tf.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	tf.hinting = TextServer.HINTING_NONE
	title_font = tf


func frames(name: String) -> int:
	return int(SHEETS[name][1])


## Length of one play-through of the animation, in seconds.
func length(name: String) -> float:
	return SHEETS[name][1] * SHEETS[name][4] / 1000.0


## Frame index for a looping animation at time t (seconds).
func loop_frame(name: String, t: float) -> int:
	var s: Array = SHEETS[name]
	return int(t * 1000.0 / s[4]) % int(s[1])


## Draws one frame centred on pos (or on `anchor`, in sprite pixels, when given).
## rot and flip need a transform, so plain upright sprites stay cheap and batch.
func draw(ci: CanvasItem, name: String, pos: Vector2, frame := 0, scale := SCALE, rot := 0.0, mod := Color.WHITE, flip := false, anchor := Vector2(-1, -1)) -> void:
	var s: Array = SHEETS[name]
	var w: float = s[2]
	var h: float = s[3]
	var src := Rect2(w * (frame % int(s[1])), 0, w, h)
	var a := anchor if anchor.x >= 0.0 else Vector2(w, h) / 2.0
	if rot == 0.0 and not flip:
		ci.draw_texture_rect_region(_tex[name], Rect2(pos - a * scale, Vector2(w, h) * scale), src, mod)
		return
	ci.draw_set_transform(pos, rot, Vector2(-scale if flip else scale, scale))
	ci.draw_texture_rect_region(_tex[name], Rect2(-a, Vector2(w, h)), src, mod)
	ci.draw_set_transform(Vector2.ZERO)


## Tiles a 1-frame-high strip down a rect (pillars, walls). Width is stretched to fit the rect.
func tile_v(ci: CanvasItem, name: String, r: Rect2, frame := 0, mod := Color.WHITE, scale := SCALE) -> void:
	var s: Array = SHEETS[name]
	var w: float = s[2]
	var h: float = s[3]
	var th := h * scale
	var y := r.position.y
	while y < r.end.y - 0.01:
		var part := minf(th, r.end.y - y)
		ci.draw_texture_rect_region(_tex[name], Rect2(r.position.x, y, r.size.x, part), Rect2(w * frame, 0, w, h * part / th), mod)
		y += th


## Tiles a strip along a line from a to b (beams), rotated to match.
func tile_line(ci: CanvasItem, name: String, a: Vector2, b: Vector2, frame := 0, mod := Color.WHITE, scale := SCALE) -> void:
	var s: Array = SHEETS[name]
	var w: float = s[2]
	var h: float = s[3]
	var len := a.distance_to(b)
	ci.draw_set_transform(a, (b - a).angle(), Vector2.ONE)
	var x := 0.0
	var tw := w * scale
	while x < len - 0.01:
		var part := minf(tw, len - x)
		ci.draw_texture_rect_region(_tex[name], Rect2(x, -h * scale / 2.0, part, h * scale), Rect2(w * frame, 0, w * part / tw, h), mod)
		x += tw
	ci.draw_set_transform(Vector2.ZERO)


## Jersey 10 runs small: scale a font size written for the old font and snap it
## to a multiple of 10 so the pixels stay crisp.
static func fs(n: float) -> int:
	return maxi(20, int(round(n * 1.45 / 10.0)) * 10)


## Draws a 9-slice panel (corner size in sprite pixels) stretched over rect.
func nine(ci: CanvasItem, name: String, r: Rect2, corner := 8.0, scale := SCALE, mod := Color.WHITE) -> void:
	var s: Array = SHEETS[name]
	var w: float = s[2]
	var h: float = s[3]
	var c := corner * scale
	var xs := [r.position.x, r.position.x + c, r.end.x - c, r.end.x]
	var ys := [r.position.y, r.position.y + c, r.end.y - c, r.end.y]
	var us := [0.0, corner, w - corner, w]
	var vs := [0.0, corner, h - corner, h]
	for i in 3:
		for j in 3:
			ci.draw_texture_rect_region(_tex[name], Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j]), Rect2(us[i], vs[j], us[i + 1] - us[i], vs[j + 1] - vs[j]), mod)


## Power-up icon (16x16 on a dark tile; evolutions have a gold rim).
func icon_path(id: String) -> String:
	return "res://assets/pixel/icons/icon_%s.png" % id


func icon_tex(id: String) -> Texture2D:
	if not _icons.has(id):
		_icons[id] = load(icon_path(id)) if ResourceLoader.exists(icon_path(id)) else null
	return _icons[id]


func icon(ci: CanvasItem, id: String, pos: Vector2, scale := SCALE, mod := Color.WHITE) -> void:
	var t := icon_tex(id)
	if t:
		ci.draw_texture_rect(t, Rect2(pos - Vector2(8, 8) * scale, Vector2(16, 16) * scale), false, mod)


## BBCode for an inline icon in a RichTextLabel.
func icon_bb(id: String, size := 40, dim := false) -> String:
	if not ResourceLoader.exists(icon_path(id)):
		return ""
	return "[img=%dx%d%s]%s[/img]" % [size, size, " color=#ffffff60" if dim else "", icon_path(id)]
