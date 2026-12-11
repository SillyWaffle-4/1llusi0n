shader_type canvas_item;

uniform float pixel_size : hint_range(1.0, 100.0) = 98.0;
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest_mipmap;
uniform float blur_amount : hint_range(0.0, 10.0) = 1.0;

void fragment() {
	// Lock aspect ratio
	vec2 base_res = vec2(1152.0, 648.0);
	vec2 grid = vec2(pixel_size * (base_res.x / base_res.y), pixel_size);
	vec2 pixelated_uv = floor(SCREEN_UV * grid) / grid;

	vec4 color = textureLod(screen_texture, pixelated_uv, blur_amount);
	
	// Invert every 2 seconds
	float switch_timer = mod(floor(TIME / 2.0), 2.0);
	if (switch_timer > 0.5) {
		color.rgb = 1.0 - color.rgb;
	}
	
	COLOR = color;
}