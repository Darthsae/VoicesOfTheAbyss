shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, repeat_disable, filter_nearest;
uniform float lev = 16;
uniform float life = 1;

void fragment() {
	COLOR.rgb  = ceil((floor(texture(SCREEN_TEXTURE, UV).rgb * lev * 0.5) / lev * 2.0) * lev * 0.5) / lev * 2.0;
	COLOR.gb *= life;
}