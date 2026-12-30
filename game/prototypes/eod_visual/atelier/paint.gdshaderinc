// One standing figure, painted onto the surface that receives it. An offset
// towards the lee side and a denser patch under the soles anchor each pose.
float footprint(vec2 d, float evening) {
	vec2 cast = mix(vec2(-1.14,-1.42),vec2(2.38,-1.21),evening);
	float foot = length(d*vec2(1.21,1.91));
	float body = length(d-cast*clamp(dot(d,cast)/dot(cast,cast),0.0,1.0));
	return max(1.0-smoothstep(0.05,1.0,foot),0.79-0.79*smoothstep(0.36,0.74,body));
}

uniform vec2 post = vec2(500.0);
uniform float load_lift;
uniform vec4 load_pose = vec4(500.0,500.0,1.0,0.0);

float prop_shade(vec2 p, float evening) {
	vec2 cast = mix(vec2(-0.43,-0.53),vec2(0.89,-0.45),evening);
	vec2 d = p-load_pose.xy-load_lift*cast;
	float timber = length(d-load_pose.zw*clamp(dot(d,load_pose.zw),-1.524,1.524));
	float block = length((p-post+vec2(0.13,0.053))*vec2(0.82,1.0));
	return 0.81*(1.0-smoothstep(0.24,0.897,min(block,timber)));
}

// Grain follows the long axis of the beam, independent of its transform.
// The second channel of the local mapping wraps around a log.
float heartwood(sampler2D paper, vec2 local) {
	float warp = texture(paper,local*vec2(0.032,0.097)).r-0.5;
	float stripe = texture(paper,vec2(local.x*0.041,local.y*0.71+0.092*warp)).r-0.5;
	return stripe*0.382+warp*0.161;
}

float glints(sampler2D paper, vec2 p, float time) {
	vec2 flow = vec2(0.017,-0.005)*time;
	vec2 uv = p*vec2(0.043,0.51);
	float crest = texture(paper,uv+flow).r;
	float gate = texture(paper,uv*0.48-flow*1.31).r;
	return smoothstep(0.62,0.765,crest*0.68+gate*0.32);
}
