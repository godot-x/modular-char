extends CharacterBody2D

signal hp_changed(current_hp: float)
signal died
signal revived

@export var walk_speed: float = 115.0
@export var run_speed: float = 205.0
@export var max_health: float = 100.0

var health: float = 100.0
var is_dead: bool = false
var is_blocking: bool = false

@onready var puppet: ModularChar = $ModularChar

func _ready() -> void:
	health = max_health
	ModularCharDefaultAnimations.register_defaults(puppet)
	puppet.attack_finished.connect(_on_attack_finished)
	puppet.animation_finished.connect(_on_animation_finished)
	puppet.play_animation("idle")

func _physics_process(_delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var move_input: Vector2 = Input.get_vector(
		"demo_move_left", "demo_move_right", "demo_move_up", "demo_move_down"
	)
	var is_running: bool = _action_pressed("demo_run")
	velocity = move_input * (run_speed if is_running else walk_speed)
	if is_blocking or puppet.is_attacking() or _is_action_anim_playing():
		velocity *= 0.28
	move_and_slide()
	# update facing
	if move_input.x != 0.0:
		puppet.set_facing(sign(move_input.x))
	# update animation based on movement
	if not _is_action_anim_playing() and not is_blocking:
		if move_input.length() > 0.05:
			var anim: String = "run" if is_running else "walk"
			if puppet.get_current_animation() != anim:
				puppet.play_animation(anim, -1.0, 0.1)
		else:
			if puppet.get_current_animation() != "idle":
				puppet.play_animation("idle", -1.0, 0.15)
	# attack
	if _action_just_pressed("demo_attack"):
		do_attack()
	# block
	if _action_pressed("demo_block"):
		start_block()
	elif is_blocking:
		stop_block()
	# jump
	if _action_just_pressed("demo_jump"):
		jump()
	# aim toward mouse for ranged weapons
	if puppet.weapon != null and _action_pressed("demo_attack"):
		var to_mouse: Vector2 = get_global_mouse_position() - global_position
		if to_mouse.length() > 0.001:
			puppet.set_weapon_aim_override(true, to_mouse.angle())
			puppet.set_facing(sign(to_mouse.x))
	else:
		puppet.set_weapon_aim_override(false, 0.0)


func do_attack() -> void:
	if is_dead or puppet.is_attacking():
		return
	if is_blocking:
		stop_block()
	puppet.attack()

func jump() -> void:
	if is_dead or puppet.get_current_animation() == "jump":
		return
	puppet.play_animation("jump", -1.0, 0.05)

func start_block() -> void:
	if is_dead or is_blocking:
		return
	is_blocking = true
	puppet.set_blocking(true)

func stop_block() -> void:
	if not is_blocking:
		return
	is_blocking = false
	puppet.set_blocking(false)

func take_damage(amount: float, _source: Node = null) -> void:
	if is_dead:
		return
	if is_blocking:
		puppet.play_animation("hit", 0.08, 0.02)
		return
	health = maxf(0.0, health - amount)
	hp_changed.emit(health)
	puppet.play_animation("hit", -1.0, 0.02)
	if health <= 0.0:
		kill()

func fake_hit() -> void:
	if is_dead:
		return
	puppet.play_animation("hit", -1.0, 0.02)

func kill() -> void:
	if is_dead:
		return
	is_dead = true
	is_blocking = false
	velocity = Vector2.ZERO
	puppet.play_animation("death", -1.0, 0.05)
	died.emit()

func revive() -> void:
	if not is_dead:
		return
	is_dead = false
	health = max_health
	hp_changed.emit(health)
	puppet.set_shadow_distance(100.0)
	puppet.play_animation("idle", -1.0, 0.1)
	revived.emit()

func _on_attack_finished() -> void:
	if not is_dead:
		puppet.play_animation("idle", -1.0, 0.1)

func _on_animation_finished(anim_name: String) -> void:
	if anim_name == "hit" or anim_name == "jump":
		if not is_dead:
			puppet.play_animation("idle", -1.0, 0.1)

func _is_action_anim_playing() -> bool:
	var current: String = puppet.get_current_animation()
	return current == "hit" or current == "death" or current == "jump"

func _action_pressed(action_name: String) -> bool:
	if not InputMap.has_action(action_name):
		return false
	return Input.is_action_pressed(action_name)

func _action_just_pressed(action_name: String) -> bool:
	if not InputMap.has_action(action_name):
		return false
	return Input.is_action_just_pressed(action_name)
