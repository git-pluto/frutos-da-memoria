extends Control
signal selecionada

@onready var sprite: Sprite2D = $ColorRect/sprite
@export var chave = ""
@export var inclinacao_graus := 0.0

const ESCALA_HOVER := 1.06
const DURACAO_HOVER := 0.12

var _tween: Tween
var ishover := false

func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	pivot_offset = custom_minimum_size / 2.0
	rotation_degrees = inclinacao_graus
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	mouse_entered.connect(_ao_mouse.bind(true))
	mouse_exited.connect(_ao_mouse.bind(false))
	focus_entered.connect(_atualizar_visual)
	focus_exited.connect(_atualizar_visual)
	
	sprite.texture = load(Global.musicdata[chave]["imagem"])
	call_deferred("_foco_inicial")

func _foco_inicial() -> void:
	if get_viewport().gui_get_focus_owner() == null:
		grab_focus()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("lclick") and ishover:
		_abrir()
	elif event.is_action_pressed("ui_accept") and has_focus():
		get_viewport().set_input_as_handled()
		_abrir()

func _abrir() -> void:
	selecionada.emit()
	Global.atualfase = chave
	get_node("../..").jogar()

func _ao_mouse(entrou: bool) -> void:
	ishover = entrou
	_atualizar_visual()

func _atualizar_visual() -> void:
	var ativo := ishover or has_focus()
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var escala := ESCALA_HOVER if ativo else 1.0
	var rot := 0.0 if ativo else inclinacao_graus
	_tween.tween_property(self, "scale", Vector2(escala, escala), DURACAO_HOVER)
	_tween.tween_property(self, "rotation_degrees", rot, DURACAO_HOVER)
	z_index = 1 if ativo else 0
