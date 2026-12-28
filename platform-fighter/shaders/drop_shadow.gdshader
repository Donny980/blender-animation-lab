shader_type canvas_item;

// Soft procedural oval for a character's ground shadow.
// Assign this shader to a Sprite2D with any valid texture. The texture is not
// sampled; its UV coordinates provide the rectangle in which the oval is drawn.

uniform vec4 shadow_color : source_color = vec4(0.02, 0.025, 0.04, 0.42);
uniform float softness : hint_range(0.01, 1.0) = 0.35;
uniform vec2 ellipse_center = vec2(0.5, 0.5);
uniform vec2 ellipse_radius = vec2(0.48, 0.34);

void fragment() {
	vec2 safe_radius = max(ellipse_radius, vec2(0.001));
	vec2 ellipse_position = (UV - ellipse_center) / safe_radius;
	float distance_from_center = length(ellipse_position);

	float inner_edge = 1.0 - softness;
	float alpha = 1.0 - smoothstep(inner_edge, 1.0, distance_from_center);

	COLOR = vec4(shadow_color.rgb, shadow_color.a * alpha);
}
