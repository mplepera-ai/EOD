extends RefCounted
## Repo-owned boundary check; scans source and verifies authoritative base types.
static func scan(path: String) -> Dictionary:
	var result: Dictionary = {"files": 0, "violations": []}
	var directory := DirAccess.open(path)
	if directory == null:
		result.violations.append("Missing directory: " + path)
		return result
	for file: String in directory.get_files():
		if not file.ends_with(".gd"):
			continue
		result.files += 1
		var source: String = FileAccess.get_file_as_string(path.path_join(file))
		if forbidden(source):
			result.violations.append(path.path_join(file))
	for folder: String in directory.get_directories():
		var child: Dictionary = scan(path.path_join(folder))
		result.files += child.files
		result.violations.append_array(child.violations)
	return result

static func forbidden(source: String) -> bool:
	var regex := RegEx.new()
	regex.compile("(?m)^\\s*func\\s+_(?:physics_)?process\\s*\\(")
	return regex.search(source) != null or not source.begins_with("extends RefCounted")
