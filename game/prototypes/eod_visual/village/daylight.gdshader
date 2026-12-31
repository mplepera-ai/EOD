shader_type spatial;
render_mode unshaded, cull_back;
#include "res://prototypes/eod_visual/atelier/paint.gdshaderinc"
// All modes use the same vertex light, including the crowd. No shadow atlas,
// depth copy, screen fetch, per-window light or full-screen weather pass.
uniform int layer; // 0 land, 1 buildings, 2 leaves, 3 stream, 4 workers, 5 air, 6 portrait
uniform sampler2D atlas: filter_linear_mipmap, repeat_disable;
uniform sampler2D grain: filter_linear_mipmap, repeat_enable;
uniform float seconds;
uniform float dusk;
uniform float night;
// Portrait only. The camera sees across the river to the opposite bank.
uniform vec3 sitter = vec3(500.0,0.0,500.0);
uniform float portrait;
uniform float eaves;
uniform vec2 hall;
uniform float rain;
uniform vec2 target;
varying vec3 position;
varying vec3 tint;
varying float light;
varying vec2 fiber;

void vertex() {
	vec3 pos = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	float gust = sin(pos.x*0.47+pos.z*0.19+seconds*1.9);
	vec3 base = COLOR.rgb;
	fiber = COLOR.a<0.70 ? vec2(VERTEX.x,VERTEX.y+VERTEX.z) :
		(COLOR.a<0.80 ? vec2(VERTEX.y,VERTEX.x+VERTEX.z) : vec2(VERTEX.z,VERTEX.x+VERTEX.y));
	float glow = 0.0;
	if (layer==2) {
		VERTEX.x += UV.x*gust*(0.116+rain*0.07);
	} else if (layer==1) {
		glow = UV.x==1.0 ? 1.0 : 0.0;
	} else if (layer==4) {
		float step_phase = INSTANCE_CUSTOM.x;
		float swing = sin(step_phase)*INSTANCE_CUSTOM.y;
		float hue = INSTANCE_CUSTOM.w;
		if (UV.x==5.0 && UV.y>0.5) {
			vec2 dir = mix(vec2(-0.51,-0.63),vec2(0.976,-0.51),dusk-night);
			// Use unit axes to preserve the 0.61 visitor scale.
			vec2 along = vec2(dot(normalize(MODEL_MATRIX[0].xz),dir),dot(normalize(MODEL_MATRIX[2].xz),dir));
			VERTEX.xz += along*(0.894+1.502*dot(VERTEX.xz,along));
		}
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
		if ((UV.x==0.0 || UV.x==3.0) && base.g>0.46 && base.g<0.62 && base.r>0.82) {
			base = style<0.25 ? vec3(0.76,0.445,0.277) : (style<0.5 ? vec3(0.94,0.682,0.46) :
				(style<0.69 ? vec3(0.83,0.546,0.357) : vec3(0.565,0.30,0.203)));
		}
		if ((UV.x==8.0 && (style<0.25 || style>=0.5)) || (UV.x==9.0 && style<=0.69) ||
			(UV.x==10.0 && VERTEX.y<1.12 && (style<0.25 || style>=0.69))) {
			VERTEX = vec3(0.0,1.38,0.0);
		}
		if (UV.x==6.0) {
			base *= style<0.25 ? vec3(0.61,0.56,0.74) : (style<0.5 ? vec3(1.94,1.58,0.81) : (style<0.69 ? vec3(2.49,4.39,3.56) : vec3(1.0)));
			if (style>=0.25 && style<0.5 && VERTEX.y>2.28) { VERTEX.y = 2.28; }
			if (style>=0.5 && style<=0.69 && VERTEX.y>2.23) { base = vec3(0.45,0.237,0.52); }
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
	vec3 late = vec3(0.151,0.152,0.338)*(1.0+n.y*0.18)+vec3(1.28,0.462,0.155)*afternoon;
	vec3 moon = vec3(0.043,0.059,0.168)+vec3(0.113,0.204,0.467)*sunny;
	if (layer==6) {
		float edge = max(0.0,dot(n,vec3(-0.72,0.43,-0.54)));
		day += vec3(0.24,0.206,0.16)+vec3(0.7,0.55,0.39)*edge;
		late += vec3(0.33,0.253,0.236)+vec3(1.16,0.43,0.14)*edge;
		moon += vec3(0.14,0.15,0.23)+vec3(0.84,0.47,0.23)*afternoon;
	}
	if (layer==4) {
		moon += vec3(0.24,0.234,0.29);
		day += vec3(0.21,0.18,0.16);
		late += vec3(0.30,0.27,0.27);
	}
	tint = base;
	light = glow;
	COLOR.rgb = mix(mix(day,late,dusk),moon,night)*mix(vec3(1.0),vec3(0.56,0.68,0.79),local_rain);
}

void fragment() {
	vec3 c = tint;
	vec3 wash = COLOR.rgb;
	vec3 warm = vec3(1.0,0.351,0.052);
	if (layer==0) {
		vec2 uv = position.xz/144.0+0.5;
		vec4 a = texture(atlas,uv);
		vec2 grain_sample = texture(grain,position.xz*0.03125).rg-0.5;
		vec2 strokes = texture(grain,position.xz*vec2(0.31,0.125)+grain_sample.x*0.038).rg-0.5;
		float worn = smoothstep(0.08,0.72,a.g+grain_sample.x*0.44+grain_sample.y*0.178);
		c = mix(vec3(0.237,0.474,0.356),vec3(0.719,0.753,0.355),a.b);
		c = mix(c,vec3(0.843,0.657,0.423)+vec3(0.086,0.07,0.065)*a.g,worn);
		c += (grain_sample.x*0.169+grain_sample.y*0.108)*vec3(1.13,0.95,0.8);
		c += (0.218*strokes.x+0.084*strokes.y)*mix(vec3(0.97,1.0,0.58),vec3(0.61),worn);
		c *= 1.0-a.r*vec3(0.77,0.627,0.379);
		wash += warm*a.a*dusk*2.42;
		if (portrait>0.0) {
			vec2 d = position.xz-sitter.xz;
			c *= 1.0-vec3(0.68,0.58,0.43)*max(footprint(d,dusk-night),prop_shade(position.xz,dusk-night));
		}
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
		vec4 bank = texture(atlas,position.xz/144.0+0.5);
		float shine = glints(grain,position.xz+vec2(0.0,0.18*ripple.x),seconds);
		// Broken reflections, painted in the channel. No mirrored viewport.
		float depth = smoothstep(0.25,0.52,tint.r);
		c = mix(c,vec3(0.197,0.416,0.28),depth*0.69*smoothstep(0.28,0.84,cross));
		c *= 1.0-0.63*bank.r;
		c = mix(c,vec3(0.79,0.97,0.921),shine*0.85);
		wash = mix(mix(vec3(1.0),vec3(0.57,0.44,0.794),dusk),vec3(0.069,0.212,0.384),night);
		float band = 1.0-smoothstep(0.1,1.0,abs(sin(position.x*0.361+1.42)+(cross-0.5)*0.86));
		wash += mix(vec3(2.52,0.633,0.28),vec3(0.61,0.876,1.08),night)*dusk*band*(0.13+shine);
		wash += warm*bank.a*dusk*2.42;
	} else if (layer==1 || layer==2) {
		vec2 plane = position.xz+position.y*vec2(0.57,0.831);
		vec2 dab = texture(grain,plane*0.044).rg-0.5;
		c += (0.21*dab.x+0.107*dab.y)*(layer==1 ? 0.49 : 1.0);
	}
	if (layer==1 && UV.x==2.0) {
		float seam = fract(position.z*1.902+0.5*UV.y);
		c *= 0.81+0.19*smoothstep(0.0,0.089,seam)+0.081*smoothstep(0.82,1.0,seam);
	} else if ((layer==1 || layer==6) && COLOR.a<0.92 && (layer!=6 || tint.r<0.55)) {
		c *= 1.0+heartwood(grain,fiber)*1.5;
	}
	if (eaves>0.0 && dusk>0.0 && (layer==0 || layer==1 || layer==4)) {
		vec2 to_lamp = abs(position.xz-hall)-vec2(2.283,1.978);
		float distance2 = dot(to_lamp,to_lamp);
		float h = position.y-3.41;
		float spill = 1.0-smoothstep(0.027,7.75,distance2+0.41*h*h);
		wash += warm*spill*dusk*(0.91+0.27*night)*(1.0-0.813*smoothstep(4.17,4.82,position.y));
	}
	vec3 dyed = pow(clamp(c,vec3(0.02),vec3(1.0)),vec3(2.2))*wash;
	if (layer==1) {
		if (dusk>0.0) {
			float amber = texture(atlas,position.xz/144.0+0.5).a*(1.0-smoothstep(1.2,4.06,position.y));
			dyed += c*c*warm*amber*dusk*1.42;
		}
		dyed = mix(dyed,vec3(1.0,0.548,0.115),light*(0.08+0.92*dusk));
	}
	if (layer==5 && light>0.1) {
		dyed = mix(vec3(0.648,0.912,1.0),vec3(0.26,0.589,0.919),dusk);
	}
	if (portrait>0.0 && layer!=6) {
		float far_bank = smoothstep(1.5,18.0,length(position.xz-sitter.xz));
		vec3 mist = mix(mix(vec3(0.44,0.726,0.76),vec3(0.66,0.295,0.223),dusk),vec3(0.043,0.095,0.208),night);
		dyed = mix(dyed,mist,far_bank*0.49);
	}
	ALBEDO = dyed;
}
