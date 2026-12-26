shader_type canvas_item;
render_mode unshaded;

// Work in road pixels so the edges stay soft even on the shortest strip.
uniform float span;
uniform float focus;
uniform float overlap;
uniform float flash;

void fragment() {
	vec2 extent = vec2(span, 26.0);
	vec2 p = (UV - vec2(.5)) * extent;
	float r = min(7.0, span * .22);
	vec2 q = abs(p) - extent * .5 + vec2(r);
	float edge = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
	float mask = 1.0 - smoothstep(-1.5, 0.0, edge);
	float wing = UV.x < focus ? focus : 1.0 - focus;
	float d = abs(UV.x - focus) / max(.001, wing);
	float intensity = 1.0 - smoothstep(0.0, 1.0, d);
	float core = 1.0 - smoothstep(.0, .35, d);
	vec3 mint = mix(vec3(.03, .76, .68), vec3(.34, 1.0, .82), intensity);
	mint = mix(mint, vec3(.98, 1.0, .84), .86 * core);
	mint = mix(mint, vec3(1.0), .26 * overlap);
	mint = mix(mint, vec3(1.0, 1.0, .90), flash);
	float opacity = .52 + .46 * intensity + .12 * overlap;
	COLOR = vec4(mint, mask * min(1.0, opacity + .5 * flash) * COLOR.a);
}
