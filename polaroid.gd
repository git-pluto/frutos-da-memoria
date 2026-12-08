extends Control
signal selecionada

@onready var sprite: Sprite2D = $ColorRect/sprite
@export var chave = ""
@export var inclinacao_graus := 0.0
@onready var titulo: Label = $Titulo

const ESCALA_HOVER := 1.06
const DURACAO_HOVER := 0.12

const COR_FUNDO_BLOQUEADA := Color(0.17, 0.16, 0.19)
const COR_CADEADO := Color(0.83, 0.79, 0.70)

var _tween: Tween
var liberada := true

func _ready() -> void:
	
	pivot_offset = custom_minimum_size / 2.0
	rotation_degrees = inclinacao_graus
	mouse_entered.connect(_hover.bind(true))
	mouse_exited.connect(_hover.bind(false))
	atualizar_bloqueio()
	if Global.musicdata[chave]["imagem"] is Array: sprite.texture = load(Global.musicdata[chave]["imagem"][3])
	var txt = Global.nomes[chave]
	var censored = ""
	var n = Global.ORDEM_FASES.find(chave)
	for i in txt:
		if Global.pontuacoes[n]**2 > randf_range(0,1): censored+= i
		else: censored += ["*","_","@","!","-","?","&","-","...","?","?","?"].pick_random()
	titulo.text = censored
	titulo.modulate.a = Global.pontuacoes[n]**2
	if not liberada:
		_criar_capa()
	else: sprite.self_modulate = lerp(Color(0.096, 0.096, 0.096, 0.678),Color.WHITE,Global.pontuacoes[n]**2)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("lclick") and ishover and liberada:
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
	if not liberada: return
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var escala := ESCALA_HOVER if ativo else 1.0
	var rot := 0.0 if ativo else inclinacao_graus
	_tween.tween_property(self, "scale", Vector2(escala, escala), DURACAO_HOVER)
	_tween.tween_property(self, "rotation_degrees", rot, DURACAO_HOVER)
	z_index = 1 if entrou else 0

func atualizar_bloqueio() -> void:
	liberada = Global.fase_liberada(chave)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if liberada else Control.CURSOR_ARROW

@onready var cadeado: Sprite2D = $ColorRect/Cadeado

func _criar_capa() -> void:
	cadeado.visible = true
	sprite.self_modulate = Color(0.096, 0.096, 0.096, 0.678)
	cadeado.rotation_degrees += randf_range(-10,10)
	cadeado.scale.x *= [1,-1].pick_random()
