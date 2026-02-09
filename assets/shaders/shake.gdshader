shader_type canvas_item;

uniform float intensity_x = 5.0;
uniform float intensity_y = 5.0;
uniform float speed = 20.0;

uniform sampler2D noise: filter_nearest;

float map(float value, float min1, float max1, float min2, float max2) {
  return min2 + (value - min1) * (max2 - min2) / (max1 - min1);
}

void vertex() {
	vec2 shake = vec2(0.0);
	shake.x = (texture(noise, vec2(TIME * speed)).r * texture(noise, vec2(TIME * speed)).r) * sin(TIME * speed + VERTEX.y) * intensity_x;
	shake.y = (texture(noise, vec2(TIME*TIME * speed)).r * texture(noise, vec2(TIME*TIME * speed)).r) * sin(TIME * speed + VERTEX.x) * intensity_y;

	VERTEX += shake;
}

void fragment() {
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
