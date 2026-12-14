shader_type spatial;

// Cel shading do personagem: bandas duras de luz, rim light e sombra com piso
// alto para não virar preto. O contorno é um next_pass "inverted hull"
// (StandardMaterial3D com cull front + grow), montado no PlayerVisual.

render_mode blend_mix, depth_draw_opaque, cull_back;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform bool use_texture = true;
uniform vec4 flat_color = vec4(1.0);
uniform vec4 tint = vec4(1.0);

uniform vec4 rim_color = vec4(1.0, 0.78, 0.82, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.18;
uniform float camera_fill : hint_range(0.0, 1.0) = 0.12;
uniform bool flat_shading = true;

// Piso de luz mesmo no lado oposto ao sol: sombra legível, estilo anime.
uniform float shadow_floor : hint_range(0.0, 1.0) = 0.32;
uniform float shadow_fill : hint_range(0.0, 1.0) = 0.32;
uniform vec4 shadow_color = vec4(0.78, 0.70, 0.78, 1.0);
uniform float mid_threshold : hint_range(-1.0, 1.0) = 0.12;
uniform float high_threshold : hint_range(-1.0, 1.0) = 0.55;

void fragment() {
	vec4 tex = use_texture ? texture(albedo_tex, UV) : flat_color;
	ALBEDO = tex.rgb * (use_texture ? tint.rgb : vec3(1.0));
	ALPHA = tex.a;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;

	// Faceta visível (flat shading) da bíblia de arte: normal por derivadas,
	// não a normal suavizada do glTF.
	if (flat_shading) {
		NORMAL = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	}

	// Rim light em espaço de visão; dá o contorno luminoso do anime.
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	// Fill frontal suave para o rosto não sumir na sombra projetada.
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	// Multiplicar pelo ALBEDO evita lavar o cabelo/skin com um rim branco.
	EMISSION = ALBEDO * (rim_color.rgb * rim * rim_strength + camera_fill * facing);
}

void light() {
	// Godot multiplica ALBEDO pelo DIFFUSE_LIGHT acumulado.
	float ndl = dot(NORMAL, LIGHT);
	float band_mid = smoothstep(mid_threshold, mid_threshold + 0.03, ndl);
	float band_high = smoothstep(high_threshold, high_threshold + 0.03, ndl);
	float band = shadow_floor + (1.0 - shadow_floor) * (0.45 * band_mid + 0.55 * band_high);
	// ATTENUATION zera em sombra projetada; o fill colorido mantém o lado
	// sombreado legível em vez de virar silhueta preta.
	float lit = band * ATTENUATION;
	float fill = shadow_fill * (1.0 - ATTENUATION);
	DIFFUSE_LIGHT += lit * LIGHT_COLOR / PI;
	DIFFUSE_LIGHT += fill * shadow_color.rgb / PI;
}
