extends CharacterBody3D

@export var velocidad := 8.0
@export var aceleracion := 18.0
@export var desaceleracion := 20.0
@export var sensibilidad := 0.003
@export var velocidad_giro := 10.0
@export var fuerza_salto := 5.0

@onready var visibilidad: Node3D = $Visibilidad
@onready var modelo: Node3D = $loli
@onready var anim: AnimationPlayer = $loli/AnimationPlayer
@onready var vida: Vida = $Vida

var gravedad: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var rotacion_vertical := 0.0

var moviendose := false
var saltando := false

var estado_animacion := "_Esconder acción]_002"


func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	anim.animation_finished.connect(_animacion_terminada)


func _unhandled_input(event):
	if event is InputEventMouseMotion:

		visibilidad.rotate_y(-event.relative.x * sensibilidad)

		rotacion_vertical -= event.relative.y * sensibilidad

		rotacion_vertical = clamp(
			rotacion_vertical,
			deg_to_rad(-70),
			deg_to_rad(70)
		)

		visibilidad.rotation.x = rotacion_vertical



func recibir_danio(cantidad: float) -> void:
	print("El jugador recibió ", cantidad, " de daño")

func _physics_process(delta):

	var direccion := Vector3.ZERO


	# ==========================================
	# MOVIMIENTO
	# ==========================================

	if Input.is_action_pressed("ui_up"):
		direccion -= visibilidad.global_transform.basis.z

	if Input.is_action_pressed("ui_down"):
		direccion += visibilidad.global_transform.basis.z

	if Input.is_action_pressed("ui_left"):
		direccion -= visibilidad.global_transform.basis.x

	if Input.is_action_pressed("ui_right"):
		direccion += visibilidad.global_transform.basis.x


	direccion.y = 0


	if direccion != Vector3.ZERO:
		direccion = direccion.normalized()

		var angulo := atan2(direccion.x, direccion.z)

		modelo.rotation.y = lerp_angle(
			modelo.rotation.y,
			angulo,
			velocidad_giro * delta
		)


	# ==========================================
	# VELOCIDAD
	# ==========================================

	var velocidad_objetivo = direccion * velocidad


	velocity.x = move_toward(
		velocity.x,
		velocidad_objetivo.x,
		(aceleracion if direccion != Vector3.ZERO else desaceleracion) * delta
	)


	velocity.z = move_toward(
		velocity.z,
		velocidad_objetivo.z,
		(aceleracion if direccion != Vector3.ZERO else desaceleracion) * delta
	)


	# ==========================================
	# SALTO
	# ==========================================

	if Input.is_action_just_pressed("Jump") and is_on_floor() and !saltando:

		velocity.y = fuerza_salto

		saltando = true

		anim.play("_Esconder acción]_006")

		estado_animacion = "_Esconder acción]_006"


	# ==========================================
	# GRAVEDAD
	# ==========================================

	if !is_on_floor():

		velocity.y -= gravedad * delta

	else:

		if !saltando:
			velocity.y = 0


	# ==========================================
	# MOVIMIENTO FÍSICO
	# ==========================================

	move_and_slide()


	# ==========================================
	# ANIMACIONES DE MOVIMIENTO
	# ==========================================

	# Si estamos saltando NO cambiamos
	# ninguna animación.
	if saltando:
		return


	if direccion != Vector3.ZERO:

		if !moviendose:

			moviendose = true

			# Animación de inicio
			anim.play("avansar_001")

			estado_animacion = "avansar_001"


	else:

		if moviendose:

			moviendose = false

			# Animación de frenado
			anim.play("_Esconder acción]_004")

			estado_animacion = "_Esconder acción]_004"


func _animacion_terminada(nombre):

	# ==========================================
	# TERMINÓ EL SALTO
	# ==========================================

	if nombre == "_Esconder acción]_006":

		saltando = false


		# Si sigue moviéndose
		if moviendose:

			anim.play("avansar_001")

			estado_animacion = "avansar_001"


		# Si está quieto
		else:

			anim.play("_Esconder acción]_002")

			estado_animacion = "_Esconder acción]_002"


	# ==========================================
	# TERMINÓ AVANZAR
	# ==========================================

	elif nombre == "avansar_001" and moviendose:

		anim.play("_Esconder acción]_003")

		estado_animacion = "_Esconder acción]_003"


	# ==========================================
	# TERMINÓ DETENERSE
	# ==========================================

	elif nombre == "_Esconder acción]_004" and !moviendose:

		anim.play("_Esconder acción]_002")

		estado_animacion = "_Esconder acción]_002"
