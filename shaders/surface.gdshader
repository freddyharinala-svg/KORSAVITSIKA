shader_type canvas_item;
// Matières procédurales (coordonnées monde) : 0 = pierre/béton, 1 = bois, 2 = métal.

uniform int kind = 0;
uniform float amount = 0.85;

varying vec2 wp;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float n = noise(wp * 0.35) * 0.5 + noise(wp * 1.3) * 0.3 + noise(wp * 4.0) * 0.2;
	float shade = 1.0;
	if (kind == 0) {
		vec2 cell = wp / vec2(64.0, 32.0);
		cell.x += mod(floor(cell.y), 2.0) * 0.5;
		vec2 f = fract(cell);
		float mortar = clamp(step(f.x, 0.035) + step(f.y, 0.07), 0.0, 1.0);
		shade = (0.7 + 0.6 * n) * (1.0 - 0.4 * mortar);
	} else if (kind == 1) {
		float plank = floor(wp.x / 22.0);
		float g = noise(vec2(wp.x * 0.8, wp.y * 0.05) + plank * 7.0);
		float edge = step(fract(wp.x / 22.0), 0.06);
		shade = (0.65 + 0.7 * g) * (1.0 - 0.45 * edge);
	} else {
		float b = noise(vec2(wp.x * 0.03, wp.y * 2.0));
		vec2 r = fract(wp / 48.0) - 0.5;
		float rivet = smoothstep(0.13, 0.09, length(r));
		shade = 0.75 + 0.35 * b + rivet * 0.25;
	}
	COLOR.rgb *= mix(1.0, shade, amount);
}
