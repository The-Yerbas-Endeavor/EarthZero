extends "res://landing_portal.gd"
## Trusted Genesis concourse. Library bays use the existing validated gateway flow.
const BAYS = [Vector3(-15,0,-18), Vector3(15,0,-18), Vector3(-15,0,7), Vector3(15,0,7)]
var bay_labels: Array[Label3D] = []
var bay_shutters: Array[MeshInstance3D] = []
var bay_blockers: Array[CollisionShape3D] = []
var departure_board: Label3D

func build_station() -> void:
	name = "GenesisStation"
	var stone := Background.surface("concrete_floor_02", 3.0)
	stone.albedo_texture = null
	stone.albedo_color = Color("bdb299")
	stone.roughness_texture = null
	stone.ao_enabled = false
	stone.normal_scale = 0.18
	stone.roughness = 0.8
	var bronze := metal("a5844f", 0.75, 0.36)
	var dark := metal("263c3a", 0.25, 0.7)
	var ceiling := StandardMaterial3D.new()
	ceiling.albedo_color = Color("244c4d")
	ceiling.roughness = 0.78
	ceiling.cull_mode = BaseMaterial3D.CULL_DISABLED
	var lamp := StandardMaterial3D.new()
	lamp.albedo_color = Color("f7dfac")
	lamp.emission_enabled = true
	lamp.emission = Color("f7dfac")
	lamp.emission_energy_multiplier = 1.8
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("718b8c")
	glass.metallic = 0.3
	glass.roughness = 0.2
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	# Monumental piers flank the open concourse; side passages preserve Lab/Vault access.
	for x in [-13.0,13.0]:
		for z in [-25.0,-13.0,1.0,13.0]:
			part(Vector3(x,0.45,z),Vector3(2.1,0.7,2.1),stone,0.06)
			solid(Vector3(x,4.3,z),Vector3(1.35,7.8,1.35),stone,0.05)
			for y in [0.9,7.5,8.0]:
				part(Vector3(x,y,z),Vector3(1.7,0.22,1.7),bronze,0.025)
			for side in [-1.0,1.0]:
				part(Vector3(x+side*0.69,4.2,z),Vector3(0.035,6.0,0.75),bronze,0.008)
		part(Vector3(x,8.2,-6),Vector3(2.0,0.65,42),stone,0.06)
		part(Vector3(x,8.6,-6),Vector3(2.15,0.12,42),bronze,0.02)
	# Elliptical barrel vault: opaque coffers and a narrow glazed crown.
	for i in range(32):
		var a := PI * float(i) / 32.0
		var b := PI * float(i+1) / 32.0
		var p := Vector3(15*cos(a),8.5+6*sin(a),0)
		var q := Vector3(15*cos(b),8.5+6*sin(b),0)
		var crown := i >= 13 and i < 19
		quad(p+Vector3(0,0,-28),q+Vector3(0,0,-28),q+Vector3(0,0,16),p+Vector3(0,0,16),glass if crown else ceiling)
		for z in [-28.0,-21.0,-14.0,-7.0,0.0,7.0,16.0]:
			beam(p+Vector3(0,-0.06,z),q+Vector3(0,-0.06,z),0.12,bronze)
		if i % 4 == 0:
			beam(p+Vector3(0,-0.05,-28),p+Vector3(0,-0.05,16),0.07,bronze)
	# Side galleries are enclosed between gates, with a clear service passage at z=-4.
	for side in [-1.0,1.0]:
		for z in [-26.0,-10.5,0.5,14.0]:
			solid(Vector3(side*16.5,4.1,z),Vector3(0.65,8.0,4.0),stone,0.04)
			part(Vector3(side*16.12,5.3,z),Vector3(0.04,4.1,2.7),glass,0.01)
			for y in [3.2,5.3,7.4]: part(Vector3(side*16.08,y,z),Vector3(0.06,0.06,2.9),bronze,0.01)
		# Continuous frieze binds the portal bays into the station, above all openings.
		part(Vector3(side*16,8.0,-6),Vector3(1.0,0.6,44),stone,0.04)
	for i in range(3,29):
		var a := PI*float(i)/32.0
		var b := PI*float(i+1)/32.0
		quad(Vector3(15*cos(a),8.5+6*sin(a),-26),Vector3(15*cos(b),8.5+6*sin(b),-26),Vector3(15*cos(b),9.5,-26),Vector3(15*cos(a),9.5,-26),ceiling)
	# End wall with tall recessed windows and a central working Frontier gateway.
	for x in [-12.0,-8.0,8.0,12.0]:
		part(Vector3(x,5.0,-26),Vector3(3.4,9.5,0.6),stone,0.06)
		part(Vector3(x,5.8,-25.65),Vector3(2.3,5.7,0.05),dark,0.02)
		part(Vector3(x,5.8,-25.60),Vector3(2.0,5.4,0.035),glass,0.01)
		for y in [3.2,5.8,8.4]: part(Vector3(x,y,-25.55),Vector3(2.2,0.06,0.07),bronze,0.01)
		part(Vector3(x,5.8,-25.55),Vector3(0.06,5.4,0.07),bronze,0.01)
	part(Vector3(0,9.8,-25.5),Vector3(30,1.3,0.9),stone,0.06)
	label("GENESIS  CENTRAL",Vector3(0,10.0,-24.99),0.009,Color("e1c797"))
	label("PLAZA  /  INTERWORLD CONCOURSE",Vector3(0,8.9,-24.98),0.0034,Color("e5dcc6"))
	# Fixed four-sided clock above the existing plaza information island.
	part(Vector3(0,1.1,9),Vector3(5.1,0.55,5.1),stone,0.09)
	part(Vector3(0,3.0,9),Vector3(0.34,3.5,0.34),bronze,0.035)
	for angle in [0.0,PI/2,PI,3*PI/2]:
		var basis := Basis(Vector3.UP,angle)
		var center := Vector3(0,4.5,9)+basis*Vector3(0,0,0.7)
		var disc := CylinderMesh.new()
		disc.top_radius = 0.9
		disc.bottom_radius = 0.9
		disc.height = 0.09
		disc.radial_segments = 48
		append_mesh(disc,Transform3D(basis*Basis(Vector3.RIGHT,PI/2),center),bronze)
		var face := CylinderMesh.new()
		face.top_radius = 0.79
		face.bottom_radius = 0.79
		face.height = 0.015
		face.radial_segments = 48
		append_mesh(face,Transform3D(basis*Basis(Vector3.RIGHT,PI/2),center+basis*Vector3(0,0,0.06)),stone)
		for tick in range(12):
			var angle_tick := TAU*float(tick)/12.0
			var radial := Vector3(sin(angle_tick),cos(angle_tick),0)
			beam(center+basis*(radial*0.62+Vector3(0,0,0.08)),center+basis*(radial*0.73+Vector3(0,0,0.08)),0.025,bronze)
		beam(center+basis*Vector3(0,0,0.1),center+basis*Vector3(-0.28,0.16,0.1),0.05,dark)
		beam(center+basis*Vector3(0,0,0.11),center+basis*Vector3(0.50,0.29,0.11),0.035,dark)
	# Floor strips make the north gate and side bays legible without floating markers.
	for x in [-11.0,-3.8,3.8,11.0]: part(Vector3(x,0.116,-6),Vector3(0.045,0.015,41),bronze,0.004)
	for z in [-24.0,-12.0,0.0,12.0]: part(Vector3(0,0.117,z),Vector3(25,0.012,0.04),bronze,0.003)
	for index in range(BAYS.size()): build_bay(index,stone,bronze,dark,lamp)
	# Departure board above the central gate, readable from the concourse.
	part(Vector3(0,7.7,-22.8),Vector3(8.1,1.4,0.2),dark,0.04)
	departure_board = label("01  FRONTIER    /    READY\n02–05  PRIVATE WORLDS    /    UNASSIGNED",Vector3(0,7.7,-22.68),0.0036,Color("eddbb5"))
	for z in [-18.0,-5.0,9.0]:
		part(Vector3(0,10.5,z),Vector3(5,0.10,0.25),lamp,0.025)
		var light := SpotLight3D.new()
		light.position = Vector3(0,10.3,z)
		light.rotation_degrees.x = -90
		light.spot_range = 18
		light.spot_angle = 72
		light.light_color = Color("ffe2b7")
		light.light_energy = 3.2
		light.shadow_enabled = false
		add_child(light)
	flush_batches()
	builder.free()
	builder = null

func build_bay(index: int, stone: Material, bronze: Material, dark: Material, lamp: Material) -> void:
	var at: Vector3 = BAYS[index]
	var yaw := PI/2 if at.x < 0 else -PI/2
	var basis := Basis(Vector3.UP,yaw)
	for side in [-1.0,1.0]:
		var column := at+basis*Vector3(side*2.3,2.8,0)
		solid(column,Vector3(0.8,5.6,0.8),stone,0.06)
		part(at+basis*Vector3(side*2.0,2.8,0.45),Vector3(0.08,4.5,0.08),lamp,0.012)
	append_mesh(builder.beveled_box(Vector3(5.5,0.8,0.9),0.06),Transform3D(basis,at+Vector3(0,5.5,0)),bronze)
	var sign := label("%02d   UNASSIGNED" % (index+2),at+Vector3(0,5.5,0)+basis*Vector3(0,0,0.47),0.0034,Color("f3dfb6"))
	sign.rotation.y = yaw
	bay_labels.append(sign)
	var shutter := MeshInstance3D.new()
	shutter.mesh = builder.beveled_box(Vector3(3.8,4.9,0.08),0.02)
	shutter.material_override = dark
	shutter.transform = Transform3D(basis,at+Vector3(0,2.6,0))
	add_child(shutter)
	bay_shutters.append(shutter)
	var body := StaticBody3D.new()
	body.transform = shutter.transform
	var blocker := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.8,4.9,0.08)
	blocker.shape = shape
	body.add_child(blocker)
	add_child(body)
	bay_blockers.append(blocker)
	label("PRIVATE WORLD BAY",at+Vector3(0,6.3,0)+basis*Vector3(0,0,0.5),0.0024,Color("b8b7a4")).rotation.y = yaw

func bind_worlds(destinations: Array) -> Array:
	var locals: Array = destinations.filter(func(d): return d.get("source","") == "Private library")
	locals.sort_custom(func(a,b): return a["world_id"] < b["world_id"])
	var links: Array = []
	for i in range(BAYS.size()):
		var active := i < locals.size()
		bay_shutters[i].visible = not active
		bay_blockers[i].set_deferred("disabled",active)
		bay_labels[i].text = "%02d   %s" % [i+2,str(locals[i]["name"]).replace("\n"," ").left(24) if active else "UNASSIGNED"]
		if active:
			var at: Vector3 = BAYS[i]+Vector3(2 if BAYS[i].x < 0 else -2,1,0)
			links.append({"capability":"gateway.travel","version":1,"position":[at.x,at.y,at.z],"name":"Portal to "+str(locals[i]["name"]).left(40),"destination":locals[i]["world_id"]})
	departure_board.text = "01  FRONTIER    /    READY\n02–05  PRIVATE WORLDS    /    %d ASSIGNED\nUSE A GATE TO VIEW ALL DESTINATIONS" % mini(locals.size(),4)
	return links

func label(text_value: String, at: Vector3, scale_value: float, color: Color) -> Label3D:
	var node := Label3D.new()
	node.text = text_value
	node.position = at
	node.font_size = 64
	node.pixel_size = scale_value
	node.outline_size = 0
	node.modulate = color
	node.no_depth_test = false
	add_child(node)
	return node

func solid(at: Vector3, size: Vector3, mat: Material, bevel: float) -> void:
	part(at,size,mat,bevel)
	var body := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.position = at
	body.add_child(collision)
	add_child(body)

func beam(a: Vector3, b: Vector3, width: float, mat: Material) -> void:
	var middle := (a+b)*0.5
	var transform := Transform3D(Basis.IDENTITY,middle).looking_at(b,Vector3.UP if absf((b-a).normalized().dot(Vector3.UP)) < 0.99 else Vector3.RIGHT)
	append_mesh(builder.beveled_box(Vector3(width,width,a.distance_to(b)+width),width*0.15),transform,mat)

func quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,mat: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [c,b,a,d,c,a]: tool.add_vertex(p)
	tool.generate_normals()
	append_mesh(tool.commit(),Transform3D.IDENTITY,mat)
