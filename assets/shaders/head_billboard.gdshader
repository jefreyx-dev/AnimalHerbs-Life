shader_type spatial;

// Cabeça 2D do arqueiro: sprite sempre de frente para a câmera (billboard
// fixo no eixo Y) com o cabelo tingido por máscara. A máscara preserva o
// sombreado pintado à mão: o tom escolhido multiplica a luminância do pixel.

render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D hair_mask : filter_linear, repeat_disable;
uniform vec4 hair_tint : source_color = vec4(0.33, 0.20, 0.12, 1.0);
uniform float hair_tint_strength : hint_range(0.0, 1.0) = 1.0;
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	float mask = texture(hair_mask, UV).r * hair_tint_strength;
	float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float shade = clamp(luma / 0.30, 0.0, 1.4);
	vec3 tinted = hair_tint.rgb * (0.28 + 0.82 * shade);
	ALBEDO = mix(tex.rgb, tinted, mask);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_scissor;
}
