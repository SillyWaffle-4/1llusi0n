shader_type canvas_item;

uniform sampler2D next_frame : filter_nearest;
uniform float blend_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec4 current_tex = texture(TEXTURE, UV);
    vec4 next_tex = texture(next_frame, UV);
    COLOR = mix(current_tex, next_tex, blend_amount);
}
