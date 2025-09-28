shader_type spatial;

// get inspiration here https://github.com/eldskald/godot4-cel-shader

uniform vec3 albedo : source_color = vec3(1.0);
uniform float roughness = 1.0;
uniform float metallic = 0.0;

// TODO add rim lighting

#include "toon_light.gdshaderinc"
#include "oklab_color.gdshaderinc"

void fragment() {
	
	ALBEDO = albedo;
	
	vec3 surface_color = albedo;
	vec3 surface_oklab = linear_to_oklab(srgb_to_linear(surface_color));
	vec3 target_oklab = alter_oklab_clamped(surface_oklab, 0.0, 1.0, -0.02, 1.0, 0.1);
	vec3 target_srgb = linear_to_srgb(oklab_to_linear(target_oklab));
	//ALBEDO = target_srgb;

}

void light() {
	
	DIFFUSE_LIGHT += toon_diffuse(
		ALBEDO,
		NORMAL,
		LIGHT,
		ATTENUATION,
		LIGHT_COLOR
	);
	
	SPECULAR_LIGHT += toon_specular(
		roughness,
		metallic,
		ALBEDO,
		VIEW,
		NORMAL,
		LIGHT,
		ATTENUATION,
		LIGHT_COLOR,
		false
	);
	
}
