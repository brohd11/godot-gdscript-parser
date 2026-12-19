@tool
extends RefCounted
## A plain-text re-parse must not reenter itself. Refreshing a reused inner class that extends another
## script's inner class resolves the base through member lines; after a typed newline those lines are
## stale, check_member_line rebuilt, and the nested parse nulled _pc under the outer one
## (code_edit_parser.gd "Invalid access ... 'member_map' on ... 'Nil'").
##     load("res://addons/_lib/gdscript_parser/_export_ignore/test/reentrant_parse_test.gd").run_tests()

const DIR := "res://addons/_lib/gdscript_parser/_export_ignore/test/fixtures/"
const DERIVED := DIR + "rp_derived.gd"
const BASE := DIR + "rp_base.gd"


static func run_tests() -> Dictionary:
	var out: Array = []
	return {"result": _run(out), "output": out}


static func _run(out: Array) -> int:
	out.append("\n=============== REENTRANT PARSE (plain-text) ===============")
	var fails := 0
	var parser := _make_parser()
	var cep = parser.get_code_edit_parser()

	# A newline under the extends line shifts every member, as typing Enter does. Setting text emits
	# no text_changed outside the tree, so mark it dirty the way _on_text_changed would.
	var lines: PackedStringArray = parser.code_edit.text.split("\n")
	lines.insert(2, "")
	parser.code_edit.text = "\n".join(lines)
	cep.cache_dirty = true

	var result = cep.parse_text()
	fails += _check(out, "re-parse completes", result is Dictionary and result.has("Keys"), str(result))
	fails += _check(out, "parse state released", cep._pc == null, "")

	var keys = parser.get_class_object("Keys")
	fails += _check(out, "Keys reused", is_instance_valid(keys), "")
	if is_instance_valid(keys):
		fails += _check(out, "Keys extends Base.Keys", keys.extended == "Base.Keys", keys.extended)
		var inherits_base := false
		for path: String in keys.inherited_scripts:
			inherits_base = inherits_base or path.begins_with(BASE)
		fails += _check(out, "Keys inherits rp_base", inherits_base, str(keys.inherited_scripts))

	out.append("\nREENTRANT PARSE: %s" % ("ALL PASS" if fails == 0 else "%d FAILED" % fails))
	return fails


static func _check(out: Array, label: String, ok: bool, detail: String) -> int:
	out.append("  %s  %s%s" % ["PASS" if ok else "FAIL", label, "" if ok or detail == "" else "  (%s)" % detail])
	return 0 if ok else 1


static func _make_parser() -> GDScriptParser:
	var ucd = GDScriptParser.UClassDetail
	if ucd.global_class_registry.is_empty():
		ucd.global_class_registry = ucd.get_all_global_class_paths()
	var parser := GDScriptParser.new()
	parser.set_use_native_backend(false) # the export's path: no GDScriptLanguageService
	parser.set_autoload_cache()
	parser.set_parser_cache({})
	parser.set_parser_cache_size(40)
	parser.active_parser = parser
	parser.set_current_script(load(DERIVED))
	parser.set_source_code(load(DERIVED).source_code)
	parser.parse()
	return parser
