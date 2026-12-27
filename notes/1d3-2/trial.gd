extends SceneTree
func _initialize() -> void:
	var dir := OS.get_cmdline_user_args()[0]
	for name in DirAccess.get_files_at(dir):
		var b := FileAccess.get_file_as_bytes(dir.path_join(name))
		var z := b.compress(FileAccess.COMPRESSION_ZSTD)
		var g := b.compress(FileAccess.COMPRESSION_GZIP)
		assert(z.decompress(b.size(),FileAccess.COMPRESSION_ZSTD)==b)
		assert(g.decompress(b.size(),FileAccess.COMPRESSION_GZIP)==b)
		print("TRIAL ",name," raw=",b.size()," zstd=",z.size()," gzip=",g.size())
	print("TRIAL_OK")
	quit()
