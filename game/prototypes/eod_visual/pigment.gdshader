shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;
#include "res://prototypes/eod_visual/atelier/paint.gdshaderinc"
uniform float dusk;
uniform float night;
varying vec2 fiber;

uniform sampler2D pigment : repeat_enable, filter_linear_mipmap;
uniform sampler2D contact : repeat_disable, filter_linear_mipmap, hint_default_black;
uniform bool painted;
uniform bool stream;
uniform bool cloth;
uniform float seconds;
uniform vec4 feet = vec4(500.0);
varying vec3 location;
varying float up;

void vertex() {
	fiber = COLOR.a<0.70 ? vec2(VERTEX.x,VERTEX.y+VERTEX.z) :
		(COLOR.a<0.80 ? vec2(VERTEX.y,VERTEX.x+VERTEX.z) : vec2(VERTEX.z,VERTEX.x+VERTEX.y));
	location = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = (MODEL_MATRIX * vec4(NORMAL, 0.0)).y;
}

void fragment() {
	vec3 base = COLOR.rgb;
	if (COLOR.a>0.60 && COLOR.a<0.92) {
		base *= 1.0+heartwood(pigment,fiber)*1.64;
	}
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
		float shine = glints(pigment,location.zx,seconds);
		float foam = smoothstep(0.31, 0.41, dab + grain * 0.52 + wash * 0.1);
		base = mix(base, vec3(0.91, 1.0, 0.93), max(foam * 0.65,shine*0.81));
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
		if (location.y<0.094) {
			shadow = max(shadow,prop_shade(location.xz,dusk-night));
			shadow = max(shadow,max(footprint(location.xz-feet.xy,dusk-night),footprint(location.xz-feet.zw,dusk-night)));
		}
		base *= 1.0 - vec3(0.69, 0.56, 0.39) * shadow;
	}
	float distance_fade = smoothstep(23.0, 76.0, length(local));
	base *= 1.0 - vec3(0.21, 0.14, 0.045) * distance_fade;
	// Vertex pigments are authored in sRGB. Lift cool faces independently of the key.
	ALBEDO = pow(clamp(base, vec3(0.02), vec3(1.0)), vec3(2.2));
	vec3 sky = painted ? vec3(0.35, 0.43, 0.58) : vec3(0.39, 0.34, 0.43);
	sky = mix(mix(sky,vec3(0.215,0.171,0.352),dusk),vec3(0.053,0.097,0.238),night);
	EMISSION = ALBEDO * sky * (0.78 + up * 0.22 + (cloth ? 0.57 : 0.0));
	if (dusk>0.0) {
		vec3 d = vec3(local,location.y)-vec3(-1.013,-2.217,1.27);
		float amber = 1.0-smoothstep(0.57,4.91,length(d));
		EMISSION += ALBEDO*vec3(1.86,0.555,0.147)*amber;
	}
	if (COLOR.a<0.55) { EMISSION += vec3(1.0,0.504,0.113)*dusk; }
}

void light() {
	float diffuse = max(0.0, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += ALBEDO * ATTENUATION * (LIGHT_COLOR / PI) * diffuse * (painted ? 0.75 : 0.81);
}
