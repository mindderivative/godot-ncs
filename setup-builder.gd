@tool
extends EditorScript

#region Folder Structure Variables
var _src: String = "res://src"
var _assets: String = "res://assets"
var _addons: String = "res://addons"

var _2d_art: String = "res://assets/2d_art"
var _3d_art: String = "res://assets/3d_art"
var _audio: String = "res://assets/audio"

var _core: String = "res://src/core"
var _debug: String = "res://src/debug"
var _game_play: String = "res://src/game_play"
var _levels: String = "res://src/levels"
var _resources: String = "res://src/resources"
var _shaders: String = "res://src/shaders"
var _ui: String = "res://src/ui"

var _autoloads: String = "res://src/core/autoloads"
var _main_game: String = "res://src/core/main_game"
var _utilities: String = "res://src/core/utilities"

var _camera: String = "res://src/game_play/camera"
var _enemies: String = "res://src/game_play/enemies"
var _interactables: String = "res://src/game_play/interactables"
var _player: String = "res://src/game_play/player"
#endregion

#region Scene Hierarchy Variables
var _game_root: String = "GameRoot"
var _systems: String = "Systems"
var _world: String = "World"
var _level_root: String = "LevelRoot"
var _entity_root: String = "EntityRoot"
var _effect_root: String = "EffectRoot"
var _hud_layer: String = "HudLayer"
var _hud_root: String = "HudRoot"
var _pause_root: String = "PauseRoot"
var _transition_root: String = "TransitionRoot"
var _debug_root: String = "DebugRoot"
var _pause_layer: String = "PauseLayer"
var _transition_layer: String = "TransitionLayer"
var _debug_layer: String = "DebugLayer"
#endregion

func _run() -> void:
	_make_folder_structure()
	_make_scene_hierarcy()

func _make_folder_structure() -> void:
	# Create a folder structure in the project directory
	DirAccess.make_dir_recursive_absolute(_src)
	DirAccess.make_dir_recursive_absolute(_assets)
	DirAccess.make_dir_recursive_absolute(_addons)

	# Assets directories
	DirAccess.make_dir_recursive_absolute(_2d_art)
	DirAccess.make_dir_recursive_absolute(_3d_art)
	DirAccess.make_dir_recursive_absolute(_audio)

	# Source code directories
	# Core game directories
	DirAccess.make_dir_recursive_absolute(_core)
	DirAccess.make_dir_recursive_absolute(_autoloads)
	DirAccess.make_dir_recursive_absolute(_main_game)
	DirAccess.make_dir_recursive_absolute(_utilities)

	# Debug directory
	DirAccess.make_dir_recursive_absolute(_debug)

	# Game play directories
	DirAccess.make_dir_recursive_absolute(_game_play)
	DirAccess.make_dir_recursive_absolute(_camera)
	DirAccess.make_dir_recursive_absolute(_enemies)
	DirAccess.make_dir_recursive_absolute(_interactables)
	DirAccess.make_dir_recursive_absolute(_player)

	# Level directories
	DirAccess.make_dir_recursive_absolute(_levels)

	# Resources directories
	DirAccess.make_dir_recursive_absolute(_resources)

	# Shaders directories
	DirAccess.make_dir_recursive_absolute(_shaders)

	# UI directories
	DirAccess.make_dir_recursive_absolute(_ui)

func _make_scene_hierarcy() -> void:
	# Create the main game scene hierarchy
	# 1. Get the current scene root
	var scene_root: Node = get_scene()
	if scene_root:
		printerr("You have a scene node open already! Please start from scratch.")
		return
	
	# 2. Create the parent node
	var game_root: Node = Node.new()
	game_root.name = _game_root
	EditorInterface.add_root_node(game_root)

	# 3. Create child nodes
	var systems: Node = Node.new()
	systems.name = _systems
	game_root.add_child(systems)

	var world: Node2D = Node2D.new()
	world.name = _world
	game_root.add_child(world)

	var levelRoot: Node2D = Node2D.new()
	levelRoot.name = _level_root
	world.add_child(levelRoot)

	var entityRoot: Node2D = Node2D.new()
	entityRoot.name = _entity_root
	world.add_child(entityRoot)

	var effectRoot: Node2D = Node2D.new()
	effectRoot.name = _effect_root
	world.add_child(effectRoot)

	var hudLayer: CanvasLayer = CanvasLayer.new()
	hudLayer.name = _hud_layer
	game_root.add_child(hudLayer)

	var hudRoot: Control = Control.new()
	hudRoot.name = _hud_root
	hudLayer.add_child(hudRoot)

	var pauseLayer: CanvasLayer = CanvasLayer.new()
	pauseLayer.name = _pause_layer
	game_root.add_child(pauseLayer)

	var pauseRoot: Control = Control.new()
	pauseRoot.name = _pause_root
	pauseLayer.add_child(pauseRoot)

	var transitionLayer: CanvasLayer = CanvasLayer.new()
	transitionLayer.name = _transition_layer
	game_root.add_child(transitionLayer)

	var transitionRoot: Control = Control.new()
	transitionRoot.name = _transition_root
	transitionLayer.add_child(transitionRoot)

	var debugLayer: CanvasLayer = CanvasLayer.new()
	debugLayer.name = _debug_layer
	game_root.add_child(debugLayer)

	var debugRoot: Control = Control.new()
	debugRoot.name = _debug_root
	debugLayer.add_child(debugRoot)

	_set_owner_recursive(game_root, game_root)

	_save_as_packedscene(game_root)

func _save_as_packedscene(root_node: Node) -> void:
	if !root_node:
		return
	
	var packed_scene: PackedScene = PackedScene.new()
	var pack_error = packed_scene.pack(root_node)

	var save_path = _main_game + "/" + root_node.name + ".tscn"

	if pack_error == OK:
		var save_error = ResourceSaver.save(packed_scene, save_path)

		if save_error == OK:
			print("Scene successfully saved to: ", save_path)
			EditorInterface.get_resource_filesystem().scan()
		else:
			printerr("Failed to save resource. Error code: ", save_error)
	else:
		print("Failed to pack scene. Error code: ", pack_error)

	# Open the saved scene
	EditorInterface.open_scene_from_path(save_path)

func _set_owner_recursive(node: Node, owner: Node) -> void:
	if !node:
		printerr("Node does not exist.")
		return
	
	for child in node.get_children():
		child.owner = owner
		_set_owner_recursive(child, owner)