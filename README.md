# GDScript Parser

Script structure and type resolution for GDScript. The `GDScriptParser` represents the script.
It holds `ParserClass` which has members and function objects. `ParserFunc` object holds function data.


## Install

Install path: `res://addons/_lib/gdscript_parser`

This plugin uses external dependencies packaged with [GDPackage](https://github.com/brohd11/godot-gdpackage.git),
download the latest package from releases, it includes the required dependencies.

The dependency repos can be found in the require key of [package.cfg](./package.cfg)

You can also use [gdaddon](https://github.com/brohd11/gdaddon) to manage the installation.
It is a TUI package/repo manager that can install and update addons for you.

In your project:
```sh
gdaddon install brohd11/godot-gdscript-parser/release
```

**Optional:** install [godot-gdscript-lsp](https://github.com/brohd11/godot-gdscript-lsp) for better performance, gdaddon can install this for you.

## Quick Start

The parser attaches to a CodeEdit, so it slots into the ScriptEditor well. See EditorGDScriptParser in [godot-editor-parser](https://github.com/brohd11/godot-editor-parser), manages current scripts in the ScriptEditor. 

If no existing CodeEdit is provided, it will create and use a hidden CodeEdit.
This simply makes parsing strings, comments and iterating over the lines far quicker due to using the C++ caches. 

```gdscript
var parser = GDScriptParser.new()
parser.set_script_path("res://example.gd")
parser.parse()

var root = parser.get_class_object()
var class_paths = parser.get_classes()
var type_info = parser.resolve_expression_to_type_rich("self", 0)

var inner_class_obj = parser.get_class_object("InnerClass")
var func_obj = inner_class_obj.get_function("my_func")
```

[API](./_export_ignore/doc/api.md) for Class and Function Objects

### Type resolution

The type resolution attempts to find both the type and the origin of the expression.
Local vars that do not come from else where (ie. a method call), will resolve as just the type (`int`, `String`), as you cannot access them externally.
You can find metadata for local vars in `ParserFunc`.

`parser.resolve_expression_to_type(expression, line = -1, column = -1)` returns an encoded
type string to minimize dictionary allocations. The string can be parser with `GDScriptParser.Utils`.

`res://scripts/my_script.gd.InnerClass::member_name##Node$$INS`

This is kind of hard to read though, so you can also use `parser.resolve_expression_to_type_rich(expression, line = -1, column = -1)`.
It returns a structured dictionary, also used by class/function rich-type helpers:

```gdscript
{
    "type": "",           # String: resolved type or encoded type path.
    "origin": "",         # String: resolved origin/declaration path.
    "is_instance": false  # bool: whether the resolved type carries the instance marker.
    "member_stack": [],   # Array of String: encoded member-resolution trace.
}
```
