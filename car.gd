extends CharacterBody2D

var acceleration = 1000
var friction = 600  # Fricção quando não há input
var max_speed = 350
var steering_speed = 4.0  # Velocidade da direção (A/D)

# Variáveis da câmera
@onready var camera = $Camera2D
var camera_zoom_speed = 1  # Velocidade da transição do zoom
var idle_zoom = 2.5  # Zoom quando parado
var moving_zoom = 2.0  # Zoom quando em movimento

func _physics_process(delta):
	var input_acceleration = 0.0
	var input_steering = 0.0
	
	# W/S ou setas para cima/baixo - Aceleração/Freio
	if Input.is_action_pressed("move_up") or Input.is_action_pressed("ui_up"):
		input_acceleration = 1.0  # Acelera para frente
	elif Input.is_action_pressed("move_down") or Input.is_action_pressed("ui_down"):
		input_acceleration = -0.7  # Freia/Reverso (mais lento que aceleração)
	
	# A/D ou setas esquerda/direita - Direção
	if Input.is_action_pressed("move_left") or Input.is_action_pressed("ui_left"):
		input_steering = -1.0  # Vira para esquerda
	elif Input.is_action_pressed("move_right") or Input.is_action_pressed("ui_right"):
		input_steering = 1.0   # Vira para direita
	
	# Aplica a direção (rotação)
	if input_steering != 0.0:
		rotation += input_steering * steering_speed * delta
	
	# Aplica aceleração na direção atual do carro
	if input_acceleration != 0.0:
		# Calcula a direção para frente do carro
		var forward_direction = Vector2(cos(rotation), sin(rotation))
		
		# Adiciona aceleração na direção do carro
		velocity += forward_direction * input_acceleration * acceleration * delta
		
		# Limita a velocidade máxima
		if velocity.length() > max_speed:
			velocity = velocity.normalized() * max_speed
	else:
		# Se não há aceleração, aplica fricção gradual
		if velocity.length() > 0:
			# Calcula a direção oposta ao movimento atual
			var friction_force = -velocity.normalized() * friction * delta
			
			# Aplica a fricção
			velocity += friction_force
			
			# Se a velocidade ficou muito baixa, para completamente
			if velocity.length() < 15:
				velocity = Vector2()
	
	# Aplica o movimento usando move_and_slide() do Godot 4
	move_and_slide()
	
	# Atualiza o zoom da câmera baseado na velocidade
	update_camera_zoom(delta)

func update_camera_zoom(delta):
	if camera == null:
		return
	
	# Determina o zoom alvo baseado na velocidade
	var target_zoom = idle_zoom
	if velocity.length() > 20:  # Se estiver se movendo
		target_zoom = moving_zoom
	
	# Transição suave entre os zooms
	var current_zoom = camera.zoom.x
	var new_zoom = lerp(current_zoom, target_zoom, camera_zoom_speed * delta)
	
	# Aplica o novo zoom
	camera.zoom = Vector2(new_zoom, new_zoom)
