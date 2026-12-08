extends Control
signal selecionada

@onready var sprite: Sprite2D = $ColorRect/sprite
@export var chave = ""
@export var inclinacao_graus := 0.0

const ESCALA_HOVER := 1.06
const DURACAO_HOVER := 0.12

const COR_FUNDO_BLOQUEADA := Color(0.17, 0.16, 0.19)
const COR_CADEADO := Color(0.83, 0.79, 0.70)

var _tween: Tween
var _capa: Control
var liberada := true

func _ready() -> void:
	pivot_offset = custom_minimum_size / 2.0
	rotation_degrees = inclinacao_graus
	mouse_entered.connect(_hover.bind(true))
	mouse_exited.connect(_hover.bind(false))
	_criar_capa()
	atualizar_bloqueio()
	# sprite.texture = load(Global.musicdata[chave]["imagem"])
	push_warning("ajeitar aq")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("lclick") and ishover and liberada:
		_abrir()

func _abrir() -> void:
	selecionada.emit()
	Global.atualfase = chave
	get_node("../..").jogar()

var ishover = false

func _hover(entrou: bool) -> void:
	ishover = entrou
	if not liberada: return
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var escala := ESCALA_HOVER if entrou else 1.0
	var rot := 0.0 if entrou else inclinacao_graus
	_tween.tween_property(self, "scale", Vector2(escala, escala), DURACAO_HOVER)
	_tween.tween_property(self, "rotation_degrees", rot, DURACAO_HOVER)
	z_index = 1 if entrou else 0

func atualizar_bloqueio() -> void:
	liberada = Global.fase_liberada(chave)
	_capa.visible = not liberada
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if liberada else Control.CURSOR_ARROW

func _criar_capa() -> void:
	_capa = Control.new()
	_capa.position = Vector2(17, 17)
	_capa.size = Vector2(186, 186)
	_capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa.draw.connect(_desenhar_capa)
	add_child(_capa)

func _desenhar_capa() -> void:
	var tamanho := _capa.size
	_capa.draw_rect(Rect2(Vector2.ZERO, tamanho), COR_FUNDO_BLOQUEADA)

	var centro := tamanho / 2.0
	var argola_centro := centro + Vector2(0, -17)
	_capa.draw_arc(argola_centro, 20.0, PI, TAU, 24, COR_CADEADO, 8.0)
	_capa.draw_line(argola_centro + Vector2(-20, 0), argola_centro + Vector2(-20, 14), COR_CADEADO, 8.0)
	_capa.draw_line(argola_centro + Vector2(20, 0), argola_centro + Vector2(20, 14), COR_CADEADO, 8.0)

	var corpo := StyleBoxFlat.new()
	corpo.bg_color = COR_CADEADO
	corpo.set_corner_radius_all(8)
	_capa.draw_style_box(corpo, Rect2(centro + Vector2(-32, -9), Vector2(64, 50)))

	var fechadura_centro := centro + Vector2(0, 12)
	_capa.draw_circle(fechadura_centro, 6.0, COR_FUNDO_BLOQUEADA)
	_capa.draw_rect(Rect2(fechadura_centro + Vector2(-3, 2), Vector2(6, 14)), COR_FUNDO_BLOQUEADA)
