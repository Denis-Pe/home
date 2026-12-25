// Forces a window fully opaque, ignoring the alpha the window itself draws with
// (st's alpha patch). Used by the "lem" rule in picom.conf.
#version 330
in vec2 texcoord;
uniform sampler2D tex;

vec4 default_post_processing(vec4 c);

vec4 window_shader() {
	vec2 texsize = textureSize(tex, 0);
	vec4 c = texture2D(tex, texcoord / texsize, 0);
	c.a = 1.0;
	return default_post_processing(c);
}
