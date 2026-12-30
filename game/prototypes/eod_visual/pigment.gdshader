shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;

uniform sampler2D pigment : repeat_enable, filter_linear_mipmap;
uniform sampler2D contact : repeat_disable, filter_linear_mipmap, hint_default_black;
uniform bool painted;
uniform bool stream;
uniform bool cloth;
uniform float seconds;
varying vec3 location;
varying float up;

void vertex() {
	location = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = (MODEL_MATRIX * vec4(NORMAL, 0.0)).y;
}

void fragment() {
	vec3 base = COLOR.rgb;
	vec2 local = location.xz + vec2(10.0, 7.0);
	vec2 plane = location.xz + location.y * vec2(0.35, 0.91);
	if (stream) {
		plane += vec2(seconds * 0.34, seconds * -0.16);
	}
	float wash = texture(pigment, plane * 0.023).r - 0.5;
	float dab = texture(pigment, plane * vec2(0.108, 0.198)).r - 0.5;
	float grain = texture(pigment, plane * vec2(0.42, 0.91)).r - 0.5;
	float marks = wash * 0.21 + dab * 0.125 + grain * 0.084;
	if (stream) {
		float foam = smoothstep(0.31, 0.41, dab + grain * 0.52 + wash * 0.1);
		base = mix(base, vec3(0.91, 1.0, 0.93), foam * 0.65);
		marks += grain * 0.12;
	}
	if (painted) {
		base += vec3(1.06, 0.94, 0.64) * marks;
		base = mix(base, vec3(0.45, 0.66, 0.74), smoothstep(32.0, 74.0, length(local)) * 0.24);
	} else {
		base += marks * (stream ? 0.5 : 0.19);
	}
	if (!cloth && !stream) {
		float pool = texture(contact, local * (6.0/1024.0) + 0.5).r;
		float shadow = (1.0 - smoothstep(0.0, 1.5, location.y)) * pool;
		base *= 1.0 - vec3(0.54, 0.46, 0.38) * shadow;
	}
	float distance_fade = smoothstep(23.0, 76.0, length(local));
	base *= 1.0 - vec3(0.21, 0.14, 0.045) * distance_fade;
	// Vertex pigments are authored in sRGB. Lift cool faces independently of the key.
	ALBEDO = pow(clamp(base, vec3(0.02), vec3(1.0)), vec3(2.2));
	vec3 sky = painted ? vec3(0.35, 0.43, 0.58) : vec3(0.39, 0.34, 0.43);
	EMISSION = ALBEDO * sky * (0.78 + up * 0.22 + (cloth ? 0.57 : 0.0));
}

void light() {
	float diffuse = max(0.0, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += ALBEDO * ATTENUATION * (LIGHT_COLOR / PI) * diffuse * (painted ? 0.75 : 0.81);
}
