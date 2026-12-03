extends RefCounted
## Material adaptation for fixed bundled human assets, not public imported worlds.
const TEXTURE_SLOTS = ["albedo_texture", "normal_texture", "roughness_texture", "metallic_texture", "ao_texture"]

static func configure(material: StandardMaterial3D, cache: Dictionary) -> void:
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	for slot in TEXTURE_SLOTS:
		var source: Texture2D = material.get(slot)
		if source == null: continue
		# Normal maps need normalized mip levels; do not reuse a color-map derivative.
		var key := str(source.get_instance_id()) + (":normal" if slot == "normal_texture" else ":color")
		if not cache.has(key):
			var pixels := source.get_image()
			if pixels == null: continue
			if pixels.has_mipmaps():
				cache[key] = source
			else:
				# get_image returns data, but duplicate explicitly to keep the source immutable.
				pixels = pixels.duplicate()
				if pixels.generate_mipmaps(slot == "normal_texture") != OK:
					push_error("Could not generate bundled human texture mipmaps")
					continue
				cache[key] = ImageTexture.create_from_image(pixels)
		material.set(slot, cache[key])
	if material.resource_name in ["Eyebrow", "Eyelash"]:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		material.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_OFF
		material.metallic_specular = 0.1
	elif material.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
		material.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
