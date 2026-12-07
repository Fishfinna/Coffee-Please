extends Node2D

signal finished(result: Dictionary)

@onready var arrow: Sprite2D = $UpArrow
@onready var good: AudioStreamPlayer = $Good
@onready var bad: AudioStreamPlayer = $Bad

const ARROW_RANGE = 31.0
const SWING_SPEED = 5.0
const INPUT_GRACE := 0.25

var time = 0.0
var done := false
var age := 0.0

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

func _process(delta: float) -> void:
	if done:
		return
	age += delta
	move_arrow(delta)
	if age >= INPUT_GRACE and Input.is_action_just_pressed("interact"):
		results()

func results():
	done = true
	set_process(false)

	var distance = snapped(abs(arrow.position.x), 0.1)
	var zone = "green"
	for zone_name in slider_zones:
		if distance >= slider_zones[zone_name]:
			zone = zone_name

	finished.emit({"zone": zone, "success": zone == "green", "distance": distance})

	hide()
	var sound = good if zone == "green" else bad
	if sound.stream:
		sound.play()
		await get_tree().create_timer(sound.stream.get_length() + 0.1).timeout
	queue_free()
