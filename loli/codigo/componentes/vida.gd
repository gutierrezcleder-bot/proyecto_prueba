class_name Vida
extends Node

@export var vida_maxima: float = 100.0

var vida_actual: float

func _ready() -> void:
	vida_actual = vida_maxima
	

func recibir_danio(cantidad: float) -> void:
	vida_actual -= cantidad
	vida_actual = max(vida_actual, 0.0)

	print("El jugador recibió ", cantidad, " de daño")

	if vida_actual <= 0.0:
		morir()
		

func morir() -> void:
	print("El personaje ha muerto")
