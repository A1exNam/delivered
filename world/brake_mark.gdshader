shader_type canvas_item;
render_mode unshaded;

uniform sampler2D brake_row : source_color, filter_nearest, repeat_disable;
uniform float span;
uniform float flash;

void fragment() {
	// Only clip the outside corners. The nearest-filtered row supplies
	// a single, flat colour on either side of every internal boundary.
	vec2 half_size = vec2(span * .5, 13.0);
	float radius = min(7.0, span * .22);
	vec2 corner = max(abs(UV * 2.0 - 1.0) * half_size - half_size + radius, vec2(0.0));
	if (dot(corner, corner) > radius * radius) {
		discard;
	}
	vec4 band = texture(brake_row, vec2(UV.x, .5));
	COLOR = vec4(band.rgb, band.a * (.76 + .16 * flash) * COLOR.a);
}
