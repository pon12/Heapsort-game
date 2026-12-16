shader_type canvas_item;

uniform vec3 source_main = vec3(193.0, 44.0, 52.0);
uniform vec3 source_shadow = vec3(133.0, 23.0, 52.0);
uniform vec3 source_highlight = vec3(248.0, 121.0, 99.0);
uniform float shadow_darkness : hint_range(0.0, 1.0) = 0.38;
uniform float highlight_whiteness : hint_range(0.0, 1.0) = 0.78;
uniform float hue_tolerance : hint_range(0.0, 0.5) = 0.06;
uniform float hue_softness : hint_range(0.0, 0.5) = 0.06;
uniform float min_saturation : hint_range(0.0, 1.0) = 0.12;

varying vec4 tint;

vec3 rgb_to_hsv(vec3 c) {
	vec4 k = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, k.wz), vec4(c.gb, k.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	vec3 main_src = source_main / 255.0;
	vec3 shadow_src = source_shadow / 255.0;
	vec3 highlight_src = source_highlight / 255.0;

	vec3 main_dst = tint.rgb;
	vec3 shadow_dst = main_dst * (1.0 - shadow_darkness);
	vec3 highlight_dst = mix(main_dst, vec3(1.0), highlight_whiteness);

	float l = luma(pixel.rgb);
	float l_shadow = luma(shadow_src);
	float l_main = luma(main_src);
	float l_highlight = luma(highlight_src);

	vec3 recolored;
	if (l < l_shadow) {
		recolored = shadow_dst * (l / l_shadow);
	} else if (l < l_main) {
		recolored = mix(shadow_dst, main_dst, (l - l_shadow) / (l_main - l_shadow));
	} else {
		recolored = mix(main_dst, highlight_dst, clamp((l - l_main) / (l_highlight - l_main), 0.0, 1.0));
	}

	vec3 pixel_hsv = rgb_to_hsv(pixel.rgb);
	float hue_diff = abs(pixel_hsv.x - rgb_to_hsv(main_src).x);
	hue_diff = min(hue_diff, 1.0 - hue_diff);
	float hue_mask = 1.0 - smoothstep(hue_tolerance, hue_tolerance + hue_softness, hue_diff);
	float saturation_mask = smoothstep(min_saturation * 0.5, min_saturation, pixel_hsv.y);
	float mask = hue_mask * saturation_mask;

	COLOR = vec4(mix(pixel.rgb, recolored, mask), pixel.a * tint.a);
}