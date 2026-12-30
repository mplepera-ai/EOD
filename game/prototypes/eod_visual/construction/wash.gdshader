shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;
#include "res://prototypes/eod_visual/atelier/paint.gdshaderinc"
uniform float dusk;
uniform float night;
varying vec2 fiber;

// A single tile packs broad washes, fine stipple and static ground contact.
// Light and canvas are independent of TIME so a direct seek is repeatable.
uniform sampler2D paint : repeat_enable, filter_linear_mipmap;
uniform bool terrain;
uniform bool costume;
uniform float house;
uniform float seconds;
uniform float occupied;
uniform vec2 worker;
uniform vec2 timber;
uniform vec3 loose;
varying vec3 pos;
varying float up;
void vertex() {
	fiber = COLOR.a<0.70 ? vec2(VERTEX.x,VERTEX.y+VERTEX.z) :
		(COLOR.a<0.80 ? vec2(VERTEX.y,VERTEX.x+VERTEX.z) : vec2(VERTEX.z,VERTEX.x+VERTEX.y));
    pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    up = (MODEL_MATRIX * vec4(NORMAL, 0.0)).y;
}

float pool(vec2 delta) {
    float p = max(0.0, 1.0-dot(delta,delta));
    return p*p;
}

void fragment() {
    vec2 uv = (pos.xz + pos.y*vec2(0.43,0.88)) / 64.0 + vec2(0.59,0.5);
    vec3 ink = texture(paint,uv).rgb;
    vec3 base = COLOR.rgb;
	if (COLOR.a>0.60 && COLOR.a<0.92) {
		base *= 1.0+heartwood(paint,fiber)*1.64;
	}
    float grain = (ink.r-0.5)*0.21 + (ink.g-0.5)*0.09;
    base += vec3(1.08,0.95,0.73)*grain*(terrain ? 1.0 : 0.45);
    if (terrain) {
        float cover = pool((pos.xz+vec2(1.5,1.1))/vec2(9.5,7.8))*house;
        vec2 sill = abs(pos.xz+vec2(0.54,0.26))-vec2(4.46,3.31);
        float shade = max(cover,ink.b);
        shade = max(shade,(1.0-smoothstep(0.0,0.87,length(max(sill,vec2(0.0)))))*house*0.83);
        if (pos.x < -10.0) {
            vec2 d = pos.xz-vec2(-12.42,4.84);
            for (int j=0; j<3; j++) {
                shade = max(shade,loose[j]*pool(d/vec2(1.16,2.89))*0.79);
                d.x += 2.16;
            }
        }
        shade = max(shade,footprint(pos.xz-worker,dusk-night));
        shade = max(shade,0.65*pool((pos.xz-timber)/vec2(1.1,2.65)));
        base *= 1.0 - shade*vec3(0.66,0.55,0.39);
        if (pos.y< -0.1 && base.b>base.r) {
            base = mix(base,vec3(0.9,1.0,0.94),glints(paint,pos.zx,seconds)*0.87);
        }
    }
    // Keep reflected light in shaded wood and cool the far bank.
    base = mix(base,vec3(0.54,0.70,0.68),smoothstep(8.0,25.0,-pos.z)*0.36);
    ALBEDO = pow(clamp(base,vec3(0.015),vec3(1.0)),vec3(2.2));
    vec3 sky = mix(mix(vec3(0.355,0.403,0.502),vec3(0.201,0.17,0.367),dusk),vec3(0.042,0.087,0.191),night);
    EMISSION = ALBEDO*sky*(0.95+up*0.18+(costume ? 0.39 : 0.0));
    if (COLOR.a<0.55) { EMISSION += vec3(1.0,0.47,0.094)*dusk; }
    if (terrain) {
        vec2 window = vec2(abs(pos.x)-2.51,pos.z-3.33);
        float glow = max(pool(window/vec2(3.33,4.59)),pool(vec2(pos.x-4.12,abs(pos.z)-1.5)/3.44));
        EMISSION += ALBEDO*vec3(2.09,0.69,0.085)*dusk*occupied*glow;
    }
}

void light() {
    DIFFUSE_LIGHT += ALBEDO * (LIGHT_COLOR/PI) * ATTENUATION * max(dot(NORMAL,LIGHT),0.0)*0.84;
}
