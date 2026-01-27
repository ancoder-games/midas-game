shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

uniform float outline_thickness : hint_range(0.0, 3.0, 0.01);

void vertex() {
	// Ensure the quad stays in front of the camera in clip space
    POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float get_depth(sampler2D dt, vec2 uv, mat4 pm) {
	float depth = texture(dt, uv).r;
	return PROJECTION_MATRIX[3][2] / (depth + pm[2][2]);

}

void fragment() {
	float thickness = outline_thickness * 0.001;
	float depth = get_depth(depth_tex, SCREEN_UV, PROJECTION_MATRIX);
	float border_right = get_depth(depth_tex, SCREEN_UV + vec2(thickness, 0), INV_PROJECTION_MATRIX);
	ALBEDO = vec3(fract(border_right));
}