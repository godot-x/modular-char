extends CanvasLayer

@export var player_path: NodePath
@export var enemy_path: NodePath

var player: Node = null
var puppet: ModularChar = null
var enemy: DemoDummyEnemy = null
var skin_paths: PackedStringArray = PackedStringArray()
var current_skin_index: int = 0

const BODY_SCALE: Vector2 = Vector2(0.58, 0.58)
const HEAD_SCALE: Vector2 = Vector2(0.48, 0.48)
const MOUTH_SCALE: Vector2 = Vector2(0.48, 0.48)
const LEG_SCALE: Vector2 = Vector2(0.5, 0.5)
const CAPE_SCALE: Vector2 = Vector2(0.48, 0.48)
const SHIELD_SCALE: Vector2 = Vector2(0.42, 0.42)
const SHADOW_SCALE: Vector2 = Vector2(0.42, 0.42)

@onready var status_label: Label = $Panel/Status
@onready var controls_label: Label = $Panel/ControlsLabel
@onready var skin_option: OptionButton = $Panel/SkinOption

func _ready() -> void:
	player = get_node_or_null(player_path)
	if player != null:
		puppet = player.get_node_or_null("ModularChar") as ModularChar
	enemy = get_node_or_null(enemy_path) as DemoDummyEnemy
	skin_paths = PackedStringArray([
		"res://demo/assets/character_2",
		"res://demo/assets/character_3",
		"res://demo/assets/character_4",
		"res://demo/assets/character_5",
		"res://demo/assets/character_6",
		"res://demo/assets/character_7",
		"res://demo/assets/character_8"
	])
	for path_value: String in skin_paths:
		skin_option.add_item(path_value.get_file())
	if puppet != null:
		_apply_skin(skin_paths[current_skin_index])
		_apply_weapon_type(ModularCharWeapon.AnimationType.SWORD)
	controls_label.text = "wasd move | shift run | space/lmb attack\nj jump | q block | h hit | k die | r revive"
	_refresh_status()

func _process(_delta: float) -> void:
	_refresh_status()

func _refresh_status() -> void:
	if puppet == null or player == null:
		return
	var weapon_name: String = "none"
	if puppet.weapon != null:
		weapon_name = ModularCharWeapon.AnimationType.keys()[puppet.weapon.animation_type].to_lower()
	var enemy_hp: float = enemy.health if enemy != null else 0.0
	status_label.text = "%s | %s | hp:%.0f | enemy:%.0f" % [
		skin_paths[current_skin_index].get_file(), weapon_name, player.health, enemy_hp
	]


# --- skin loading ---

func _apply_skin(folder: String) -> void:
	puppet.set_body(_make_part("%s/body.tscn" % folder, BODY_SCALE))
	puppet.set_head(_make_part("%s/head.tscn" % folder, HEAD_SCALE))
	puppet.set_mouth(_make_part("%s/mouth.tscn" % folder, MOUTH_SCALE))
	puppet.set_leg_front(_make_part("%s/leg_front.tscn" % folder, LEG_SCALE))
	puppet.set_leg_back(_make_part("%s/leg_back.tscn" % folder, LEG_SCALE))
	var cape: ModularCharBodyPart = _make_part("%s/cape.tscn" % folder, CAPE_SCALE)
	if cape != null:
		puppet.set_cape(cape)
	var shadow: ModularCharBodyPart = _make_part("res://demo/assets/shadow.tscn", SHADOW_SCALE)
	if shadow != null:
		puppet.set_shadow(shadow)


func _make_part(scene_path: String, part_scale: Vector2) -> ModularCharBodyPart:
	if not ResourceLoader.exists(scene_path):
		return null
	var part: ModularCharBodyPart = ModularCharBodyPart.new()
	part.scene = load(scene_path) as PackedScene
	part.scale = part_scale
	return part


func _make_weapon(scene_path: String, anim_type: ModularCharWeapon.AnimationType, weapon_offset: Vector2 = Vector2.ZERO) -> ModularCharWeapon:
	if not ResourceLoader.exists(scene_path):
		return null
	var w: ModularCharWeapon = ModularCharWeapon.new()
	w.scene = load(scene_path) as PackedScene
	w.animation_type = anim_type
	w.offset = weapon_offset
	return w


# --- weapon equip ---

func _apply_weapon_type(anim_type: ModularCharWeapon.AnimationType) -> void:
	var scene_map: Dictionary = {
		ModularCharWeapon.AnimationType.SWORD: "res://demo/assets/weapons/sword.tscn",
		ModularCharWeapon.AnimationType.SPEAR: "res://demo/assets/weapons/spear.tscn",
		ModularCharWeapon.AnimationType.GUN: "res://demo/assets/weapons/gun.tscn",
		ModularCharWeapon.AnimationType.BOW: "res://demo/assets/weapons/bow.tscn",
		ModularCharWeapon.AnimationType.THROW: "res://demo/assets/weapons/rock.tscn",
		ModularCharWeapon.AnimationType.CROSSBOW: "res://demo/assets/weapons/crossbow.tscn",
	}
	var scene_path: String = scene_map.get(anim_type, "") as String
	var w: ModularCharWeapon = _make_weapon(scene_path, anim_type)
	if w != null:
		puppet.set_weapon(w)


# --- button handlers ---

func _on_sword_pressed() -> void:
	if puppet == null:
		return
	_apply_weapon_type(ModularCharWeapon.AnimationType.SWORD)

func _on_bow_pressed() -> void:
	if puppet == null:
		return
	_apply_weapon_type(ModularCharWeapon.AnimationType.BOW)

func _on_spear_pressed() -> void:
	if puppet == null:
		return
	_apply_weapon_type(ModularCharWeapon.AnimationType.SPEAR)

func _on_staff_pressed() -> void:
	if puppet == null:
		return
	# staff uses sword animation type with stick weapon scene
	var w: ModularCharWeapon = _make_weapon("res://demo/assets/weapons/stick.tscn", ModularCharWeapon.AnimationType.SWORD)
	if w != null:
		puppet.set_weapon(w)

func _on_gun_pressed() -> void:
	if puppet == null:
		return
	_apply_weapon_type(ModularCharWeapon.AnimationType.GUN)

func _on_throw_pressed() -> void:
	if puppet == null:
		return
	_apply_weapon_type(ModularCharWeapon.AnimationType.THROW)

func _on_add_shield_pressed() -> void:
	if puppet == null:
		return
	var shield: ModularCharBodyPart = _make_part("res://demo/assets/character_5/shield.tscn", SHIELD_SCALE)
	if shield != null:
		puppet.set_shield(shield)

func _on_remove_shield_pressed() -> void:
	if puppet == null:
		return
	puppet.clear_shield()

func _on_add_cape_pressed() -> void:
	if puppet == null:
		return
	var cape: ModularCharBodyPart = _make_part("%s/cape.tscn" % skin_paths[current_skin_index], CAPE_SCALE)
	if cape != null:
		puppet.set_cape(cape)

func _on_remove_cape_pressed() -> void:
	if puppet == null:
		return
	puppet.clear_cape()

func _on_toggle_aim_pressed() -> void:
	if puppet == null:
		return
	puppet.set_weapon_aim_override(not puppet.is_weapon_aim_override(), 0.0)

func _on_jump_pressed() -> void:
	if player == null:
		return
	player.jump()

func _on_hit_pressed() -> void:
	if player == null:
		return
	player.fake_hit()

func _on_die_pressed() -> void:
	if player == null:
		return
	player.kill()

func _on_revive_pressed() -> void:
	if player == null:
		return
	player.revive()
	if enemy != null:
		enemy.revive()

func _on_skin_option_item_selected(index: int) -> void:
	if puppet == null:
		return
	current_skin_index = index
	_apply_skin(skin_paths[current_skin_index])

func _on_scale_minus_pressed() -> void:
	if puppet == null:
		return
	var current: float = puppet.scale.x
	puppet.scale = Vector2.ONE * maxf(0.5, current - 0.1)

func _on_scale_plus_pressed() -> void:
	if puppet == null:
		return
	var current: float = puppet.scale.x
	puppet.scale = Vector2.ONE * minf(3.0, current + 0.1)
