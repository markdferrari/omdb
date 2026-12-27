shader_type spatial;
render_mode unshaded, fog_disabled;
uniform vec4 accent : source_color;
void fragment() {
	vec2 p = SCREEN_UV - .5;
	float mist = .5 + .25*sin(p.y*21. + sin(p.x*9. + TIME*.13)) + .25*cos(p.x*13. - p.y*17. - TIME*.09);
	float pool = 1. - smoothstep(.08,.69,length(p*vec2(1.,1.18)));
	vec3 base = vec3(.035,.031,.079) + pool*(vec3(.06,.072,.123) + accent.rgb*(.10+.105*mist));
	vec2 cell = SCREEN_UV*vec2(36.,22.) + vec2(sin(TIME*.2+SCREEN_UV.y*8.)*.2,TIME*.23);
	float seed = fract(sin(dot(floor(cell),vec2(23.74,85.63)))*1327.21);
	float dust = (1.-smoothstep(.002,.039,length(fract(cell)-vec2(seed,.5))))*step(.82,seed);
	ALBEDO = base + dust*accent.rgb*.56;
}
