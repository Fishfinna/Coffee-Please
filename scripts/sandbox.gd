extends Node2D

@onready var arrow: Sprite2D = $UpArrow
@onready var good: AudioStreamPlayer = $Good
@onready var bad: AudioStreamPlayer = $Bad

const ARROW_RANGE = 31.0
const SWING_SPEED = 4.0
var time = 0.0

const slider_zones = {
	"green": 0,
	"yellow": 8,
	"orange": 20,
	"red": 30,
}

func _ready():
	arrow.position.x = 0

func move_arrow(delta: float):
	time += delta * SWING_SPEED
	arrow.position.x = sin(time) * ARROW_RANGE

func results():
	var distance = snapped(abs(arrow.position.x), 0.1)
	
	var zone = "green"
	for zone_name in slider_zones:
		if distance >= slider_zones[zone_name]:
			zone = zone_name

	var sound = good if zone == "green" else bad
	hide()
	sound.play()
	await sound.finished
	queue_free()
	


func _process(delta: float) -> void:
	move_arrow(delta)

	if Input.is_action_just_pressed("interact"):
		results()
