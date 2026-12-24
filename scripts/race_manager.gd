extends Node
## Course : fait apparaître les coureurs simulés, gère le départ (compte à rebours).

const PlayerScene := preload("res://scenes/player.tscn")
const NAMES := ["Rouge", "Violet", "Orange", "Bleu", "Jaune", "Vert", "Cyan", "Blanc"]
const COLORS := [
	Color(0.85, 0.15, 0.2), Color(0.65, 0.3, 0.9), Color(1.0, 0.55, 0.1), Color(0.2, 0.45, 1.0),
	Color(0.95, 0.85, 0.15), Color(0.2, 0.75, 0.3), Color(0.15, 0.85, 0.9), Color(0.92, 0.92, 0.95),
]

@export var ai_count := 7

var countdown := 3.6
var started := false
var _go_t := 0.0


func _ready() -> void:
	add_to_group("race")
	_setup.call_deferred()


func _setup() -> void:
	var human := get_tree().get_first_node_in_group("local_player")
	if human == null:
		return
	human.racer_name = "Vous"
	human.racer_color = COLORS[0]
	human.frozen = true
	for i in clampi(ai_count, 0, NAMES.size() - 1):
		var p: CharacterBody2D = PlayerScene.instantiate()
		p.is_ai = true
		p.racer_name = NAMES[i + 1]
		p.racer_color = COLORS[i + 1]
		p.ai_skill = randf_range(0.6, 0.95)
		p.frozen = true
		p.position = human.position + Vector2(-26.0 * (i + 1), 0.0)
		p.get_node("Body").jacket = COLORS[i + 1]
		get_parent().add_child(p)
	# Les coureurs ne se bloquent pas entre eux.
	var racers := get_tree().get_nodes_in_group("racer")
	for a: CharacterBody2D in racers:
		for b: CharacterBody2D in racers:
			if a != b:
				a.add_collision_exception_with(b)


func _process(delta: float) -> void:
	if started:
		_go_t += delta
		return
	countdown -= delta
	if countdown <= 0.0:
		started = true
		for r: CharacterBody2D in get_tree().get_nodes_in_group("racer"):
			r.frozen = false


## Texte du compte à rebours (vide hors départ).
func start_text() -> String:
	if not started:
		return str(int(ceil(countdown - 0.6))) if countdown > 0.6 else "PRÊT"
	return "GO !" if _go_t < 0.7 else ""
