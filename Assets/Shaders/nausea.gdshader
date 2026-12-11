shader_type canvas_item;

uniform float pixel_size : hint_range(1.0, 1000.0) = 228.0;
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest_mipmap;
uniform float blur_amount : hint_range(0.0, 10.0) = 1.0;
uniform float wobble_speed : hint_range(0.0, 10.0) = 3.0;
uniform float wobble_amount : hint_range(0.0, 0.2) = 0.04;

void fragment() {
	vec2 uv = SCREEN_UV;
	float wobble_active = step(mod(TIME, 2.0), 1.0);
	float current_amount = wobble_amount * wobble_active;
	
	uv.x += sin(uv.y * 10.0 + TIME * wobble_speed) * current_amount;
	uv.y += cos(uv.x * 10.0 + TIME * wobble_speed) * current_amount;

	vec2 base_res = vec2(1152.0, 648.0);
	vec2 grid = vec2(pixel_size * (base_res.x / base_res.y), pixel_size);
	vec2 pixelated_uv = floor(uv * grid) / grid;

	vec4 color = textureLod(screen_texture, pixelated_uv, blur_amount);
	
	float invert_active = step(mod(TIME, 2.0), 1.0);
	color.rgb = mix(color.rgb, 1.0 - color.rgb, invert_active);
	
	color.rgb = vec3(color.r * 0.5, color.g * 1.4, color.b * 0.5);
	
	COLOR = color;
}