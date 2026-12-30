shader_type spatial;
render_mode unshaded, cull_back;
// All modes use the same vertex light, including the crowd. No shadow atlas,
// depth copy, screen fetch, per-window light or full-screen weather pass.
uniform int layer; // 0 land, 1 buildings, 2 leaves, 3 stream, 4 workers, 5 air
uniform sampler2D atlas: filter_linear_mipmap, repeat_disable;
uniform sampler2D grain: filter_linear_mipmap, repeat_enable;
uniform float seconds;
uniform float dusk;
uniform float rain;
uniform vec2 target;
varying vec3 position;
varying vec3 tint;
varying float light;

void vertex() {
	vec3 pos = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	float gust = sin(pos.x*0.47+pos.z*0.19+seconds*1.9);
	vec3 base = COLOR.rgb;
	float glow = 0.0;
	if (layer==2) {
		VERTEX.x += UV.x*gust*(0.116+rain*0.07);
	} else if (layer==1) {
		glow = UV.x;
	} else if (layer==4) {
		float step_phase = INSTANCE_CUSTOM.x;
		float swing = sin(step_phase)*INSTANCE_CUSTOM.y;
		float hue = INSTANCE_CUSTOM.w;
		if (UV.x==1.0) {
			base = hue<0.2 ? vec3(0.91,0.22,0.115) : (hue<0.4 ? vec3(0.12,0.45,0.81) :
				(hue<0.6 ? vec3(1.0,0.62,0.09) : (hue<0.8 ? vec3(0.16,0.68,0.56) : vec3(0.7,0.26,0.46))));
		}
		if (UV.x==2.0) {
			VERTEX.z += swing*UV.y*0.26*(1.0-VERTEX.y);
			VERTEX.y += max(0.0,cos(step_phase)*UV.y)*INSTANCE_CUSTOM.y*0.115;
		} else if (UV.x==3.0) {
			VERTEX.z -= swing*UV.y*0.26*(1.55-VERTEX.y)*(1.0-INSTANCE_CUSTOM.z);
			VERTEX.z += INSTANCE_CUSTOM.z*0.24;
		} else if (UV.x==4.0 && INSTANCE_CUSTOM.z<0.5) {
			VERTEX = vec3(0.0,1.1,0.0);
		}
		float style = fract(hue*7.53);
		if (UV.x==6.0) {
			base *= style<0.28 ? vec3(0.48,0.56,0.52) : (style<0.58 ? vec3(1.94,1.58,1.04) : vec3(1.0));
			if (style>0.69 && VERTEX.y>2.29) {
				base = vec3(0.92,0.66,0.31);
			}
		} else if (UV.x==7.0 && style<=0.69) {
			VERTEX = vec3(0.0,2.23,0.0);
		}
		if (UV.x!=2.0 && UV.x!=5.0) {
			VERTEX.y += swing*swing*0.046+sin(seconds*2.9+hue*8.0)*0.017;
		}
	} else if (layer==5) {
		if (UV.x==1.0) {
			float t = fract(seconds*0.265+UV.y);
			VERTEX = VERTEX * (0.19+0.44*t)*smoothstep(0.0,0.1,t)*(1.0-smoothstep(0.69,1.0,t))
				+vec3(t*t*1.74+0.15*gust,t*3.45,0.0);
		} else {
			float t = fract(seconds*1.63+UV.y);
			if (UV.x==2.0) {
				VERTEX.xyz += vec3(t*1.27,9.0*(1.0-t),0.0);
			} else {
				VERTEX.y += 0.41*sin(3.14159*t);
			}
			glow = 0.62;
		}
	}
	position = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec3 n = normalize(MODEL_NORMAL_MATRIX*NORMAL);
	float sunny = max(0.0,dot(n,vec3(0.39,0.78,0.49)));
	float afternoon = max(0.0,dot(n,vec3(-0.82,0.35,0.45)));
	float local_rain = rain*(1.0-smoothstep(6.9,12.5,length(position.xz-target)));
	vec3 day = vec3(0.36,0.41,0.51)*(0.93+n.y*0.21)+vec3(0.92,0.79,0.59)*sunny;
	vec3 late = vec3(0.16,0.196,0.398)*(1.0+n.y*0.18)+vec3(0.94,0.448,0.193)*afternoon;
	if (layer==4) {
		day += vec3(0.21,0.18,0.16);
		late += vec3(0.30,0.27,0.27);
	}
	tint = base;
	light = glow;
	COLOR.rgb = mix(day,late,dusk)*mix(vec3(1.0),vec3(0.56,0.68,0.79),local_rain);
}

void fragment() {
	vec3 c = tint;
	vec3 wash = COLOR.rgb;
	vec3 warm = vec3(1.0,0.351,0.052);
	if (layer==0) {
		vec2 uv = position.xz/144.0+0.5;
		vec4 a = texture(atlas,uv);
		vec2 grain_sample = texture(grain,position.xz*0.03125).rg-0.5;
		float worn = smoothstep(0.08,0.72,a.g+grain_sample.x*0.44+grain_sample.y*0.178);
		c = mix(vec3(0.237,0.474,0.356),vec3(0.719,0.753,0.355),a.b);
		c = mix(c,vec3(0.843,0.657,0.423)+vec3(0.086,0.07,0.065)*a.g,worn);
		c += (grain_sample.x*0.169+grain_sample.y*0.108)*vec3(1.13,0.95,0.8);
		c *= 1.0-a.r*vec3(0.71,0.57,0.33);
		wash += warm*a.a*dusk*2.8;
		if (rain>0.0) {
			vec2 dd = abs(position.xz-target);
			float wet = 1.0-smoothstep(6.4,8.5,max(dd.x,dd.y)+grain_sample.x);
			wash *= mix(vec3(1.0),vec3(0.38,0.58,0.85),wet);
		}
	} else if (layer==3) {
		vec2 uv = position.xz*vec2(0.024,0.057);
		vec2 ripple = texture(grain,uv+vec2(seconds*0.012,seconds*0.001)).rg;
		float cross = texture(grain,uv.yx*1.5-vec2(0.002,0.031)*seconds).r;
		// Feather the junction with the pond into a single deep channel.
		float mouth = length((position.xz-vec2(-20.9,8.45))*vec2(0.61,1.0));
		c = mix(vec3(0.184,0.50,0.56),c,smoothstep(1.05,2.92,mouth));
		c += (ripple.r-0.51)*vec3(0.079,0.315,0.279);
		c = mix(c,vec3(0.95,1.0,0.896),smoothstep(0.742,0.866,0.53*ripple.g+0.47*cross)*0.85);
		c *= 1.0-0.43*texture(atlas,position.xz/144.0+0.5).r;
		wash = mix(vec3(1.0),vec3(0.57,0.53,0.93),dusk);
	} else if (layer==1 || layer==2) {
		vec2 plane = position.xz+position.y*vec2(0.57,0.831);
		vec2 dab = texture(grain,plane*0.044).rg-0.5;
		c += (0.21*dab.x+0.107*dab.y)*(layer==1 ? 0.49 : 1.0);
	}
	vec3 dyed = pow(clamp(c,vec3(0.02),vec3(1.0)),vec3(2.2))*wash;
	if (layer==1) {
		dyed = mix(dyed,vec3(1.0,0.61,0.133),light*(0.08+0.92*dusk));
	}
	if (layer==5 && light>0.1) {
		dyed = mix(vec3(0.648,0.912,1.0),vec3(0.26,0.589,0.919),dusk);
	}
	ALBEDO = dyed;
}
