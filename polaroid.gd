extends Control
signal selecionada

@onready var sprite: Sprite2D = $ColorRect/sprite
@export var chave = ""
@export var inclinacao_graus := 0.0

const ESCALA_HOVER := 1.06
const DURACAO_HOVER := 0.12

var _tween: Tween

func _ready() -> void:
	pivot_offset = custom_minimum_size / 2.0
	rotation_degrees = inclinacao_graus
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_hover.bind(true))
	mouse_exited.connect(_hover.bind(false))
	# sprite.texture = load(Global.musicdata[chave]["imagem"])
	push_warning("ajeitar aq")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("lclick") and ishover:
		_abrir()

func _abrir() -> void:
	selecionada.emit()
	Global.atualfase = chave
	get_node("../..").jogar()

var ishover = false

func _hover(entrou: bool) -> void:
	ishover = entrou
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var escala := ESCALA_HOVER if entrou else 1.0
	var rot := 0.0 if entrou else inclinacao_graus
	_tween.tween_property(self, "scale", Vector2(escala, escala), DURACAO_HOVER)
	_tween.tween_property(self, "rotation_degrees", rot, DURACAO_HOVER)
	z_index = 1 if entrou else 0
