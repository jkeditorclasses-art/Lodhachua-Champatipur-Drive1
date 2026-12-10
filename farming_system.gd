extends Node3D

# Farming add-on for LODHACHUA - CHAMPATIPUR DRIVE.
# Keep the existing game.gd. Add this node from game.gd with:
# add_child(preload("res://farming_system.gd").new())

var milk: int = 0
var eggs: int = 0
var crops: int = 0
var money: int = 0
var goods_loaded: bool = false
var tractor_at_shop: bool = false

var farm_panel: Panel
var status_label: Label
var tractor: Node3D
var shop_position := Vector3(18.0, 0.0, -275.0)
var tractor_home := Vector3(13.0, 0.0, -245.0)

func _ready() -> void:
    _build_farm()
    _build_ui()

func _build_farm() -> void:
    # Field beside the existing village road.
    _box(Vector3(14.0, -0.22, -245.0), Vector3(18.0, 0.18, 22.0), Color(0.30, 0.23, 0.13))
    _box(Vector3(14.0, -0.10, -245.0), Vector3(13.0, 0.08, 17.0), Color(0.34, 0.42, 0.16))
    for row in range(5):
        for col in range(5):
            var plant_pos := Vector3(9.0 + col * 2.2, 0.18, -251.0 + row * 2.5)
            _box(plant_pos, Vector3(0.12, 0.35, 0.12), Color(0.18, 0.42, 0.12))
            _box(plant_pos + Vector3(0.0, 0.20, 0.0), Vector3(0.45, 0.10, 0.45), Color(0.55, 0.68, 0.18))

    _make_cow(Vector3(4.0, 0.0, -238.0))
    _make_chicken(Vector3(5.0, 0.0, -258.0))
    _make_chicken(Vector3(7.0, 0.0, -258.0))
    _make_tractor()
    _make_shop(shop_position)
    _label(Vector3(14.0, 3.0, -260.0), "VILLAGE FARM")
    _label(shop_position + Vector3(0.0, 2.8, 0.0), "FARM MARKET")

func _make_cow(pos: Vector3) -> void:
    var cow := Node3D.new()
    cow.position = pos
    add_child(cow)
    _sphere(cow, Vector3(0.0, 0.95, 0.0), Vector3(1.35, 0.78, 0.72), Color(0.88, 0.86, 0.78))
    _sphere(cow, Vector3(0.88, 1.30, 0.10), Vector3(0.42, 0.42, 0.42), Color(0.90, 0.88, 0.80))
    _sphere(cow, Vector3(1.10, 1.15, 0.40), Vector3(0.22, 0.15, 0.12), Color(0.30, 0.20, 0.18))
    for x in [-0.72, 0.62]:
        for z in [-0.40, 0.40]:
            _box_child(cow, Vector3(x, 0.38, z), Vector3(0.14, 0.72, 0.14), Color(0.25, 0.22, 0.18))
    _label(pos + Vector3(0.0, 2.0, 0.0), "COW")

func _make_chicken(pos: Vector3) -> void:
    var bird := Node3D.new()
    bird.position = pos
    add_child(bird)
    _sphere(bird, Vector3(0.0, 0.42, 0.0), Vector3(0.48, 0.38, 0.38), Color(0.92, 0.88, 0.70))
    _sphere(bird, Vector3(0.32, 0.70, 0.0), Vector3(0.22, 0.22, 0.22), Color(0.92, 0.88, 0.70))
    _box_child(bird, Vector3(0.52, 0.69, 0.0), Vector3(0.18, 0.08, 0.10), Color(0.90, 0.42, 0.08))

func _make_tractor() -> void:
    tractor = Node3D.new()
    tractor.position = tractor_home
    add_child(tractor)
    _box_child(tractor, Vector3(0.0, 0.68, 0.0), Vector3(1.55, 0.58, 2.0), Color(0.12, 0.48, 0.16))
    _box_child(tractor, Vector3(0.0, 1.30, -0.28), Vector3(1.15, 0.78, 1.0), Color(0.20, 0.55, 0.22))
    _box_child(tractor, Vector3(0.0, 1.40, 0.24), Vector3(0.95, 0.42, 0.04), Color(0.30, 0.48, 0.58))
    for x in [-0.82, 0.82]:
        _wheel(tractor, Vector3(x, 0.45, -0.62), 0.42)
        _wheel(tractor, Vector3(x, 0.34, 0.72), 0.27)
    # Trailer
    _box_child(tractor, Vector3(0.0, 0.62, -1.85), Vector3(1.65, 0.62, 1.55), Color(0.42, 0.28, 0.12))
    _box_child(tractor, Vector3(0.0, 0.96, -1.85), Vector3(1.52, 0.08, 1.42), Color(0.55, 0.38, 0.18))
    _label(tractor_home + Vector3(0.0, 2.5, 0.0), "TRACTOR + TRAILER")

func _make_shop(pos: Vector3) -> void:
    _box(pos + Vector3(0.0, 0.08, 0.0), Vector3(5.0, 0.16, 4.0), Color(0.48, 0.43, 0.32))
    _box(pos + Vector3(0.0, 1.40, 0.0), Vector3(5.0, 0.22, 3.8), Color(0.65, 0.16, 0.12))
    for x in [-2.0, 2.0]:
        _box(pos + Vector3(x, 0.82, 0.0), Vector3(0.16, 1.65, 0.16), Color(0.30, 0.20, 0.12))
    _box(pos + Vector3(0.0, 0.62, 0.35), Vector3(3.6, 0.75, 0.60), Color(0.55, 0.35, 0.16))

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var open_button := Button.new()
    open_button.text = "FARM"
    open_button.position = Vector2(560, 90)
    open_button.size = Vector2(140, 58)
    layer.add_child(open_button)

    farm_panel = Panel.new()
    farm_panel.position = Vector2(12, 760)
    farm_panel.size = Vector2(696, 490)
    farm_panel.visible = false
    layer.add_child(farm_panel)
    open_button.pressed.connect(_toggle_panel)

    var heading := Label.new()
    heading.text = "FARMING: collect, load, deliver and sell"
    heading.position = Vector2(12, 8)
    heading.size = Vector2(670, 34)
    heading.add_theme_font_size_override("font_size", 18)
    farm_panel.add_child(heading)

    status_label = Label.new()
    status_label.text = _inventory_text()
    status_label.position = Vector2(12, 42)
    status_label.size = Vector2(670, 54)
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    farm_panel.add_child(status_label)

    _add_button("COLLECT MILK (+1)", Vector2(12, 105), _collect_milk)
    _add_button("COLLECT EGGS (+2)", Vector2(354, 105), _collect_eggs)
    _add_button("HARVEST CROPS (+3)", Vector2(12, 170), _harvest_crops)
    _add_button("LOAD TRAILER", Vector2(354, 170), _load_goods)
    _add_button("DRIVE TRACTOR TO SHOP", Vector2(12, 235), _deliver_to_shop)
    _add_button("SELL GOODS", Vector2(354, 235), _sell_goods)

    var help := Label.new()
    help.text = "Collect milk from the cow, eggs from chickens and crops from the field. Load the trailer, deliver it to the market and sell to earn game money."
    help.position = Vector2(14, 315)
    help.size = Vector2(660, 100)
    help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    farm_panel.add_child(help)

func _toggle_panel() -> void:
    farm_panel.visible = not farm_panel.visible

func _add_button(words: String, pos: Vector2, action: Callable) -> void:
    var button := Button.new()
    button.text = words
    button.position = pos
    button.size = Vector2(328, 54)
    button.add_theme_font_size_override("font_size", 17)
    button.pressed.connect(action)
    farm_panel.add_child(button)

func _collect_milk() -> void:
    milk += 1
    _refresh("Collected 1 milk.")

func _collect_eggs() -> void:
    eggs += 2
    _refresh("Collected 2 eggs.")

func _harvest_crops() -> void:
    crops += 3
    _refresh("Harvested 3 crop bundles.")

func _load_goods() -> void:
    if milk + eggs + crops == 0:
        _refresh("Collect milk, eggs or crops first.")
        return
    goods_loaded = true
    tractor_at_shop = false
    _refresh("Goods loaded in the tractor trailer.")

func _deliver_to_shop() -> void:
    if not goods_loaded:
        _refresh("Load the trailer first.")
        return
    if tractor_at_shop:
        _refresh("The tractor is already at the market.")
        return
    var tween := create_tween()
    tween.tween_property(tractor, "position", shop_position, 3.0)
    tween.tween_callback(_arrived_at_shop)

func _arrived_at_shop() -> void:
    tractor_at_shop = true
    _refresh("Arrived at the market. Press SELL GOODS.")

func _sell_goods() -> void:
    if not goods_loaded or not tractor_at_shop:
        _refresh("Take the loaded tractor to the market first.")
        return
    var earned := milk * 20 + eggs * 5 + crops * 10
    money += earned
    milk = 0
    eggs = 0
    crops = 0
    goods_loaded = false
    tractor_at_shop = false
    var tween := create_tween()
    tween.tween_property(tractor, "position", tractor_home, 2.5)
    _refresh("Sold goods for Rs. %d. Total money: Rs. %d" % [earned, money])

func _inventory_text() -> String:
    return "Milk: %d   Eggs: %d   Crops: %d   Money: Rs. %d" % [milk, eggs, crops, money]

func _refresh(message: String) -> void:
    status_label.text = message + "\n" + _inventory_text()

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
    var mesh := MeshInstance3D.new()
    var shape := BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    mesh.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 1.0
    mesh.material_override = material
    add_child(mesh)

func _box_child(parent: Node, pos: Vector3, size: Vector3, color: Color) -> void:
    var mesh := MeshInstance3D.new()
    var shape := BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    mesh.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    mesh.material_override = material
    parent.add_child(mesh)

func _sphere(parent: Node, pos: Vector3, size: Vector3, color: Color) -> void:
    var mesh := MeshInstance3D.new()
    var shape := SphereMesh.new()
    mesh.mesh = shape
    mesh.position = pos
    mesh.scale = size
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    mesh.material_override = material
    parent.add_child(mesh)

func _wheel(parent: Node, pos: Vector3, radius: float) -> void:
    var mesh := MeshInstance3D.new()
    var shape := CylinderMesh.new()
    shape.top_radius = radius
    shape.bottom_radius = radius
    shape.height = 0.20
    mesh.mesh = shape
    mesh.position = pos
    mesh.rotation.z = PI / 2.0
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.035, 0.035, 0.035)
    mesh.material_override = material
    parent.add_child(mesh)

func _label(pos: Vector3, words: String) -> void:
    var label := Label3D.new()
    label.text = words
    label.font_size = 30
    label.position = pos
    label.pixel_size = 0.006
    label.modulate = Color.WHITE
    add_child(label)
