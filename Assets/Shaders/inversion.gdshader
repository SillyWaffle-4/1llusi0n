shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float blur_amount : hint_range(0.0, 5.0) = 2.5;

void fragment() {
    vec4 color = textureLod(screen_texture, SCREEN_UV, blur_amount);

    if (mod(TIME, 4.0) < 2.0) {
        color.rgb = 1.0 - color.rgb;
    }

    COLOR = color;
}