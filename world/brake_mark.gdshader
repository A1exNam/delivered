shader_type canvas_item;
render_mode unshaded;

uniform vec2 extent;

void fragment() {
	// Square top against the curb, round only the two outside bottom corners.
	// Keep the nearest-filtered texture's colour and coverage unchanged.
	float radius = min(5.5, extent.x * .5);
	vec2 p = UV * extent;
	vec2 corner = max(vec2(abs(p.x - extent.x * .5) - extent.x * .5, p.y - extent.y) + radius, vec2(0.0));
	if (dot(corner, corner) > radius * radius) {
		discard;
	}
}
