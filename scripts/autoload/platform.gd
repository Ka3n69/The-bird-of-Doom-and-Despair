extends Node
## The only code that talks to the hosting site (itch.io, CrazyGames).
## Game code calls gameplay_start/stop and never touches an SDK directly.

enum Target { NONE, ITCH, CRAZYGAMES }

var target: Target = Target.NONE


func _ready() -> void:
	if OS.has_feature("web"):
		var host := str(JavaScriptBridge.eval("window.location.hostname", true))
		if host.contains("crazygames"):
			target = Target.CRAZYGAMES
		elif host.contains("itch"):
			target = Target.ITCH


func gameplay_start() -> void:
	if target == Target.CRAZYGAMES:
		JavaScriptBridge.eval("window.CrazyGames && window.CrazyGames.SDK && window.CrazyGames.SDK.game.gameplayStart()", true)


## Hook for an online daily leaderboard (CrazyGames leaderboards) once the game is on a portal.
func submit_daily_score(_score: int) -> void:
	pass


func gameplay_stop() -> void:
	if target == Target.CRAZYGAMES:
		JavaScriptBridge.eval("window.CrazyGames && window.CrazyGames.SDK && window.CrazyGames.SDK.game.gameplayStop()", true)
