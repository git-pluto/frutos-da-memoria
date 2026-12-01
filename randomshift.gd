extends Sprite2D

var initial : Transform2D

func _ready() -> void:
	initial = transform
	thesize()
	therotation()
	theposition()
	theflip()

func theflip():
	while true:
		await get_tree().create_timer(randf_range(0.5,10)).timeout
		flip_h = true
		await get_tree().create_timer(randf_range(0.1,0.3)).timeout
		flip_h = false

func thesize():
	while true:
		await get_tree().create_timer(randf_range(0.1,2)).timeout
		scale = initial.get_scale()*Vector2(1+randf_range(-0.01,0.01),1+randf_range(-0.01,0.01))

func therotation():
	while true:
		await get_tree().create_timer(randf_range(0.1,2)).timeout
		rotation = randf_range(-0.01,0.01)

func theposition():
	while true:
		await get_tree().create_timer(randf_range(0.1,2)).timeout
		position = initial.get_origin()+Vector2(1+randf_range(-0.01,0.01),1+randf_range(-0.01,0.01))
