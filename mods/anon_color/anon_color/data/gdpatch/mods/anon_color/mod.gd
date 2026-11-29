extends Node
## anon_color — spawns a startup window to pick Anon's color.
## Uses the game's own WindowControl + click_button scenes, and tints Anon's
## matcap material via its existing `albedo` shader uniform. The choice is
## saved through GDPatch's config API.

const MOD_ID := "anon_color"
const WINDOW_SCENE := "res://features/windows/_shared/window_control.tscn"
const CLICK_BUTTON := "res://levels/menu_screen_background/prefabs/click_button/click_button.tscn"
const CONTENT_PATH := "ShakeContainer/Panel/MarginContainer"
## the game's content-panel ColorRect from are_you_sure_window.tscn
const CONTENT_COLOR := Color(0.22901133, 0.22791705, 0.36398047, 1)

const COLORS := {
	"Vanilla": Color(1.0, 1.0, 1.0),
	"Blue": Color(0.45, 0.62, 1.0),
	"Cyan": Color(0.50, 0.90, 1.0),
	"Mint": Color(0.55, 0.95, 0.75),
	"Lime": Color(0.65, 0.95, 0.45),
	"Gold": Color(1.0, 0.85, 0.40),
	"Orange": Color(1.0, 0.62, 0.35),
	"Rosa": Color(1.0, 0.60, 0.80),
	"Magenta": Color(1.0, 0.50, 0.95),
	"Grape": Color(0.70, 0.55, 1.0),
}

var current: Color = Color.WHITE

func _ready() -> void:
	current = _load_saved()
	_apply_to_group()
	get_tree().node_added.connect(_on_node_added)
	_spawn_window()

func _on_node_added(node: Node) -> void:
	# tint players as they spawn (level reloads, respawns)
	if node is Node3D and node.is_in_group(&"player"):
		if node.is_node_ready():
			_apply_to(node)
		else:
			node.ready.connect(_apply_to.bind(node), CONNECT_ONE_SHOT)

func _apply_to_group() -> void:
	for player in get_tree().get_nodes_in_group(&"player"):
		_apply_to(player)

func _apply_to(player: Node) -> void:
	var mat = player.get(&"material")
	if mat is ShaderMaterial:
		mat.set_shader_parameter(&"albedo", current)

func _load_saved() -> Color:
	var saved = GDPatch.get_config_option(MOD_ID, "colors", "anon_color")
	if saved is String and saved.length() == 7 and saved.begins_with("#"):
		return Color.html(saved)
	return Color.WHITE

func _save(color: Color) -> void:
	GDPatch.set_config_option(MOD_ID, "colors", "anon_color", color.to_html(false))

func _swatch_icon(color: Color) -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)

func _spawn_window() -> void:
	# wait for the game's desktop shell (it may not exist yet at mod load)
	for i in 60:
		if WindowsScreen.instance:
			break
		await get_tree().process_frame
	if not WindowsScreen.instance:
		push_warning("[anon_color] WindowsScreen never appeared — tint applies without the picker")
		return

	var win: WindowControl = load(WINDOW_SCENE).instantiate()
	win.title_text = "anon color"

	var content: Node = win.get_node(CONTENT_PATH)
	var panel := ColorRect.new()
	panel.color = CONTENT_COLOR
	content.add_child(panel)
	var pad := MarginContainer.new()
	for side in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		pad.add_theme_constant_override(side, 8)
	content.add_child(pad)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	pad.add_child(box)

	var title := Label.new()
	title.text = "pick a color for anon"
	box.add_child(title)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	box.add_child(grid)

	var current_html := current.to_html(false)
	for color_name in COLORS:
		var color: Color = COLORS[color_name]
		var btn: Button = load(CLICK_BUTTON).instantiate()
		btn.text = color_name
		btn.icon = _swatch_icon(color)
		if color.to_html(false) == current_html:
			btn.disabled = true
		btn.pressed.connect(_on_pick.bind(color, btn))
		grid.add_child(btn)

	WindowsScreen.instance.add_child(win)

func _on_pick(color: Color, btn: Button) -> void:
	current = color
	_apply_to_group()
	_save(color)
	print("[anon_color] anon is now #%s" % color.to_html(false))
