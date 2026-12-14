class_name WeaponBuilder
extends RefCounted

## Modelos procedurais de arma para o arqueiro: arco recurvo élfico e aljava.
## Tudo é construído em código (malhas simples com cel shading), sem asset
## externo — o arco dourado do pacote tem 542 mil vértices e não escala.

const BOW_LENGTH := 0.56          # metade do comprimento (limb até a ponta)
const STRING_X := -0.034
const GOLD := Color(0.86, 0.66, 0.24)
const GOLD_DARK := Color(0.55, 0.36, 0.12)
const LEATHER := Color(0.22, 0.15, 0.11)

# Meia-limb do arco (x = profundidade, y = altura): reto no punho, curva para
# fora e a ponta recurvada de volta para o lado da corda.
const HALF_LIMB := [
	Vector2(0.000, 0.000),
	Vector2(0.006, 0.070),
	Vector2(0.030, 0.150),
	Vector2(0.070, 0.250),
	Vector2(0.095, 0.340),
	Vector2(0.095, 0.420),
	Vector2(0.070, 0.490),
	Vector2(0.020, 0.535),
	Vector2(-0.034, 0.560),
]

# Largura (no plano do arco) e espessura por altura normalizada 0..1.
const WIDTH_KEYS := [[0.0, 0.030], [0.16, 0.032], [0.36, 0.044], [0.56, 0.054],
	[0.74, 0.050], [0.88, 0.036], [1.0, 0.012]]
const THICK_KEYS := [[0.0, 0.022], [0.30, 0.024], [0.62, 0.018], [0.86, 0.012],
	[1.0, 0.007]]


## Arco recurvo completo, centrado no punho, com os limbos no eixo Y local e
## a corda do lado -X. O chamador gira/posiciona o nó retornado na mão.
static func build_bow(materials: Dictionary) -> Node3D:
	var gold: Material = materials["gold"]
	var grip_mat: Material = materials["grip"]
	var string_mat: Material = materials["string"]

	var root := Node3D.new()
	root.name = "Bow"

	var limb := MeshInstance3D.new()
	limb.name = "Limbs"
	limb.mesh = _build_limb_mesh()
	limb.material_override = gold
	root.add_child(limb)

	var accents := MeshInstance3D.new()
	accents.name = "Accents"
	accents.mesh = _build_limb_band_mesh()
	accents.material_override = _accent_material(grip_mat)
	root.add_child(accents)

	var grip := MeshInstance3D.new()
	grip.name = "Grip"
	var grip_mesh := CylinderMesh.new()
	grip_mesh.top_radius = 0.026
	grip_mesh.bottom_radius = 0.024
	grip_mesh.height = 0.175
	grip_mesh.radial_segments = 8
	grip_mesh.rings = 1
	grip.mesh = grip_mesh
	grip.material_override = grip_mat
	grip.position = Vector3(0.0, 0.0, 0.0)
	root.add_child(grip)

	for side in [-1.0, 1.0]:
		var ring := MeshInstance3D.new()
		ring.name = "GripRing%d" % (0 if side < 0.0 else 1)
		var ring_mesh := CylinderMesh.new()
		ring_mesh.top_radius = 0.031
		ring_mesh.bottom_radius = 0.031
		ring_mesh.height = 0.016
		ring_mesh.radial_segments = 8
		ring_mesh.rings = 1
		ring.mesh = ring_mesh
		ring.material_override = gold
		ring.position = Vector3(0.0, side * 0.092, 0.0)
		root.add_child(ring)

	var string := MeshInstance3D.new()
	string.name = "String"
	var string_mesh := CylinderMesh.new()
	string_mesh.top_radius = 0.0022
	string_mesh.bottom_radius = 0.0022
	string_mesh.height = BOW_LENGTH * 2.0
	string_mesh.radial_segments = 4
	string_mesh.rings = 1
	string.mesh = string_mesh
	string.material_override = string_mat
	string.position = Vector3(STRING_X, 0.0, 0.0)
	root.add_child(string)

	for side in [-1.0, 1.0]:
		var tip := MeshInstance3D.new()
		tip.name = "TipFlare%d" % (0 if side < 0.0 else 1)
		var tip_mesh := CylinderMesh.new()
		tip_mesh.top_radius = 0.0
		tip_mesh.bottom_radius = 0.026
		tip_mesh.height = 0.10
		tip_mesh.radial_segments = 4
		tip_mesh.rings = 1
		tip.mesh = tip_mesh
		tip.material_override = gold
		tip.position = Vector3(-0.036, side * (BOW_LENGTH - 0.005), 0.0)
		tip.rotation_degrees = Vector3(0.0, 45.0, -18.0 * side)
		tip.scale = Vector3(0.75, 1.0, 0.5)
		root.add_child(tip)

	return root


static func _accent_material(grip_mat: Material) -> Material:
	return grip_mat


## Faixa escura no meio de cada limbo, para dar o contraste de madeira do arco
## de referência. É um segundo sweep, um pouco mais estreito e deslocado.
static func _build_limb_band_mesh() -> ArrayMesh:
	var points: Array = []
	var widths: Array = []
	var thicks: Array = []
	for sample in _full_limb():
		var p: Vector2 = sample
		var t: float = absf(p.y) / BOW_LENGTH
		if t > 0.72:
			continue
		points.append(p)
		widths.append(_key(WIDTH_KEYS, t) * 0.42)
		thicks.append(_key(THICK_KEYS, t) * 1.18)
	return _sweep(points, widths, thicks)


static func _build_limb_mesh() -> ArrayMesh:
	var points: Array = []
	var widths: Array = []
	var thicks: Array = []
	for p in _full_limb():
		var t: float = absf(p.y) / BOW_LENGTH
		points.append(p)
		widths.append(_key(WIDTH_KEYS, t))
		thicks.append(_key(THICK_KEYS, t))
	return _sweep(points, widths, thicks)


static func _full_limb() -> Array:
	var half := _sample_half()
	var full: Array = []
	for i in range(half.size() - 1, 0, -1):
		var p: Vector2 = half[i]
		full.append(Vector2(p.x, -p.y))
	for p in half:
		full.append(p)
	return full


static func _sample_half() -> Array:
	var out: Array = []
	for i in range(HALF_LIMB.size() - 1):
		var p0: Vector2 = HALF_LIMB[maxi(i - 1, 0)]
		var p1: Vector2 = HALF_LIMB[i]
		var p2: Vector2 = HALF_LIMB[i + 1]
		var p3: Vector2 = HALF_LIMB[mini(i + 2, HALF_LIMB.size() - 1)]
		for s in 3:
			out.append(_catmull(p0, p1, p2, p3, float(s) / 3.0))
	out.append(HALF_LIMB[HALF_LIMB.size() - 1])
	return out


static func _catmull(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t
		+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
		+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


static func _key(keys: Array, t: float) -> float:
	var prev: Array = keys[0]
	for key in keys:
		var k: Array = key
		if t <= float(k[0]):
			var span := maxf(0.0001, float(k[0]) - float(prev[0]))
			var f := clampf((t - float(prev[0])) / span, 0.0, 1.0)
			return lerpf(float(prev[1]), float(k[1]), f)
		prev = k
	return float(prev[1])


## Varre um perfil retangular (largura x espessura) pelos pontos da curva.
## Os vértices são soltos por triângulo para o cel shading ficar facetado.
static func _sweep(points: Array, widths: Array, thicks: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for i in points.size():
		var p: Vector2 = points[i]
		var prev: Vector2 = points[maxi(i - 1, 0)]
		var next: Vector2 = points[mini(i + 1, points.size() - 1)]
		var tangent := (next - prev).normalized()
		if tangent.length_squared() < 1e-8:
			tangent = Vector2(0.0, 1.0)
		var normal := Vector2(-tangent.y, tangent.x)
		var w := float(widths[i]) * 0.5
		var th := float(thicks[i]) * 0.5
		var ring := [
			Vector3(p.x + normal.x * w, p.y + normal.y * w, th),
			Vector3(p.x + normal.x * w, p.y + normal.y * w, -th),
			Vector3(p.x - normal.x * w, p.y - normal.y * w, -th),
			Vector3(p.x - normal.x * w, p.y - normal.y * w, th),
		]
		rings.append(ring)

	for i in range(rings.size() - 1):
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		for k in 4:
			var k2 := (k + 1) % 4
			_tri(st, a[k], a[k2], b[k2])
			_tri(st, a[k], b[k2], b[k])
	# Tampos.
	var first: Array = rings[0]
	var last: Array = rings[rings.size() - 1]
	_tri(st, first[0], first[1], first[2])
	_tri(st, first[0], first[2], first[3])
	_tri(st, last[0], last[2], last[1])
	_tri(st, last[0], last[3], last[2])
	st.generate_normals()
	return st.commit()


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


## Aljava: tubo de couro com boca dourada e três flechas com penas escuras.
## Fica presa às costas; o chamador posiciona e inclina. Deliberadamente
## pequena e baixa: antes ela subia atrás da cabeça e as penas claras pareciam
## uma mão levantada.
static func build_quiver(materials: Dictionary) -> Node3D:
	var leather: Material = materials["leather"]
	var gold: Material = materials["gold"]
	var wood: Material = materials["wood"]
	var fletch: Material = materials["fletch"]

	var root := Node3D.new()
	root.name = "Quiver"

	var tube := MeshInstance3D.new()
	tube.name = "Tube"
	var tube_mesh := CylinderMesh.new()
	tube_mesh.top_radius = 0.032
	tube_mesh.bottom_radius = 0.026
	tube_mesh.height = 0.26
	tube_mesh.radial_segments = 10
	tube_mesh.rings = 1
	tube.mesh = tube_mesh
	tube.material_override = leather
	root.add_child(tube)

	var rim := MeshInstance3D.new()
	rim.name = "Rim"
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 0.036
	rim_mesh.bottom_radius = 0.034
	rim_mesh.height = 0.022
	rim_mesh.radial_segments = 10
	rim_mesh.rings = 1
	rim.mesh = rim_mesh
	rim.material_override = gold
	rim.position = Vector3(0.0, 0.122, 0.0)
	root.add_child(rim)

	var bottom := MeshInstance3D.new()
	bottom.name = "Bottom"
	var bottom_mesh := CylinderMesh.new()
	bottom_mesh.top_radius = 0.029
	bottom_mesh.bottom_radius = 0.024
	bottom_mesh.height = 0.020
	bottom_mesh.radial_segments = 10
	bottom_mesh.rings = 1
	bottom.mesh = bottom_mesh
	bottom.material_override = gold
	bottom.position = Vector3(0.0, -0.128, 0.0)
	root.add_child(bottom)

	var offsets := [Vector3(-0.013, 0.0, 0.008), Vector3(0.013, 0.0, -0.007), Vector3(0.0, 0.0, 0.013)]
	for i in offsets.size():
		var off: Vector3 = offsets[i]
		var shaft := MeshInstance3D.new()
		shaft.name = "ArrowShaft%d" % i
		var shaft_mesh := CylinderMesh.new()
		shaft_mesh.top_radius = 0.0032
		shaft_mesh.bottom_radius = 0.0032
		shaft_mesh.height = 0.31
		shaft_mesh.radial_segments = 5
		shaft_mesh.rings = 1
		shaft.mesh = shaft_mesh
		shaft.material_override = wood
		shaft.position = off + Vector3(0.0, 0.035, 0.0)
		root.add_child(shaft)

		for f in 2:
			var vane := MeshInstance3D.new()
			vane.name = "Fletch%d_%d" % [i, f]
			var vane_mesh := BoxMesh.new()
			vane_mesh.size = Vector3(0.016, 0.040, 0.003)
			vane.mesh = vane_mesh
			vane.material_override = fletch
			vane.position = off + Vector3(0.0, 0.158, 0.0)
			vane.rotation_degrees = Vector3(0.0, 90.0 * f + 30.0 * i, 0.0)
			root.add_child(vane)

	return root


## Flecha voando: aponta para -Z (o "para frente" do Node3D no look_at).
## O comprimento total é ~0,72 m; o chamador escala se precisar.
static func build_arrow(materials: Dictionary) -> Node3D:
	var gold: Material = materials["gold"]
	var wood: Material = materials["wood"]
	var fletch: Material = materials["fletch"]

	var root := Node3D.new()
	root.name = "ArrowModel"

	var shaft := MeshInstance3D.new()
	shaft.name = "Shaft"
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.006
	shaft_mesh.bottom_radius = 0.006
	shaft_mesh.height = 0.62
	shaft_mesh.radial_segments = 6
	shaft_mesh.rings = 1
	shaft.mesh = shaft_mesh
	shaft.material_override = wood
	shaft.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	root.add_child(shaft)

	var tip := MeshInstance3D.new()
	tip.name = "Tip"
	var tip_mesh := CylinderMesh.new()
	tip_mesh.top_radius = 0.0
	tip_mesh.bottom_radius = 0.022
	tip_mesh.height = 0.085
	tip_mesh.radial_segments = 4
	tip_mesh.rings = 1
	tip.mesh = tip_mesh
	tip.material_override = gold
	tip.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	tip.position = Vector3(0.0, 0.0, -0.345)
	root.add_child(tip)

	var nock := MeshInstance3D.new()
	nock.name = "Nock"
	var nock_mesh := CylinderMesh.new()
	nock_mesh.top_radius = 0.008
	nock_mesh.bottom_radius = 0.008
	nock_mesh.height = 0.025
	nock_mesh.radial_segments = 6
	nock_mesh.rings = 1
	nock.mesh = nock_mesh
	nock.material_override = gold
	nock.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	nock.position = Vector3(0.0, 0.0, 0.312)
	root.add_child(nock)

	for f in 3:
		var angle := float(f) * TAU / 3.0 + 0.5
		var vane := MeshInstance3D.new()
		vane.name = "Fletch%d" % f
		var vane_mesh := BoxMesh.new()
		vane_mesh.size = Vector3(0.046, 0.004, 0.085)
		vane.mesh = vane_mesh
		vane.material_override = fletch
		vane.position = Vector3(cos(angle) * 0.026, sin(angle) * 0.026, 0.252)
		vane.rotation.z = angle
		root.add_child(vane)

	return root
