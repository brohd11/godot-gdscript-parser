@tool
extends RefCounted
## Fixture for reentrant_parse_test: an inner class extending another script's inner class, so
## refreshing it resolves `Base` through its member line (script_collection.gd's `Keys` shape).

const Base = preload("res://addons/_lib/gdscript_parser/_export_ignore/test/fixtures/rp_base.gd")

class Keys extends Base.Keys:
	const PATH = &"path"
