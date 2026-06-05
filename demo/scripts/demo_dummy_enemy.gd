extends CharacterBody2D
class_name DemoDummyEnemy

signal hp_changed(current_hp: float)
signal defeated

@export var max_health: float = 120.0
@export var move_speed: float = 10.0
@export var follow_target_path: NodePath

var health: float = 0.0
var follow_target: Node2D = null

@onready var hurtbox: Area2D = $Hurtbox
@onready var label: Label = $Label

func _ready() -> void:
	add_to_group("damageable")
	health = max_health
	if follow_target_path != NodePath():
		follow_target = get_node_or_null(follow_target_path) as Node2D
	_refresh_label()

func _physics_process(_delta: float) -> void:
	if follow_target != null and health > 0.0:
		velocity = (follow_target.global_position - global_position).normalized() * move_speed
		move_and_slide()
	else:
		velocity = Vector2.ZERO

func take_damage(amount: float, _source: Node = null) -> void:
	if health <= 0.0:
		return
	health = maxf(0.0, health - amount)
	hp_changed.emit(health)
	_refresh_label()
	if health <= 0.0:
		defeated.emit()
		label.text = "Dummy KO"
		collision_layer = 0
		collision_mask = 0

func revive() -> void:
	health = max_health
	collision_layer = 2
	collision_mask = 1
	_refresh_label()

func _refresh_label() -> void:
	label.text = "Dummy HP: %.0f" % health
