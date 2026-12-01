extends Control
signal selecionada

@export_file("*.tscn") var cena: String = ""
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

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton \
			and event.button_index == MOUSE_BUTTON_LEFT \
			and event.pressed:
		accept_event()
		_abrir()

func _abrir() -> void:
	selecionada.emit()
	if cena.is_empty():
		push_warning("Polaroid '%s' ainda não tem cena definida." % name)
		return
	if not ResourceLoader.exists(cena):
		push_warning("Polaroid '%s': cena não encontrada: %s" % [name, cena])
		return
	get_tree().change_scene_to_file(cena)

func _hover(entrou: bool) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var escala := ESCALA_HOVER if entrou else 1.0
	var rot := 0.0 if entrou else inclinacao_graus
	_tween.tween_property(self, "scale", Vector2(escala, escala), DURACAO_HOVER)
	_tween.tween_property(self, "rotation_degrees", rot, DURACAO_HOVER)
	z_index = 1 if entrou else 0
