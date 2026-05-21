extends Node

@export var objectName: String
@export var objectDescription: String
@export var fire: Node3D

func Ignite() -> void:
	fire.visible = true

func Extinguish() -> void:
	fire.visible = false
