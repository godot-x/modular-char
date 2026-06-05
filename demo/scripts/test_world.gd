extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var enemy: DemoDummyEnemy = $Enemy

func _ready() -> void:
	enemy.follow_target = player
