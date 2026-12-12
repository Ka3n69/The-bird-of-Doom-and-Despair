extends Node
## Global signal hub. Gameplay code emits here; UI and systems listen.

signal enemy_killed(enemy: Node2D, source: String)
signal hearts_changed
signal xp_changed
signal level_up_ready
signal wave_started(stage: int, wave: int)
signal wave_cleared(stage: int, wave: int)
signal stage_cleared(stage: int)
signal run_over
## Fires on every beat of the music (index counts up from the start of the track).
signal beat(index: int)

signal second_wind
## An item reached max level (mastery bonus applied).
signal item_maxed(u: Resource)
