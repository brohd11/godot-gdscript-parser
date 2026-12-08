### Script - GDScriptParser

| API | Purpose / return |
| --- | --- |
| `set_script_path(path)` | Load a script's path and source; call `parse()` afterward. |
| `set_source_code(source)` | Replace source in the parser's buffer; call `parse()` afterward. |
| `set_current_script(script)` + `set_code_edit(code_edit)` | Bind a script resource and an existing editor buffer. |
| `parse(force = false)` | Refresh the parsed structure. |
| `get_classes()` | Array of class access paths: `""` for the root, `"Outer.Inner"` for nested classes. |
| `get_class_object(identifier = "")` | `ParserClass`, or `null` if absent. |
| `get_class_at_line(line)` | Innermost class access path at line |
| `get_function_at_line(line)` | Function name, `"#body"` for a class body, or `""` if no class is found. |
| `get_function_data(identifier_name, line = -1)` | Callable signature dictionary, or `{}` when unresolved. |
| `GDScriptParser.from_cache(script_path, cache_dir = "", code_edit = null)` | Parse data can be cached to disk to save mempory and faster initial parse |

Lines are zero-based. Resolution APIs with `line = -1` use the buffer's caret line;
pass an explicit line for predictable scope selection. Keep the owning parser alive
while using its class/function objects, which hold weak references back to it.

### Class - `ParserClass`

Obtained through `parser.get_class_object(path)`; see [implementation](../../src/parser_class.gd).

| API / property | Purpose / return |
| --- | --- |
| `members`, `constants`, `inner_classes` | Name-keyed declaration metadata dictionaries. |
| `functions` | Function name → `ParserFunc`. |
| `get_members()` / `get_member_data(name, include_inherited = false)` | Merged declarations in script / one declaration's metadata (`null` if absent). |
| `get_member(name)` | Own member; functions return `ParserFunc`, other declarations return metadata, absent names return `null`. |
| `has_function(name)` / `get_function(name)` | Test / retrieve a `ParserFunc`; lookup accepts `"new"` as an alias for `"_init"`. |
| `get_inherited_members()` / `get_inherited_scripts()` | Inherited declaration metadata / base-script paths. |
| `get_member_type(identifier, include_inherited = false)` / `get_member_type_rich(identifier)` | Resolved type string / rich result for a member; rich lookup handles own members. |
| `has_enum(name)` / `get_enum_members(name)` | Test for an enum / retrieve its member dictionary. |
| `has_script_signal(name)` / `get_script_signal_args(name)` | Test for a signal / argument name → type string. |
| `get_lambda_at_line(line, column = -1)` / `get_lambda_stack_at_line(line, column = -1)` | Innermost closure / containing closures ordered outer to inner. |
| `get_in_scope_vars_at_line(line, stack = [], column = -1)` | Visible arguments and locals, accounting for nested lambda shadowing. |

Metadata uses `GDScriptParser.Keys` names such as `member_type`, `line_index`,
`column_index`, `script_path`, `type`, and `assignment`; fields depend on the declaration.
Inner-class metadata is separate from its `ParserClass`: retrieve the latter by access path.

### Func - `ParserFunc`

Obtained through `class_obj.get_function(name)`, lambdas use the same object type.
See [implementation](src/parser_func.gd).

Local vars are mapped on demand. Map them before lookup.

| API / property | Purpose / return |
| --- | --- |
| `name`, `declaration_line`, `end_line`, `is_lambda`, `is_static()` | Identity, source range, and function kind. |
| `get_arguments()` | Argument name → metadata, including `type`, `assignment`, `has_static_type`, and `is_rest`. |
| `get_function_data()` | `{ "func_args": arguments, "func_return": resolved_type, "rest_arg": name }`; rest name is empty when absent. |
| `has_static_return()` | Whether a return annotation exists |
| `get_return_type(inferred = true)` / `get_return_type_rich()` | Resolved return type string / rich result; `inferred = false` returns the raw form. |
| `map_variables()` / `local_vars` | Populate / read all mapped local-variable metadata. |
| `get_in_scope_local_vars(line, column = -1)` | Visible local and argument metadata, keyed by plain name. |
| `get_local_var_type(member_name)` / `get_local_var_type_rich(member_name)` | Resolve a mapped local or argument's type. |
| `get_lambdas()` / `get_lambda(unique_name)` | Immediate closures keyed by binding/source-position identity / one closure. |

Mapped local keys are `name-line-column`; argument keys are plain names. Use
`GDScriptParser.ParserFunc.get_local_var_unique_name_from_data(name, data)` to turn
scope metadata into the key expected by local-type lookup. Pass a column when several
closures or declarations share a line.
