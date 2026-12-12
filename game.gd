extends Node3D

const ROAD_LENGTH := 900.0
var car: Node3D
var speed := 0.0
var distance := 0.0
var hud_label: Label
var status_label: Label
var left_btn: Button
var right_btn: Button
var gas_btn: Button
var brake_btn: Button
var fuel_btn: Button
var charge_btn: Button
var battery := 100.0
var near_charger := false
var steer_touch := 0.0
var gas_touch := false
var brake_touch := false
var fuel := 100.0
var near_pump := false
var selected_vehicle := "TATA TIAGO EV"
var selection_layer: CanvasLayer
var selection_panel: Panel
var vehicle_buttons: Array[Button] = []
var game_started := false

func _ready():
    _build_world()
    _build_car()
    _build_ui()
    _build_vehicle_selection()
add_child(preload("res://farming_system.gd").new())

func _build_world():
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.sky.sky_material = ProceduralSkyMaterial.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.72, 0.76, 0.80)
    e.ambient_light_energy = 0.7
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_energy = 1.15
    add_child(sun)

    # Rural paved road, based on the supplied Lodhachua-Champatipur references.
    _box(self, Vector3(0,-0.18,-ROAD_LENGTH/2), Vector3(9,0.35,ROAD_LENGTH), Color(0.25,0.26,0.25))
    _box(self, Vector3(0,-0.36,-ROAD_LENGTH/2), Vector3(90,0.25,ROAD_LENGTH), Color(0.48,0.43,0.31))
    for z in range(0, -901, -18):
        _box(self, Vector3(0,0.006,z-9), Vector3(0.13,0.018,7), Color(0.88,0.86,0.72))
    for side in [-1,1]:
        _box(self, Vector3(side*4.55,-0.02,-ROAD_LENGTH/2), Vector3(0.12,0.06,ROAD_LENGTH), Color(0.82,0.80,0.68))
    # Trees, shrubs, utility poles and village buildings
    var rng := RandomNumberGenerator.new()
    rng.seed = 1407
    for z in range(-8,-890,-17):
        for side in [-1,1]:
            var x = side * rng.randf_range(7.5,15.0)
            if rng.randf() < 0.78:
                _tree(Vector3(x,0,z+rng.randf_range(-5,5)), rng.randf_range(0.8,1.35))
            if z % 68 == 0:
                _pole(Vector3(side*6.7,0,z-4))
            if z % 119 == 0 and rng.randf() < 0.8:
                _house(Vector3(side*rng.randf_range(12,19),0,z-10),rng)
    # Starting village sign
    _sign(Vector3(-6,0,-14),"LODHACHUA")
    # Mid-route marker
    _sign(Vector3(6,0,-ROAD_LENGTH*0.52),"CHAMPATIPUR")
    # Finish arch
    _finish_gate(Vector3(0,0,-ROAD_LENGTH+22))
    _build_vehicles_and_pump()


func _build_vehicles_and_pump():
    # Roadside vehicles use simple original procedural meshes (no downloaded assets).
    _make_car_model(Vector3(-7.8,0,-105), "TATA TIAGO EV", Color(0.92,0.93,0.91), Vector3(1.85,0.72,3.45), 1.0)
    _make_car_model(Vector3(8.0,0,-205), "WAGONR", Color(0.94,0.94,0.91), Vector3(1.8,0.72,3.25), 1.15)
    _make_bike_model(Vector3(-7.2,0,-300), "PULSAR 125", Color(0.78,0.12,0.10))
    _make_bike_model(Vector3(7.4,0,-360), "DISCOVER", Color(0.08,0.22,0.78))
    _make_truck_model(Vector3(-8.0,0,-535), "TATA ACE", Color(0.18,0.48,0.25))
    _make_petrol_pump(Vector3(10.5,0,-450))
    # Five electric vehicle models displayed along the route
    _make_car_model(Vector3(-8.0,0,-610), "TATA NEXON EV", Color(0.12,0.42,0.72), Vector3(1.9,0.75,3.6), 1.0)
    _make_car_model(Vector3(8.0,0,-660), "TATA PUNCH EV", Color(0.20,0.52,0.42), Vector3(1.85,0.75,3.45), 1.0)
    _make_car_model(Vector3(-8.0,0,-710), "MG COMET EV", Color(0.72,0.25,0.22), Vector3(1.75,0.72,2.8), 1.0)
    _make_car_model(Vector3(8.0,0,-760), "MAHINDRA XUV400 EV", Color(0.25,0.30,0.62), Vector3(1.95,0.78,3.7), 1.0)
    _make_car_model(Vector3(-8.0,0,-810), "TATA TIAGO EV", Color(0.92,0.93,0.91), Vector3(1.85,0.72,3.45), 1.0)
    _make_car_model(Vector3(8.0,0,-850), "TESLA CYBERTRUCK", Color(0.62,0.65,0.68), Vector3(2.15,0.95,4.2), 0.9)
    _make_ev_charging_station(Vector3(7.5,0,-450))

func _make_car_model(pos: Vector3, title: String, body_color: Color, dims: Vector3, cabin_scale: float):
    var root := Node3D.new()
    root.position = pos
    add_child(root)
    _box(root, Vector3(0,0.62,0), dims, body_color)
    _box(root, Vector3(0,1.18,-0.12), Vector3(dims.x*0.78,0.78*cabin_scale,dims.z*0.48), Color(0.16,0.23,0.28))
    _box(root, Vector3(0,1.18,0.68), Vector3(dims.x*0.72,0.48,0.045), Color(0.48,0.68,0.78))
    for x in [-1,1]:
        for z in [-1,1]:
            var wh := MeshInstance3D.new()
            var wm := CylinderMesh.new()
            wm.top_radius=0.34; wm.bottom_radius=0.34; wm.height=0.20
            wh.mesh=wm; wh.rotation.z=PI/2
            wh.position=Vector3(x*(dims.x*0.51),0.36,z*(dims.z*0.31))
            var mat := StandardMaterial3D.new(); mat.albedo_color=Color(0.035,0.035,0.035)
            wh.material_override=mat; root.add_child(wh)
    _vehicle_label(root,title)

func _make_bike_model(pos: Vector3, title: String, body_color: Color):
    var root := Node3D.new(); root.position=pos; root.rotation.y=PI/2; add_child(root)
    for z in [-0.78,0.78]:
        var wheel := MeshInstance3D.new(); var tor := TorusMesh.new()
        tor.inner_radius=0.20; tor.outer_radius=0.28
        wheel.mesh=tor; wheel.position=Vector3(0,0.30,z); wheel.rotation.x=PI/2
        var wm:=StandardMaterial3D.new(); wm.albedo_color=Color(0.025,0.025,0.025); wheel.material_override=wm; root.add_child(wheel)
    _box(root,Vector3(0,0.78,0),Vector3(0.34,0.30,0.82),body_color)
    _box(root,Vector3(0,1.03,-0.12),Vector3(0.36,0.12,0.40),Color(0.08,0.08,0.08))
    _cylinder(root,Vector3(0,0.88,0.53),0.045,0.68,Color(0.55,0.55,0.55))
    _vehicle_label(root,title)

func _make_truck_model(pos: Vector3, title: String, body_color: Color):
    var root:=Node3D.new(); root.position=pos; add_child(root)
    _box(root,Vector3(0,0.68,0),Vector3(1.9,0.72,3.0),body_color)
    _box(root,Vector3(0,1.28,0.78),Vector3(1.65,0.95,1.25),Color(0.18,0.30,0.20))
    _box(root,Vector3(0,1.35,1.42),Vector3(1.30,0.48,0.04),Color(0.48,0.68,0.78))
    for x in [-1,1]:
        for z in [-0.9,0.95]:
            var wh:=MeshInstance3D.new(); var cm:=CylinderMesh.new()
            cm.top_radius=0.34; cm.bottom_radius=0.34; cm.height=0.22
            wh.mesh=cm; wh.rotation.z=PI/2; wh.position=Vector3(x,0.35,z)
            var mat:=StandardMaterial3D.new(); mat.albedo_color=Color(0.03,0.03,0.03); wh.material_override=mat; root.add_child(wh)
    _vehicle_label(root,title)

func _vehicle_label(root: Node3D, title: String):
    var label:=Label3D.new(); label.text=title; label.font_size=26
    label.position=Vector3(0,2.05,0); label.pixel_size=0.004; label.modulate=Color.WHITE
    root.add_child(label)

func _make_ev_charging_station(pos: Vector3):
    var station:=Node3D.new()
    station.position=pos
    add_child(station)
    _box(station,Vector3(0,0.08,0),Vector3(5.0,0.16,4.0),Color(0.20,0.22,0.23))
    _box(station,Vector3(0,1.35,0),Vector3(0.85,2.5,0.55),Color(0.08,0.48,0.78))
    _box(station,Vector3(0,2.05,0.30),Vector3(0.56,0.42,0.05),Color(0.04,0.08,0.10))
    _box(station,Vector3(0,0.22,0.0),Vector3(0.10,0.10,0.10),Color(0.08,0.08,0.08))
    var cable:=_cylinder(station,Vector3(0.48,1.0,0.15),0.035,1.5,Color(0.025,0.025,0.025))
    var sign:=Label3D.new()
    sign.text="EV CHARGING"
    sign.font_size=42
    sign.position=Vector3(0,2.9,0)
    sign.pixel_size=0.008
    sign.modulate=Color.WHITE
    station.add_child(sign)

func _make_petrol_pump(pos: Vector3):
    var station:=Node3D.new(); station.position=pos; add_child(station)
    _box(station,Vector3(0,0.06,0),Vector3(12,0.12,10),Color(0.48,0.47,0.40))
    _box(station,Vector3(0,3.15,-1.0),Vector3(9.0,0.35,5.8),Color(0.82,0.12,0.10))
    for x in [-3.0,3.0]:
        _box(station,Vector3(x,1.65,-1.0),Vector3(0.22,3.0,0.22),Color(0.88,0.84,0.72))
    for x in [-2.3,0,2.3]:
        _box(station,Vector3(x,0.95,1.2),Vector3(0.85,1.7,0.72),Color(0.90,0.90,0.86))
        _box(station,Vector3(x,1.30,1.58),Vector3(0.55,0.38,0.04),Color(0.05,0.12,0.15))
    var sign:=Label3D.new(); sign.text="PETROL PUMP"; sign.font_size=54
    sign.position=Vector3(0,3.55,-1.0); sign.pixel_size=0.009; sign.modulate=Color.WHITE
    station.add_child(sign)

func _box(parent: Node, pos: Vector3, size: Vector3, color: Color):
    var body := StaticBody3D.new()
    body.position = pos
    parent.add_child(body)
    var mesh := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mesh.mesh = bm
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 1.0
    mesh.material_override = mat
    body.add_child(mesh)
    var col := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    col.shape = shape
    body.add_child(col)
    return body

func _tree(pos: Vector3, scale_v: float):
    var root := Node3D.new()
    root.position = pos
    root.scale = Vector3.ONE*scale_v
    add_child(root)
    _cylinder(root,Vector3(0,1.5,0),0.22,3.0,Color(0.28,0.16,0.09))
    var crown := MeshInstance3D.new()
    var m := SphereMesh.new()
    m.radius = 1.65
    m.height = 3.1
    crown.mesh = m
    crown.position = Vector3(0,3.8,0)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12,0.30,0.12)
    mat.roughness = 1
    crown.material_override = mat
    root.add_child(crown)

func _cylinder(parent: Node, pos: Vector3, radius: float, height: float, color: Color):
    var mesh := MeshInstance3D.new()
    var cm := CylinderMesh.new()
    cm.top_radius = radius
    cm.bottom_radius = radius
    cm.height = height
    mesh.mesh = cm
    mesh.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material_override = mat
    parent.add_child(mesh)

func _pole(pos: Vector3):
    var p := Node3D.new()
    p.position = pos
    add_child(p)
    _cylinder(p,Vector3(0,3.4,0),0.10,6.8,Color(0.25,0.22,0.18))
    _box(p,Vector3(0,6.5,0),Vector3(2.2,0.09,0.09),Color(0.17,0.16,0.14))

func _house(pos: Vector3, rng: RandomNumberGenerator):
    var w=rng.randf_range(4.0,7.0)
    var h=rng.randf_range(2.8,4.0)
    var d=rng.randf_range(4.0,7.0)
    var wall=[Color(0.72,0.57,0.40),Color(0.70,0.68,0.55),Color(0.48,0.63,0.58)][rng.randi_range(0,2)]
    _box(self,pos+Vector3(0,h/2,0),Vector3(w,h,d),wall)
    _box(self,pos+Vector3(0,h+0.22,0),Vector3(w+0.5,0.4,d+0.5),Color(0.27,0.22,0.18))
    _box(self,pos+Vector3(0,1.0,d/2+0.025),Vector3(0.8,2.0,0.06),Color(0.22,0.16,0.11))

func _sign(pos: Vector3, words: String):
    var post := Node3D.new()
    post.position = pos
    add_child(post)
    _cylinder(post,Vector3(0,1.2,0),0.08,2.4,Color(0.25,0.22,0.17))
    var board := _box(post,Vector3(0,2.55,0),Vector3(3.4,0.85,0.18),Color(0.05,0.30,0.18))
    var label := Label3D.new()
    label.text = words
    label.font_size = 46
    label.position = Vector3(0,2.55,0.11)
    label.pixel_size = 0.006
    label.modulate = Color.WHITE
    post.add_child(label)

func _finish_gate(pos: Vector3):
    var g := Node3D.new()
    g.position = pos
    add_child(g)
    for x in [-4.2,4.2]:
        _box(g,Vector3(x,2.0,0),Vector3(0.65,4.0,0.7),Color(0.78,0.72,0.58))
    _box(g,Vector3(0,4.1,0),Vector3(9.1,0.8,0.8),Color(0.48,0.16,0.12))
    var l := Label3D.new()
    l.text = "CHAMPATIPUR"
    l.font_size = 64
    l.position = Vector3(0,4.15,0.48)
    l.pixel_size = 0.009
    l.modulate = Color.WHITE
    g.add_child(l)

func _build_car():
    car = Node3D.new()
    car.position = Vector3(0,0.25,-5)
    add_child(car)
    _build_player_vehicle_visual()
    var cam := Camera3D.new()
    cam.position=Vector3(0,5.2,10.5)
    cam.rotation_degrees=Vector3(-18,0,0)
    cam.current=true
    car.add_child(cam)

func _clear_player_visual():
    for child in car.get_children():
        if child is MeshInstance3D or child is StaticBody3D:
            child.queue_free()

func _build_player_vehicle_visual():
    _clear_player_visual()
    if selected_vehicle == "PULSAR 125" or selected_vehicle == "DISCOVER":
        var bike_color := Color(0.78,0.12,0.10) if selected_vehicle == "PULSAR 125" else Color(0.08,0.22,0.78)
        for z in [-0.78,0.78]:
            var wheel := MeshInstance3D.new()
            var tor := TorusMesh.new()
            tor.inner_radius=0.20
            tor.outer_radius=0.28
            wheel.mesh=tor
            wheel.position=Vector3(0,0.30,z)
            wheel.rotation.x=PI/2
            var wm:=StandardMaterial3D.new()
            wm.albedo_color=Color(0.025,0.025,0.025)
            wheel.material_override=wm
            car.add_child(wheel)
        _box(car,Vector3(0,0.78,0),Vector3(0.34,0.30,0.82),bike_color)
        _box(car,Vector3(0,1.03,-0.12),Vector3(0.36,0.12,0.40),Color(0.08,0.08,0.08))
        _cylinder(car,Vector3(0,0.88,0.53),0.045,0.68,Color(0.55,0.55,0.55))
    elif selected_vehicle == "TATA ACE":
        _box(car,Vector3(0,0.62,-0.25),Vector3(1.9,0.72,3.0),Color(0.18,0.48,0.25))
        _box(car,Vector3(0,1.25,0.78),Vector3(1.65,0.95,1.25),Color(0.18,0.30,0.20))
        _box(car,Vector3(0,1.32,1.42),Vector3(1.30,0.48,0.04),Color(0.48,0.68,0.78))
        _player_wheels(0.34,0.9,1.0)
    elif selected_vehicle == "TESLA CYBERTRUCK":
        # Original low-poly angular stainless-steel pickup silhouette
        var silver := Color(0.62,0.65,0.68)
        _box(car,Vector3(0,0.66,-0.05),Vector3(2.12,0.82,4.05),silver)
        _box(car,Vector3(0,1.27,-0.58),Vector3(2.02,0.92,2.05),silver)
        _box(car,Vector3(0,1.58,0.78),Vector3(1.98,0.78,1.65),silver)
        _box(car,Vector3(0,1.55,1.63),Vector3(1.72,0.62,0.06),Color(0.12,0.14,0.16))
        _box(car,Vector3(0,1.65,-1.62),Vector3(1.95,0.46,0.62),silver)
        _box(car,Vector3(0,1.12,-0.58),Vector3(1.76,0.04,1.45),Color(0.12,0.17,0.20))
        _player_wheels(0.36,1.12,1.30)
    else:
        var body_color := Color(0.92,0.93,0.91)
        var dims := Vector3(1.85,0.72,3.45)
        if selected_vehicle == "WAGONR":
            dims=Vector3(1.8,0.72,3.25)
        elif selected_vehicle == "TATA NEXON EV":
            body_color=Color(0.12,0.42,0.72)
            dims=Vector3(1.9,0.75,3.6)
        elif selected_vehicle == "TATA PUNCH EV":
            body_color=Color(0.20,0.52,0.42)
            dims=Vector3(1.85,0.75,3.45)
        elif selected_vehicle == "MG COMET EV":
            body_color=Color(0.72,0.25,0.22)
            dims=Vector3(1.75,0.72,2.8)
        elif selected_vehicle == "MAHINDRA XUV400 EV":
            body_color=Color(0.25,0.30,0.62)
            dims=Vector3(1.95,0.78,3.7)
        _box(car,Vector3(0,0.62,0),dims,body_color)
        _box(car,Vector3(0,1.18,-0.12),Vector3(dims.x*0.78,0.78, dims.z*0.48),Color(0.16,0.23,0.28))
        _box(car,Vector3(0,1.18,0.68),Vector3(dims.x*0.72,0.48,0.045),Color(0.48,0.68,0.78))
        _player_wheels(0.36,dims.x*0.51,dims.z*0.31)

func _player_wheels(y: float, x_offset: float, z_offset: float):
    for x in [-1,1]:
        for z in [-1,1]:
            var wh:=MeshInstance3D.new()
            var cm:=CylinderMesh.new()
            cm.top_radius=0.34
            cm.bottom_radius=0.34
            cm.height=0.20
            wh.mesh=cm
            wh.rotation.z=PI/2
            wh.position=Vector3(x*x_offset,y,z*z_offset)
            var mat:=StandardMaterial3D.new()
            mat.albedo_color=Color(0.035,0.035,0.035)
            wh.material_override=mat
            car.add_child(wh)

func _build_vehicle_selection():
    selection_layer=CanvasLayer.new()
    add_child(selection_layer)
    var shade:=ColorRect.new()
    shade.color=Color(0.015,0.025,0.04,0.92)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    selection_layer.add_child(shade)
    selection_panel=Panel.new()
    selection_panel.position=Vector2(12,8)
    selection_panel.size=Vector2(776,344)
    selection_layer.add_child(selection_panel)
    var title:=Label.new()
    title.text="LOD HACHUA - CHAMPATIPUR DRIVE"
    title.position=Vector2(14,6)
    title.add_theme_font_size_override("font_size",18)
    selection_panel.add_child(title)
    var subtitle:=Label.new()
    subtitle.text="SELECT YOUR VEHICLE"
    subtitle.position=Vector2(14,30)
    subtitle.add_theme_font_size_override("font_size",15)
    selection_panel.add_child(subtitle)
    var names=["TATA TIAGO EV  |  WHITE","WAGONR  |  WHITE","PULSAR 125  |  RED","DISCOVER  |  BLUE","TATA ACE  |  GREEN","TATA NEXON EV  |  BLUE","TATA PUNCH EV  |  GREEN","MG COMET EV  |  RED","MAHINDRA XUV400 EV  |  BLUE","TESLA CYBERTRUCK  |  SILVER"]
    var ids=["TATA TIAGO EV","WAGONR","PULSAR 125","DISCOVER","TATA ACE","TATA NEXON EV","TATA PUNCH EV","MG COMET EV","MAHINDRA XUV400 EV","TESLA CYBERTRUCK"]
    for i in range(ids.size()):
        var b:=Button.new()
        b.text=names[i]
        b.position=Vector2(14,55+i*24)
        b.size=Vector2(730,22)
        b.add_theme_font_size_override("font_size",14)
        b.pressed.connect(_select_vehicle.bind(ids[i]))
        selection_panel.add_child(b)
        vehicle_buttons.append(b)
    var start_btn:=Button.new()
    start_btn.text="START DRIVE"
    start_btn.position=Vector2(245,300)
    start_btn.size=Vector2(250,32)
    start_btn.add_theme_font_size_override("font_size",18)
    start_btn.pressed.connect(_start_drive)
    selection_panel.add_child(start_btn)
    _select_vehicle(selected_vehicle)

func _select_vehicle(vehicle_id: String):
    selected_vehicle=vehicle_id
    for i in range(vehicle_buttons.size()):
        vehicle_buttons[i].modulate=Color(0.72,1.0,0.72) if vehicle_buttons[i].text.begins_with(vehicle_id) else Color.WHITE
    _build_player_vehicle_visual()

func _start_drive():
    game_started=true
    selection_layer.visible=false

func _build_ui():
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := ColorRect.new()
    panel.color=Color(0.02,0.03,0.04,0.65)
    panel.position=Vector2(12,12)
    panel.size=Vector2(340,84)
    layer.add_child(panel)
    hud_label=Label.new()
    hud_label.position=Vector2(28,20)
    hud_label.add_theme_font_size_override("font_size",24)
    hud_label.text="LODHACHUA  →  CHAMPATIPUR"
    panel.add_child(hud_label)
    status_label=Label.new()
    status_label.position=Vector2(28,55)
    status_label.add_theme_font_size_override("font_size",19)
    status_label.text="Speed: 0 km/h"
    panel.add_child(status_label)
    left_btn=_button(layer,"◀",Vector2(24,-115),Vector2(100,90))
    right_btn=_button(layer,"▶",Vector2(140,-115),Vector2(100,90))
    gas_btn=_button(layer,"ACCEL",Vector2(-130,-115),Vector2(115,90),true)
    brake_btn=_button(layer,"BRAKE",Vector2(-260,-115),Vector2(115,90),true)
    left_btn.button_down.connect(func(): steer_touch=-1.0)
    left_btn.button_up.connect(func(): if steer_touch<0: steer_touch=0.0)
    right_btn.button_down.connect(func(): steer_touch=1.0)
    right_btn.button_up.connect(func(): if steer_touch>0: steer_touch=0.0)
    gas_btn.button_down.connect(func(): gas_touch=true)
    gas_btn.button_up.connect(func(): gas_touch=false)
    brake_btn.button_down.connect(func(): brake_touch=true)
    brake_btn.button_up.connect(func(): brake_touch=false)
    fuel_btn = _button(layer, "REFUEL", Vector2(-190,-225), Vector2(170,72), true)
    fuel_btn.visible = false
    fuel_btn.pressed.connect(_refuel_at_pump)
    charge_btn = _button(layer, "CHARGE EV", Vector2(-190,-305), Vector2(190,72), true)
    charge_btn.visible = false
    charge_btn.pressed.connect(_charge_ev)

func _button(layer: CanvasLayer, words: String, offset: Vector2, sz: Vector2, right_side:=false) -> Button:
    var b := Button.new()
    b.text=words
    b.size=sz
    b.anchor_left=1.0 if right_side else 0.0
    b.anchor_right=1.0 if right_side else 0.0
    b.anchor_top=1.0
    b.anchor_bottom=1.0
    b.position=offset
    b.add_theme_font_size_override("font_size",23)
    layer.add_child(b)
    return b

func _is_ev_vehicle() -> bool:
    return selected_vehicle in ["TATA TIAGO EV","TATA NEXON EV","TATA PUNCH EV","MG COMET EV","MAHINDRA XUV400 EV","TESLA CYBERTRUCK"]

func _process(delta):
    if not game_started:
        return
    var steer = steer_touch
    if Input.is_action_pressed("steer_left"): steer -= 1.0
    if Input.is_action_pressed("steer_right"): steer += 1.0
    var accel = Input.is_action_pressed("accelerate") or gas_touch
    var braking = Input.is_action_pressed("brake") or brake_touch
    var energy_available = battery > 0.0 if _is_ev_vehicle() else fuel > 0.0
    if accel and energy_available: speed=min(speed+24.0*delta,105.0)
    else: speed=max(speed-8.0*delta,0.0)
    if braking: speed=max(speed-42.0*delta,0.0)
    if speed > 0.0:
        if _is_ev_vehicle():
            battery = max(battery - (speed / 105.0) * 1.0 * delta, 0.0)
        else:
            fuel = max(fuel - (speed / 105.0) * 1.15 * delta, 0.0)
    car.position.x=clamp(car.position.x+steer*5.0*delta,-3.1,3.1)

    # FIX: Keep the world and road stationary. Move the car forward along -Z.
    # The camera is attached to the car, so it follows naturally in third person.
    if distance < ROAD_LENGTH - 22.0:
        car.position.z -= speed * delta * 0.30
    else:
        car.position.z = -(ROAD_LENGTH - 22.0) - 5.0
        speed = 0.0

    distance = clamp(-car.position.z - 5.0, 0.0, ROAD_LENGTH - 22.0)
    # Refuelling is available only when stopped beside the roadside pump.
    near_pump = abs(car.position.z - (-450.0)) < 13.0 and abs(car.position.x - 3.0) < 6.5
    near_charger = abs(car.position.z - (-450.0)) < 13.0 and abs(car.position.x - 3.0) < 6.5
    fuel_btn.visible = (not _is_ev_vehicle()) and near_pump and speed <= 1.0 and fuel < 100.0
    charge_btn.visible = _is_ev_vehicle() and near_charger and speed <= 1.0 and battery < 100.0
    status_label.text="Speed: %d km/h   Distance: %d m   Fuel: %d%%   EV: %d%%" % [int(speed),int(distance),int(battery if _is_ev_vehicle() else fuel),int(battery)]
    if (_is_ev_vehicle() and battery <= 0.0) or ((not _is_ev_vehicle()) and fuel <= 0.0):
        speed = 0.0
        hud_label.text = "LOW ENERGY - STOP AT THE RIGHT STATION"
    elif near_pump:
        hud_label.text = "PETROL PUMP - STOP TO REFUEL"
    if distance > ROAD_LENGTH*0.75:
        hud_label.text="APPROACHING CHAMPATIPUR"
    if distance >= ROAD_LENGTH - 27.0:
        speed=0.0
        hud_label.text="WELCOME TO CHAMPATIPUR!"


func _refuel_at_pump():
    if near_pump and speed <= 1.0:
        fuel = 100.0
        hud_label.text = "FUEL FULL - SAFE DRIVE!"

func _charge_ev():
    if near_charger and speed <= 1.0 and _is_ev_vehicle():
        battery = 100.0
        hud_label.text = "EV BATTERY FULL - READY TO DRIVE!"
