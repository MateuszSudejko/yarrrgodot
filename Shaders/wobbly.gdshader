shader_type canvas_item;

uniform float wobble_strength : hint_range(0.0, 10.0) = 2.0;
uniform float wobble_speed : hint_range(0.0, 10.0) = 3.0;
uniform sampler2D noise_texture;

void fragment() {
	vec2 distortion = texture(noise_texture, UV + TIME * wobble_speed * 0.01).rg;
	distortion = (distortion - 0.5) * wobble_strength * 0.01;
	vec2 wobbled_uv = UV + distortion;
	COLOR = texture(TEXTURE, wobbled_uv);
}
