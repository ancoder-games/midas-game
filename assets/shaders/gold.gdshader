shader_type canvas_item;

uniform float golden_amount: hint_range(0.0, 1.0, 0.01);
uniform vec3 gold_color: source_color = vec3(0.827, 0.686, 0.216);
void fragment() {
	float uv_progress = UV.y;
	if (uv_progress > (1.0 - golden_amount)) {
		COLOR.rgb *= gold_color;
		//COLOR.a -= 0.5;
	}
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
