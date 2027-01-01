shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
// A local, feathered wash on the ground. No screen or shadow textures.
void fragment(){
	ALBEDO = vec3(0.028, 0.019, 0.041);
	ALPHA = UV.x;
}
