# Type providers

`@voltaic::provide "schema/app.sql"` above an inline `module` fills the module with
data types read from a schema: a record per table and an enumeration per SQL `enum`,
or the same from a JSON Schema. The types are ordinary declarations by the time
Lattice sees the program. [doc 124, Type Providers](<../../../docs/124 - 126 - Type Providers.md>) is the design.

A `Provision` is the attribute read: the schema's path and any mappings from a schema
type to a Rust type.

```voltaic
import std.path.{Path, PathBuf}

import voltaic_ast.{Constructor, ConstructorFields, DataDecl, FieldDecl, Ident, Item, ModuleDecl, Program, Span, TypeExpr, Visibility}
import voltaic_diag.Code
import voltaic_lexer.{Trivia, TriviaKind}

import crate.annotate.Unresolved
import crate.json_schema.{json_builtin, read_json_schema}
import crate.schema.{Column, Schema, SchemaError, builtin, canonical, parse_schema, pascal}

ATTRIBUTE : &str = "voltaic::provide"
FORMATS : &[&str] = &["sql", "json"]
MIGRATION : &str = "sql"

@derive Debug Clone PartialEq Eq
pub data Provision
  pub path     String
  pub mappings (Vec (String, String))
```

`is_schema` says whether a path has one of the two schema extensions.

```voltaic
pub is_provide : &Trivia -> bool
is_provide t = t.kind == TriviaKind.Attribute and (t.text.trim!.strip_prefix ATTRIBUTE).is_some_and (rest -> rest.is_empty! or rest.starts_with '(' or rest.trim_start!.starts_with '=')

is_derive : &Trivia -> bool
is_derive t = t.kind == TriviaKind.Attribute and t.text.trim!.starts_with "derive("

pub is_schema : &Path -> bool
is_schema path = path.extension!.is_some_and (e -> FORMATS.iter!.any (f -> e == *f))
```

`provision_of` parses the attribute's text, and its error is the message for a
malformed attribute.

```voltaic
pub provision_of : &str -> Result Provision String
provision_of text = 'done
  shape = String.from "`@voltaic::provide` takes the schema's path as a string, then any type mappings, as in `@voltaic::provide \"schema/app.sql\" uuid = uuid::Uuid`"
  rest  = text.trim!.strip_prefix ATTRIBUTE
  | rest is Some after =
    bare   = (after.trim_start!.strip_prefix '=').map (r -> r.trim!)
    listed = (after.strip_prefix '(').and_then (r -> r.strip_suffix ')')
    | bare.or listed is Some inner =
      parts = split_top inner
      | parts.first! is Some first =
        | (first.trim!.strip_prefix '"').and_then (q -> q.strip_suffix '"') is Some path =
          mappings = Vec.new!
          it = parts.iter!.skip 1
          loop
            Some part = it.next! else break
            Some halves = part.split_once '=' else break 'done Err $ format "`{(part.trim!)}` is not a type mapping: write the SQL type, `=`, and the Rust type, as in `uuid = uuid::Uuid`"
            mappings.push (halves.0.trim!.to_ascii_lowercase!, halves.1.trim!.to_string!)
          Ok (Provision path: path.to_string! mappings: mappings)
        | _                                                                              = Err shape
      | _                          = Err shape
    | _                            = Err shape
  | _                  = Err shape

split_top : &str -> Vec String
split_top text =
  found       = Vec.new!
  current     = String.new!
  depth : i32 = 0
  quoted      = false
  it = text.chars!
  loop
    Some c = it.next! else break
    | not quoted and c == ',' and depth == 0 = found.push (std.mem.take $ &mut current)
    | _                                      =
      | c == '"'                              =
        quoted = not quoted
      | not quoted and (c == '<' or c == '(') = depth += 1
      | not quoted and (c == '>' or c == ')') = depth -= 1
      current.push c
  | not current.trim!.is_empty! = found.push current
  found
```

`provide` expands every provided module and refuses the attribute anywhere else.
`provide_module` does one: resolve the path, load the schema, build the declarations,
and put them in front of what the module already holds. A generated name that the
module already declares is refused. Derives written on the module are passed to the
generator.

```voltaic
pub provide : &mut Program -> &Path -> Vec Unresolved
provide program from =
  open = Vec.new!
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Module m and m.items.is_some!                             = open.extend (provide_module m from)
    | (voltaic_ast.leading item).iter!.find (t -> is_provide t) is Some hook = open.push (refusal "provide" hook.span Code.ProvideShape $ String.from "`@voltaic::provide` goes above an inline `module`, whose body the provider fills: `@voltaic::provide \"schema/app.sql\"`, then `module db` and its body")
  open

provide_module : &mut ModuleDecl -> &Path -> Vec Unresolved
provide_module m from = 'done
  | (m.leading.iter!.find (t -> is_provide t)).cloned! is Some hook =
    name = m.name.text.clone!
    span = hook.span
    read = provision_of $ &hook.text
    | &read is Err shown = vec $ refusal (&name) span Code.ProvideShape $ shown.clone!
    | _                  =
      | read is Ok asked =
        shown = asked.path.clone!
        found = resolved from $ &shown
        | &found is Err why = vec $ refusal (&name) span Code.ProvidePath $ why.clone!
        | _                 =
          | found is Ok path =
            loaded = schema_at (&path) $ &shown
            | &loaded is Err e = vec $ refusal (&name) span e.0 $ e.1.clone!
            | _                =
              | loaded is Ok schema =
                derives : Vec Trivia = (m.leading.iter!.filter (t -> is_derive t)).cloned!.collect!
                built = declarations (&schema) (&asked) derives.as_slice! span $ &shown
                | &built is Err e = vec $ refusal (&name) span e.0 $ e.1.clone!
                | _               =
                  | built is Ok items =
                    existing = m.items.get_or_insert_with Vec.new
                    it = items.iter!
                    loop
                      Some generated = it.next! else break
                      | item_name generated is Some named and existing.iter!.any (i -> (item_name i).is_some_and (n -> n == named)) =
                        break 'done vec $ refusal (&name) span Code.SchemaName $ format "`{shown}` declares `{named}`, and `module {name}` already has an item of that name"
                    all = items
                    all.append existing
                    *existing = all
                    m.leading.retain (t -> not is_provide t and not is_derive t)
                    Vec.new!
                  | _                 = Vec.new!
              | _                   = Vec.new!
          | _                = Vec.new!
      | _                = Vec.new!
  | _                                                               = Vec.new!
```

`schema_at` loads the schema a path names, and `migrations` lists the SQL files of a
migration directory. `placed` words a schema error with its file and line.

```voltaic
schema_at : &Path -> &str -> Result Schema (Code, String)
schema_at path shown =
  | path.is_dir!       =
    files     = (migrations path shown).map_err (why -> (Code.ProvidePath, why))
    mut text  = String.new!
    mut marks = Vec.new!
    it = files.iter!
    loop
      Some file = it.next! else break
      label = file.file_name!.map_or_else String.new (n -> n.to_string_lossy!.to_string!)
      held  = (std.fs.read_to_string file).map_err (e -> (Code.ProvidePath, format "cannot read `{shown}/{label}`: {e}"))
      marks.push (text.lines!.count!, label)
      text.push_str $ &held
      | not held.ends_with '\n' = text.push '\n'
      text.push_str ";\n"
    (parse_schema $ &text).map_err (e -> (Code.SchemaSyntax, placed (&e) marks.as_slice! shown))
  | not is_schema path = Err (Code.ProvideShape, format "no provider reads `{shown}`: the formats are SQL DDL in a `.sql` file, a directory of `.sql` migrations, and JSON Schema in a `.json` file")
  | _                  =
    source = (std.fs.read_to_string path).map_err (e -> (Code.ProvidePath, format "cannot read `{shown}`: {e}"))
    parsed =
      | path.extension!.is_some_and (e -> e == "json") = ~read_json_schema $ &source
      | _                                              = ~parse_schema $ &source
    parsed.map_err (e -> (Code.SchemaSyntax, format "line {e.line} of `{shown}`: {e.message}"))

placed : &SchemaError -> &[(usize, String)] -> &str -> String
placed e marks shown =
  | marks.iter!.rev!.find (m -> m.0 < e.line) is Some mark =
    within = e.line - mark.0
    format "line {within} of `{shown}/{mark.1}`: {e.message}"
  | _                                                      = format "line {e.line} of `{shown}`: {e.message}"

pub(crate) migrations : &Path -> &str -> Result (Vec PathBuf) String
migrations dir shown = 'done
  entries             = (std.fs.read_dir dir).map_err (e -> format "cannot read the directory `{shown}`: {e}")
  found : Vec PathBuf = Vec.new!
  it = entries.flatten!
  loop
    Some held = it.next! else break
    path = held.path!
    | not path.extension!.is_some_and (e -> e == MIGRATION) or held.file_name!.to_string_lossy!.starts_with '.' = ()
    | _                                                                                                         =
      real = path.canonicalize!.map_err (e -> format "cannot read a migration of `{shown}`: {e}")
      | not real.starts_with dir or not real.is_file! =
        label = held.file_name!.to_string_lossy!.to_string!
        break 'done Err $ format "`{shown}/{label}` is a symbolic link out of `{shown}`, or not a file: a migration must live in the directory that is provided"
      found.push real
  found.sort!
  | found.is_empty! = Err $ format "the directory `{shown}` holds no `.sql` file, so there is no migration to read"
  | _               = Ok found
```

`declarations` generates the items. `type_name` turns a schema name into a type name
and `column_type` a column into a field type, consulting the attribute's mappings and
the built-in tables of [`schema`](schema.vlt.md) and
[`json_schema`](json_schema.vlt.md).

```voltaic
item_name : &Item -> Option String
item_name (Item.Fn f)   = Some $ f.name.text.clone!
item_name (Item.Data d) = Some $ d.name.text.clone!
item_name (Item.Type t) = Some $ t.name.text.clone!
item_name _             = None

refusal : &str -> Span -> Code -> String -> Unresolved
refusal name span code shown = Unresolved name: name.to_string! shown: shown span: span code: code related: Vec.new!

declarations : &Schema -> &Provision -> &[Trivia] -> Span -> &str -> Result (Vec Item) (Code, String)
declarations schema asked derives span shown = 'done
  mut items          = Vec.new!
  names : Vec String = Vec.new!
  it = schema.enums.iter!
  loop
    Some e = it.next! else break
    named = (~type_name (&e.name) e.line shown $ &names)?
    names.push named.clone!
    mut variants            = Vec.new!
    mut labels : Vec String = Vec.new!
    it1 = e.labels.iter!
    loop
      Some label = it1.next! else break
      variant = pascal label
      | not starts_upper (&variant) =
        break 'done Err (Code.SchemaName, format "line {e.line} of `{shown}`: the label `'{label}'` of `{e.name}` has no Rust name, because it does not begin with a letter")
      | labels.contains (&variant)  =
        break 'done Err (Code.SchemaName, format "line {e.line} of `{shown}`: two labels of `{e.name}` both become `{variant}`")
      labels.push variant.clone!
      variants.push (constructor variant ConstructorFields.Unit span)
    items.push (Item.Data $ data_decl named variants derives span)
  it = schema.tables.iter!
  loop
    Some t = it.next! else break
    named = (~type_name (&t.name) t.line shown $ &names)?
    names.push named.clone!
    mut fields = Vec.new!
    it1 = t.columns.iter!
    loop
      Some c = it1.next! else break
      ty = column_type c schema asked shown
      fields.push (FieldDecl
        name: ident c.name.clone! span
        ty: TypeExpr text: ty span: span
        visibility: Visibility.Public
        leading: Vec.new!
        span: span)
    record = constructor named.clone! (ConstructorFields.Record fields) span
    items.push (Item.Data $ data_decl named (vec record) derives span)
  Ok items

type_name : &str -> usize -> &str -> &[String] -> Result String (Code, String)
type_name written line shown taken =
  named = pascal written
  | not starts_upper (&named) = Err (Code.SchemaName, format "line {line} of `{shown}`: `{written}` has no Rust type name, because it does not begin with a letter")
  | taken.contains (&named)   = Err (Code.SchemaName, format "line {line} of `{shown}`: `{written}` becomes `{named}`, which an earlier table or type already is")
  | _                         = Ok named

starts_upper : &str -> bool
starts_upper name = name.chars!.next!.is_some_and (c -> c.is_ascii_uppercase!)

column_type : &Column -> &Schema -> &Provision -> &str -> Result String (Code, String)
column_type c schema asked shown = 'done
  key     = canonical $ &c.ty
  short   = ((key.rsplit ':').next!.unwrap_or (&key)).to_ascii_lowercase!.replace '-' "_"
  defined = schema.enums.iter!.any (e -> e.name == key) or schema.tables.iter!.any (t -> t.name == key)
  element =
    | c.refers and defined                                                        = pascal $ &key
    | c.refers                                                                    =
      break 'done Err (Code.SchemaType, format "line {c.line} of `{shown}`: `{c.name}` refers to `{key}`, which the schema does not define under `$defs`")
    | asked.mappings.iter!.find (m -> m.0 == short) is Some m                     = m.1.clone!
    | schema.enums.iter!.find (e -> e.name.eq_ignore_ascii_case (&key)) is Some e = pascal $ &e.name
    | (builtin $ &key).or (json_builtin $ &key) is Some known                     = known.to_string!
    | _                                                                           =
      break 'done Err (Code.SchemaType, format "line {c.line} of `{shown}`: the column `{c.name}` is a `{key}`, which has no type in `std`: name one on the attribute, as in `@voltaic::provide \"{shown}\" {key} = some_crate::Type`")
  base  = element
  depth = 0
  loop
    | depth == c.list =
      break
    base = format "Vec<{base}>"
    depth += 1
  | c.nullable = Ok $ format "Option<{base}>"
  | _          = Ok base
```

Syntax builders for the generated declarations.

```voltaic
ident : String -> Span -> Ident
ident text span = Ident text: text span: span

constructor : String -> ConstructorFields -> Span -> Constructor
constructor name fields span = Constructor
  name: ident name span
  fields: fields
  field_visibility: Vec.new!
  message: None
  from: false
  leading: Vec.new!
  span: span

data_decl : String -> Vec Constructor -> &[Trivia] -> Span -> DataDecl
data_decl name constructors derives span = DataDecl
  name: ident name span
  generics: Vec.new!
  constructors: constructors
  derives: Vec.new!
  no_copy: false
  is_newtype: false
  is_union: false
  visibility: Visibility.Public
  span: span
  leading: derives.to_vec!
  refinement: None
  params: Vec.new!
  bounds: Vec.new!
  range: None
```

`resolved` finds the schema file from the path written in the attribute.

```voltaic
pub(crate) resolved : &Path -> &str -> Result PathBuf String
resolved from written =
  asked = Path.new written
  | asked.is_absolute! = Err $ format "`{written}` is an absolute path: a schema is named relative to the `.vlt` that provides it"
  | _                  =
    base = (from.parent!.filter (p -> not p.as_os_str!.is_empty!)).unwrap_or (Path.new ".")
    real = (base.join asked).canonicalize!.map_err (e -> format "cannot read `{written}`, relative to the `.vlt`: {e}")
    home = base.canonicalize!.map_err (e -> format "cannot resolve the directory of the `.vlt`: {e}")
    root = repository_of $ &home
    | not real.starts_with (&root) = Err $ format "`{written}` leads outside the repository, through `..` or a symbolic link: a schema must live inside it"
    | _                            = Ok real

repository_of : &Path -> PathBuf
repository_of home = 'done
  it = home.ancestors!
  loop
    Some at = it.next! else break
    | (at.join ".git").exists! =
      break 'done at.to_path_buf!
  home.to_path_buf!
```

What a build has to watch: `provided_paths` lists the schema files a program reads,
and `watched_by` and `provided_by` do the same starting from a source's path.

```voltaic
pub provided_paths : &Program -> &Path -> Vec PathBuf
provided_paths program from =
  found = Vec.new!
  it = (provided_roots program from).into_iter!
  loop
    Some path = it.next! else break
    | path.is_dir! = found.extend (migrations (&path) "").unwrap_or_default!
    | _            = found.push path
  found

provided_roots : &Program -> &Path -> Vec PathBuf
provided_roots program from =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | (voltaic_ast.leading item).iter!.find (t -> is_provide t) is Some hook and (provision_of $ &hook.text) is Ok asked and (resolved from $ &asked.path) is Ok path = found.push path
  found

pub watched_by : &Path -> Vec PathBuf
watched_by source =
  | std.fs.read_to_string source is Ok raw =
    text = crate.literate.voltaic_text source raw
    | (voltaic_parser.parse_source $ &text) is Ok program = provided_roots (&program) source
    | _                                                   = Vec.new!
  | _                                      = Vec.new!
```

`module_listing` describes each item of a provided module as a name and its shape, for
the tools that show what a provider generated.

```voltaic
pub module_listing : &Program -> Vec (String, String, String)
module_listing program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Module m and &m.items is Some members =
      each = members.iter!
      loop
        Some member = each.next! else break
        | member is Item.Data d                    = found.push (m.name.text.clone!, d.name.text.clone!, data_shape d)
        | member is Item.Fn f and f.owner.is_none! = found.push (m.name.text.clone!, f.name.text.clone!, fn_shape f)
        | _                                        = ()
  found

data_shape : &DataDecl -> String
data_shape d =
  | d.constructors.len! == 1 and &d.constructors[0].fields is ConstructorFields.Record fields =
    shown : Vec String = (fields.iter!.map (f -> format "{f.name.text} : {(f.ty.text.trim!)}")).collect!
    format "data {{ {(shown.join ", ")} }}"
  | _                                                                                         =
    names : Vec String = (d.constructors.iter!.map (c -> c.name.text.clone!)).collect!
    format "data = {(names.join " | ")}"

fn_shape : &voltaic_ast.FnDecl -> String
fn_shape f =
  parts : Vec String = (f.sig.params.iter!.map (p -> p.ty.as_ref!.map_or (String.from "_") (t -> t.text.trim!.to_string!))).collect!
  parts.push (f.sig.ret.as_ref!.map_or (String.from "()") (t -> t.text.trim!.to_string!))
  parts.join " -> "

pub provided_by : &Path -> Vec PathBuf
provided_by source =
  | std.fs.read_to_string source is Ok raw =
    text = crate.literate.voltaic_text source raw
    | (voltaic_parser.parse_source $ &text) is Ok program = provided_paths (&program) source
    | _                                                   = Vec.new!
  | _                                      = Vec.new!

test "the attribute reads its path and its mappings"
  read = .expect "should read" $ provision_of "voltaic::provide(\"schema/app.sql\", uuid = uuid::Uuid, json = std::collections::BTreeMap<String, String>)"
  assert_eq read.path "schema/app.sql"
  assert_eq read.mappings.len! 2
  assert_eq read.mappings[1].1 "std::collections::BTreeMap<String, String>"

test "a path alone is read in the spelling the lexer gives it"
  read = .expect "should read" $ provision_of "voltaic::provide = \"schema/app.sql\""
  assert_eq read.path "schema/app.sql"
  assert $ read.mappings.is_empty!

test "an attribute with no path is refused"
  assert $ (provision_of "voltaic::provide").is_err!
  assert $ (provision_of "voltaic::provide(uuid = Uuid)").is_err!

test "an absolute path is refused"
  failed = .expect_err "should refuse" $ resolved (Path.new "a.vlt") "/etc/passwd"
  assert (failed.contains "absolute") "{failed}"

test "a directory provides its migrations in name order, and nothing else"
  dir = std.env.temp_dir!.join (format "voltaic-migrations-{(std.process.id!)}")
  (std.fs.remove_dir_all $ &dir).ok!
  (std.fs.create_dir_all $ &dir).expect "should create the directory"
  real = .expect "should resolve" $ dir.canonicalize!
  assert $ (migrations (&real) "m").is_err!
  (std.fs.write (real.join "002_b.sql") "").expect "should write"
  (std.fs.write (real.join "001_a.sql") "").expect "should write"
  (std.fs.write (real.join "notes.txt") "").expect "should write"
  found = .expect "should list" $ migrations (&real) "m"
  (std.fs.remove_dir_all $ &dir).ok!
  names : Vec String = (found.iter!.map (p -> p.file_name!.map_or_else String.new (n -> n.to_string_lossy!.to_string!))).collect!
  assert_eq names (vec "001_a.sql".to_string! "002_b.sql".to_string!)

test "a failure in a migration names its file and the line within it"
  marks = vec (0, "001_a.sql".to_string!) (4, "002_b.sql".to_string!)
  early = SchemaError line: 3 message: "early".to_string!
  late  = SchemaError line: 6 message: "late".to_string!
  assert_eq (placed (&early) marks.as_slice! "m") "line 3 of `m/001_a.sql`: early"
  assert_eq (placed (&late) marks.as_slice! "m") "line 2 of `m/002_b.sql`: late"
```
