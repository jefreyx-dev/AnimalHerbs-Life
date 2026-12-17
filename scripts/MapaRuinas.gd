extends Node3D
## Mapa "Ruinas do Aqueduto" montado em blocos pintados com as 11 texturas.
## Planta de referencia: docs/desenvolvimento/design/mapas/2026-12-14-planta-ruinas-conceito.md
## Sitio 64 x 36 m. Coordenadas da planta: x 0..64 (oeste->leste), y 0..36 (norte->sul).
## No Godot: X = x - 32, Z = y - 18, Y = cota do nivel.
## Niveis: N2 +2,80 (y 0..12), N1 +1,20 (y 12..24), N0 0,00 (y 24..36).
## Cena de previa/blockout: abrir scenes/MapaRuinas.tscn e rodar com F6.
## Ainda NAO esta ligada a cena principal (Main.tscn).

const TEX_DIR := "res://assets/textures/mapa_ruinas/"
const SPR_DIR := "res://assets/sprites/mapa_ruinas/"
const TEXTURAS: Array[String] = [
	"solo", "grama", "musgo", "pedra", "fundo_riacho", "parede",
	"muro_pedra", "plataforma", "listras", "plantas", "manchas",
]

@export var incluir_ambiente_proprio: bool = true

var _materiais: Dictionary = {}


func _ready() -> void:
	if incluir_ambiente_proprio:
		_montar_ambiente()
	_montar_niveis()
	_montar_caminhos()
	_montar_agua()
	_montar_muros_e_acessos()
	_montar_construcoes()
	_montar_vegetacao_e_rochas()
	_montar_objetos()
	print("MAPA RUINAS pronto: 64x36 m, niveis N0/N1/N2")


## Retorna a cota Y do terreno na coordenada de mundo (X, Z).
func cota_em(_mundo_x: float, mundo_z: float) -> float:
	var y_planta := mundo_z + 18.0
	if y_planta < 12.0:
		return 2.8
	if y_planta < 24.0:
		return 1.2
	return 0.0


# ---------------------------------------------------------------- materiais
func _material(textura: String, repeticao: Vector2, triplanar: bool = false) -> StandardMaterial3D:
	var chave := "%s|%s|%s" % [textura, repeticao, triplanar]
	if _materiais.has(chave):
		return _materiais[chave]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(TEX_DIR + textura + ".png")
	mat.texture_repeat = true
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if triplanar:
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(repeticao.x, repeticao.y, repeticao.x)
	else:
		mat.uv1_scale = Vector3(repeticao.x, repeticao.y, 1.0)
	mat.roughness = 0.95
	_materiais[chave] = mat
	return mat


func _material_cor(cor: Color, alfa: float = 1.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(cor.r, cor.g, cor.b, alfa)
	mat.roughness = 0.9
	if alfa < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


# ------------------------------------------------------------------ blocos
## Bloco (caixa) pintado com textura. x/y = canto noroeste na planta (m),
## largura/profundidade em metros, topo = cota do topo do bloco (m).
func _bloco(nome: String, x: float, y: float, largura: float, profundidade: float,
		topo: float, altura: float, textura: String, com_colisao: bool = true) -> StaticBody3D:
	var corpo := StaticBody3D.new()
	corpo.name = nome
	corpo.position = Vector3(x + largura / 2.0 - 32.0, topo - altura / 2.0, y + profundidade / 2.0 - 18.0)
	var malha := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(largura, altura, profundidade)
	# 1 repeticao da textura a cada 4 m em qualquer face (triplanar mundial)
	caixa.material = _material(textura, Vector2(0.25, 0.25), true)
	malha.mesh = caixa
	corpo.add_child(malha)
	if com_colisao:
		var col := CollisionShape3D.new()
		var forma := BoxShape3D.new()
		forma.size = caixa.size
		col.shape = forma
		corpo.add_child(col)
	add_child(corpo)
	return corpo


func _cilindro(nome: String, cx: float, cy: float, raio: float, topo: float,
		altura: float, textura: String) -> void:
	var corpo := StaticBody3D.new()
	corpo.name = nome
	corpo.position = Vector3(cx - 32.0, topo - altura / 2.0, cy - 18.0)
	var malha := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = raio
	cil.bottom_radius = raio
	cil.height = altura
	cil.radial_segments = 40
	cil.material = _material(textura, Vector2(0.25, 0.25), true)
	malha.mesh = cil
	corpo.add_child(malha)
	var col := CollisionShape3D.new()
	var forma := CylinderShape3D.new()
	forma.radius = raio
	forma.height = altura
	col.shape = forma
	corpo.add_child(col)
	add_child(corpo)


func _sprite_objeto(nome: String, arquivo: String, cx: float, cy: float,
		base_y: float, largura_m: float) -> void:
	var spr := Sprite3D.new()
	spr.name = nome
	spr.texture = load(SPR_DIR + arquivo + ".png")
	spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	spr.pixel_size = largura_m / float(spr.texture.get_width())
	var altura_m := float(spr.texture.get_height()) * spr.pixel_size
	spr.position = Vector3(cx - 32.0, base_y + altura_m / 2.0, cy - 18.0)
	add_child(spr)


# ------------------------------------------------------------------- cena
func _montar_ambiente() -> void:
	var sol := DirectionalLight3D.new()
	sol.name = "Sol"
	sol.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	sol.light_energy = 1.15
	sol.shadow_enabled = true
	add_child(sol)

	var ambiente := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.75, 0.82)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.82, 0.88)
	env.ambient_light_energy = 0.7
	ambiente.environment = env
	add_child(ambiente)

	var cam := Camera3D.new()
	cam.name = "CameraIsometrica"
	cam.position = Vector3(0.0, 44.0, 36.0)
	cam.fov = 35.0
	add_child(cam)
	cam.look_at(Vector3(0.0, 0.0, 1.0), Vector3.UP)
	cam.current = true


func _montar_niveis() -> void:
	_bloco("Nivel_N2", 0, 0, 64, 12, 2.8, 2.8, "grama")
	_bloco("Nivel_N1", 0, 12, 64, 12, 1.2, 1.2, "musgo")
	_bloco("Nivel_N0", 0, 24, 64, 12, 0.0, 1.0, "grama")
	_bloco("MataNorte", 0, 0, 64, 3, 2.86, 0.12, "plantas", false)


func _montar_caminhos() -> void:
	_bloco("EstradaSuperior_P1", 0, 6.75, 64, 3.5, 2.86, 0.12, "solo", false)
	_bloco("AcessoOeste_P2", 0, 19.5, 13, 3, 1.26, 0.12, "solo", false)
	_bloco("CaminhoPonte_P4", 18.6, 19.75, 17.4, 2.5, 1.26, 0.12, "solo", false)
	_bloco("CaminhoPlataforma_P5", 36, 12.35, 11, 2.5, 1.26, 0.12, "solo", false)
	_bloco("CaminhoLeste_P6", 58.75, 12, 2.5, 10, 1.26, 0.12, "solo", false)
	_bloco("TrilhaSul_P7", 18.75, 21.9, 3, 14.1, 0.08, 0.16, "solo", false)
	_cilindro("Rotatoria", 17, 14, 4.0, 1.28, 0.16, "pedra")
	_cilindro("IlhaRotatoria", 17, 14, 2.25, 1.36, 0.16, "grama")
	_bloco("PlataformaOnibus", 36, 13, 11, 7, 1.32, 0.24, "plataforma")
	_bloco("FaixaListrasPlataforma", 36, 19.4, 11, 0.6, 1.34, 0.1, "listras", false)
	_bloco("BarricadaListras", 5, 21.25, 3, 0.5, 1.7, 1.0, "listras")
	_bloco("Manchas_N1", 10, 14, 12, 8, 1.24, 0.08, "manchas", false)
	_bloco("Manchas_N0", 38, 24, 12, 8, 0.04, 0.08, "manchas", false)


func _agua(nome: String, x: float, y: float, largura: float, profundidade: float, cota: float) -> void:
	_bloco(nome + "_fundo", x, y, largura, profundidade, cota - 0.25, 0.5, "fundo_riacho", false)
	var corpo := StaticBody3D.new()
	corpo.name = nome
	corpo.position = Vector3(x + largura / 2.0 - 32.0, cota, y + profundidade / 2.0 - 18.0)
	var malha := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(largura, 0.08, profundidade)
	caixa.material = _material_cor(Color(0.25, 0.55, 0.72), 0.55)
	malha.mesh = caixa
	corpo.add_child(malha)
	add_child(corpo)


func _montar_agua() -> void:
	_agua("CanalSuperior", 28, 0, 4, 12, 2.4)
	_agua("BaciaCentral", 28, 13, 8, 8, 1.1)
	_agua("BaciaLeste1", 47, 12, 6, 8, 0.7)
	_agua("BaciaLeste2", 53, 13, 5, 14, 0.4)
	_cilindro("LagoaLirios_fundo", 54, 29, 5.0, -0.2, 0.4, "fundo_riacho")
	# quedas d'agua: laminas verticais translucidas nos vaos dos muros
	_bloco("Queda_F1", 28, 11.9, 4, 0.2, 2.4, 1.3, "fundo_riacho", false)
	_bloco("Queda_F4", 53, 23.9, 5, 0.2, 0.7, 0.6, "fundo_riacho", false)


func _montar_muros_e_acessos() -> void:
	# W1 (y=12, h=1,60) com vao da queda F1; W2 (y=24, h=1,20)
	_bloco("Muro_W1_oeste", 0, 11.8, 28, 0.4, 2.8, 1.6, "muro_pedra")
	_bloco("Muro_W1_leste", 32, 11.8, 32, 0.4, 2.8, 1.6, "muro_pedra")
	_bloco("Muro_W2_oeste", 0, 23.8, 18, 0.4, 1.2, 1.2, "muro_pedra")
	_bloco("Muro_W2_centro", 30, 23.8, 23, 0.4, 1.2, 1.2, "muro_pedra")
	_bloco("Muro_W2_leste", 58, 23.8, 6, 0.4, 1.2, 1.2, "muro_pedra")
	# parapeito da plataforma do onibus
	_bloco("ParapeitoOnibus", 36, 19.75, 11, 0.25, 1.92, 0.6, "muro_pedra")
	# escada oeste S1: 6 degraus N1 -> N2
	for i in 6:
		var topo := 1.2 + (float(i) + 1.0) * (1.6 / 6.0)
		_bloco("EscadaS1_%d" % i, 8, 14.0 - float(i) * 0.34, 2, 0.34, topo, topo - 1.2, "pedra")
	# rampa leste S2 (bloco inclinado)
	var rampa := _bloco("RampaS2", 58, 12, 2.5, 4, 2.0, 0.3, "solo")
	rampa.rotation_degrees.x = -22.0
	# ponte de madeira sobre o ramo oeste
	_bloco("Ponte", 22.75, 20.1, 4.5, 1.8, 1.35, 0.18, "plataforma")


func _montar_construcoes() -> void:
	_bloco("GalpaoArruinado", 14, 1, 6, 5, 5.3, 2.5, "parede")
	_bloco("GalpaoTelhado", 13.8, 0.8, 6.4, 5.4, 5.5, 0.2, "plataforma")
	_bloco("Ruinas", 49, 1, 8, 6, 5.8, 3.0, "parede")
	_bloco("RuinasTelhadoParcial", 49, 1, 4, 6, 6.0, 0.2, "plataforma")


func _montar_vegetacao_e_rochas() -> void:
	var arvores: Array = [
		[2, 1.5, 2.0], [6, 2.5, 1.7], [10, 1.2, 1.8], [22, 2, 2.0], [38, 1.8, 1.9],
		[46, 2.4, 1.9], [58, 2, 2.0], [62, 3, 1.7], [2, 6, 2.2], [5, 9, 1.9],
		[47, 6.5, 1.5], [57, 7.5, 1.7],
	]
	for i in arvores.size():
		var a: Array = arvores[i]
		var tronco := MeshInstance3D.new()
		var cil := CylinderMesh.new()
		cil.top_radius = 0.18
		cil.bottom_radius = 0.25
		cil.height = 2.2
		cil.material = _material_cor(Color(0.35, 0.24, 0.16))
		tronco.mesh = cil
		tronco.position = Vector3(float(a[0]) - 32.0, 2.8 + 1.1, float(a[1]) - 18.0)
		add_child(tronco)
		var copa := MeshInstance3D.new()
		var esfera := SphereMesh.new()
		esfera.radius = float(a[2])
		esfera.height = float(a[2]) * 1.7
		esfera.material = _material("plantas", Vector2(1, 1))
		copa.mesh = esfera
		copa.position = Vector3(float(a[0]) - 32.0, 2.8 + 2.2 + float(a[2]) * 0.7, float(a[1]) - 18.0)
		add_child(copa)
	for p in [[30, 22], [44, 22], [12, 30], [38, 30]]:
		_cilindro("Rocha_%d_%d" % [p[0], p[1]], float(p[0]), float(p[1]), 0.8, 0.7, 0.7, "pedra")


func _montar_objetos() -> void:
	# objetos em bloco sem fundo (sprites transparentes), posicao da planta
	_sprite_objeto("OnibusEscolar", "onibus", 41.5, 16.5, 1.32, 11.0)
	_sprite_objeto("CarroSUV", "carro_1", 24.5, 7.5, 2.86, 4.6)
	_sprite_objeto("CarroAmarelo", "carro_2", 35.5, 8.0, 2.86, 4.4)
	_sprite_objeto("CercaQuarentena", "cerca", 12, 33.5, 0.0, 10.0)
	_sprite_objeto("Casebre", "casebre", 44, 30, 0.0, 6.0)
	_sprite_objeto("PlantasBloco", "plantas_bloco", 8, 28, 0.0, 5.0)
