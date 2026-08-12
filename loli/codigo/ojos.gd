extends MeshInstance3D

# Nombre del Blend Shape
@export var nombre_blendshape := "pestañar"

# Tiempo entre pestañeos
@export var tiempo_min := 2.0
@export var tiempo_max := 4.0

# Velocidad del parpadeo
@export var tiempo_cerrar := 0.06
@export var tiempo_abrir := 0.08

# Probabilidad de doble pestañeada (0.2 = 20%)
@export_range(0.0, 1.0)
var probabilidad_doble := 0.2

var indice_blend := -1

func _ready():
	randomize()

	indice_blend = find_blend_shape_by_name(nombre_blendshape)

	if indice_blend == -1:
		push_error("No existe el Blend Shape: " + nombre_blendshape)
		return

	iniciar_parpadeo()


func iniciar_parpadeo() -> void:
	while true:

		await get_tree().create_timer(randf_range(tiempo_min, tiempo_max)).timeout

		await parpadear()

		# 20% de probabilidad de doble pestañeada
		if randf() < probabilidad_doble:
			await get_tree().create_timer(randf_range(0.08, 0.15)).timeout
			await parpadear()


func parpadear() -> void:

	var tween := create_tween()

	# Cerrar ojos
	tween.tween_method(
		func(v): set_blend_shape_value(indice_blend, v),
		0.0,
		1.0,
		tiempo_cerrar
	)

	# Abrir ojos
	tween.tween_method(
		func(v): set_blend_shape_value(indice_blend, v),
		1.0,
		0.0,
		tiempo_abrir
	)

	await tween.finished
