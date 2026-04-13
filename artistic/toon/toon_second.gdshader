shader_type spatial;
render_mode unshaded;

#include "toon_second_inc.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform vec3 albedo: source_color;

void fragment() {
	ALBEDO = toon_second_albedo(albedo, screen_texture, SCREEN_UV);
}
