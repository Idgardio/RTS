extends CharacterBody2D

@export var hp = 100
@export var attack_damage = 10
@export var attack_speed = 0.1
@export var speed = 5000
var acceleration = 0.5

var target = Vector2.ZERO
var slide_count
const move_treshold = 1.0
var last_position = Vector2.ZERO
var last_distance_to_target = Vector2.ZERO
var current_distance_to_target = Vector2.ZERO
@onready var move_timer = $MoveTimer

var sprite : Sprite2D

@onready var agent : NavigationAgent2D = $NavigationAgent2D

func _ready() -> void:
	target = global_position
	agent.set_velocity_forced(Vector2.ZERO)
	agent.velocity_computed.connect(Callable(_on_velocity_computed))

var selected = false
var target_max = 1
var attack_target : CharacterBody2D


# Move orders come from Selection.gd, which spreads a group into a formation.
func move_to(tar):
	target = tar
	# Request a path only when the order changes. Setting target_position
	# every frame made Godot compute a new path every frame.
	agent.target_position = target

func _physics_process(delta):
	if agent.is_navigation_finished():
		return
	var direction = global_position.direction_to(agent.get_next_path_position())
	var desired_velocity = direction * speed * delta
	if agent.avoidance_enabled:
		agent.set_velocity(desired_velocity)
	else:
		# velocity_computed only fires with avoidance on; move directly otherwise.
		_on_velocity_computed(desired_velocity)
	if get_slide_collision_count() and move_timer.is_stopped():
		move_timer.start()
		last_distance_to_target = last_position.distance_to(target)

func _on_velocity_computed(safe_velocity : Vector2):
	velocity = lerp(safe_velocity, safe_velocity, acceleration)
	move_and_slide()

func select(select_set):
	selected = select_set
	$Selected.visible = select_set

