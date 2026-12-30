shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;

// A single tile packs broad washes, fine stipple and static ground contact.
// Light and canvas are independent of TIME so a direct seek is repeatable.
uniform sampler2D paint : repeat_enable, filter_linear_mipmap;
uniform bool terrain;
uniform bool costume;
uniform float house;
uniform vec2 worker;
uniform vec2 timber;
uniform vec3 loose;
varying vec3 pos;
varying float up;
void vertex() {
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
        shade = max(shade,0.69*pool((pos.xz-worker+vec2(0.35,0.26))/vec2(1.45,1.0)));
        shade = max(shade,0.65*pool((pos.xz-timber)/vec2(1.1,2.65)));
        base *= 1.0 - shade*vec3(0.58,0.49,0.37);
    }
    // Keep reflected light in shaded wood and cool the far bank.
    base = mix(base,vec3(0.54,0.70,0.68),smoothstep(8.0,25.0,-pos.z)*0.36);
    ALBEDO = pow(clamp(base,vec3(0.015),vec3(1.0)),vec3(2.2));
    EMISSION = ALBEDO*vec3(0.355,0.403,0.502)*(0.95+up*0.18+(costume ? 0.39 : 0.0));
}

void light() {
    DIFFUSE_LIGHT += ALBEDO * (LIGHT_COLOR/PI) * ATTENUATION * max(dot(NORMAL,LIGHT),0.0)*0.84;
}
