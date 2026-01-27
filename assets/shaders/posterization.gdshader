shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

void vertex() {
	// Ensure the quad stays in front of the camera in clip space
    POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float levels = 100.0;
	ALBEDO = texture(screen_tex, SCREEN_UV).rgb;
	float greyscale = max(ALBEDO.r, max(ALBEDO.g, ALBEDO.b));
	float lower = floor(greyscale * levels) / levels;
	float lowerDiff = abs(greyscale - lower);
	float upper = ceil(greyscale * levels) / levels;
	float upperDiff = abs(upper - greyscale);
	float level = lowerDiff <= upperDiff ? lower : upper;
	float adjustment = level / greyscale;
	ALBEDO *= adjustment;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
