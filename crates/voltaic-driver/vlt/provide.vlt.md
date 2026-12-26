# Type providers

`@voltaic::provide "schema/app.sql"` above an inline `module` fills the module with
data types read from a schema: a record per table and an enumeration per SQL `enum`,
or the same from a JSON Schema. The types are ordinary declarations by the time
Lattice sees the program. [doc 124, Type Providers](<../../../docs/124 - 126 - Type Providers.md>) is the design.

A `Provision` is the attribute read: the schema's path and any mappings from a schema
type to a Rust type.

```voltaic
import std::path::{Path, PathBuf}

import voltaic_ast::{Constructor, ConstructorFields, DataDecl, FieldDecl, Ident, Item, ModuleDecl, Program, Span, TypeExpr, Visibility}
import voltaic_diag::Code
import voltaic_lexer::{Trivia, TriviaKind}

import crate::annotate::Unresolved
import crate::json_schema::{json_builtin, read_json_schema}
import crate::schema::{Column, Schema, SchemaError, builtin, canonical, parse_schema, pascal}

const ATTRIBUTE : &str = "voltaic::provide"
const FORMATS : &[&str] = &["sql", "json"]
const MIGRATION : &str = "sql"

@derive Debug Clone PartialEq Eq
pub data Provision
  pub path     String
  pub mappings (Vec (String, String))
```

`is_schema` says whether a path has one of the two schema extensions.

```voltaic
pub is_provide : &Trivia -> bool
is_provide t = t.kind == TriviaKind::Attribute && (t.text.trim ().strip_prefix ATTRIBUTE).is_some_and (\rest -> rest.is_empty () || rest.starts_with '(' || rest.trim_start ().starts_with '=')

is_derive : &Trivia -> bool
is_derive t = t.kind == TriviaKind::Attribute && t.text.trim ().starts_with "derive("

pub is_schema : &Path -> bool
is_schema path = path.extension ().is_some_and (\e -> FORMATS.iter ().any (\f -> e == *f))
```

`provision_of` parses the attribute's text, and its error is the message for a
malformed attribute.

```voltaic
pub provision_of : &str -> Result Provision String
provision_of text =
  shape = String::from "`@voltaic::provide` takes the schema's path as a string, then any type mappings, as in `@voltaic::provide \"schema/app.sql\" uuid = uuid::Uuid`"
  rest  = text.trim ().strip_prefix ATTRIBUTE
  Some after = rest else return Err shape
  bare   = (after.trim_start ().strip_prefix '=').map (\r -> r.trim ())
  listed = (after.strip_prefix '(').and_then (\r -> r.strip_suffix ')')
  Some inner = bare.or listed else return Err shape
  parts = split_top inner
  Some first = parts.first () else return Err shape
  Some path = (first.trim ().strip_prefix '"').and_then (\q -> q.strip_suffix '"') else return Err shape
  mut mappings = Vec::new ()
  mut it = parts.iter ().skip 1
  loop
    Some part = it.next () else break
    Some halves = part.split_once '=' else return Err $ format! \-> "`{(part.trim ())}` is not a type mapping: write the SQL type, `=`, and the Rust type, as in `uuid = uuid::Uuid`"
    mappings.push (halves.0.trim ().to_ascii_lowercase (), halves.1.trim ().to_string ())
  Ok (Provision {
    path = path.to_string (),
    mappings,
  })

split_top : &str -> Vec String
split_top text =
  mut found       = Vec::new ()
  mut current     = String::new ()
  mut depth : i32 = 0
  mut quoted      = false
  mut it = text.chars ()
  loop
    Some c = it.next () else break
    | c == '"'                          = quoted := !quoted
    | !quoted && (c == '<' || c == '(') = depth += 1
    | !quoted && (c == '>' || c == ')') = depth -= 1
    | !quoted && c == ',' && depth == 0 =
      found.push (std::mem::take $ &mut current)
      continue
    current.push c
  | !current.trim ().is_empty () = found.push current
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
  mut open = Vec::new ()
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    | item is Item::Module m && m.items.is_some () =
      open.extend (provide_module m from)
      continue
    Some hook = (voltaic_ast::leading item).iter ().find (\t -> is_provide t) else continue
    open.push (refusal "provide" hook.span Code::ProvideShape $ String::from "`@voltaic::provide` goes above an inline `module`, whose body the provider fills: `@voltaic::provide \"schema/app.sql\"`, then `module db` and its body")
  open

provide_module : &mut ModuleDecl -> &Path -> Vec Unresolved
provide_module m from =
  Some hook = (m.leading.iter ().find (\t -> is_provide t)).cloned () else return Vec::new ()
  name = m.name.text.clone ()
  span = hook.span
  read = provision_of $ &hook.text
  | &read is Err shown =
    return vec! \-> refusal (&name) span Code::ProvideShape $ shown.clone ()
  Ok asked = read else return Vec::new ()
  shown = asked.path.clone ()
  found = resolved from $ &shown
  | &found is Err why =
    return vec! \-> refusal (&name) span Code::ProvidePath $ why.clone ()
  Ok path = found else return Vec::new ()
  loaded = schema_at (&path) $ &shown
  | &loaded is Err e =
    return vec! \-> refusal (&name) span e.0 $ e.1.clone ()
  Ok schema = loaded else return Vec::new ()
  derives : Vec Trivia = (m.leading.iter ().filter (\t -> is_derive t)).cloned ().collect ()
  built = declarations (&schema) (&asked) (derives.as_slice ()) span $ &shown
  | &built is Err e =
    return vec! \-> refusal (&name) span e.0 $ e.1.clone ()
  Ok items = built else return Vec::new ()
  existing = m.items.get_or_insert_with Vec::new
  mut it = items.iter ()
  loop
    Some generated = it.next () else break
    Some named = item_name generated else continue
    | existing.iter ().any (\i -> (item_name i).is_some_and (\n -> n == named)) =
      return vec! \-> refusal (&name) span Code::SchemaName $ format! \-> "`{shown}` declares `{named}`, and `module {name}` already has an item of that name"
  mut all = items
  all.append existing
  *existing := all
  m.leading.retain (\t -> !is_provide t && !is_derive t)
  Vec::new ()
```

`schema_at` loads the schema a path names, and `migrations` lists the SQL files of a
migration directory. `placed` words a schema error with its file and line.

```voltaic
schema_at : &Path -> &str -> Result Schema (Code, String)
schema_at path shown =
  | path.is_dir ()  =
    files     = ((migrations path shown).map_err (\why -> (Code::ProvidePath, why)))?
    mut text  = String::new ()
    mut marks = Vec::new ()
    mut it = files.iter ()
    loop
      Some file = it.next () else break
      label = file.file_name ().map_or_else String::new (\n -> n.to_string_lossy ().to_string ())
      held  = ((std::fs::read_to_string file).map_err (\e -> (Code::ProvidePath, format! \-> "cannot read `{shown}/{label}`: {e}")))?
      marks.push (text.lines ().count (), label)
      text.push_str $ &held
      | !held.ends_with '\n' = text.push '\n'
      text.push_str ";\n"
    return (parse_schema $ &text).map_err (\e -> (Code::SchemaSyntax, placed (&e) (marks.as_slice ()) shown))
  | !is_schema path =
    return Err (Code::ProvideShape, format! \-> "no provider reads `{shown}`: the formats are SQL DDL in a `.sql` file, a directory of `.sql` migrations, and JSON Schema in a `.json` file")
  source = ((std::fs::read_to_string path).map_err (\e -> (Code::ProvidePath, format! \-> "cannot read `{shown}`: {e}")))?
  parsed =
    | path.extension ().is_some_and (\e -> e == "json") = read_json_schema $ &source
    | _                                                 = parse_schema $ &source
  parsed.map_err (\e -> (Code::SchemaSyntax, format! \-> "line {e.line} of `{shown}`: {e.message}"))

placed : &SchemaError -> &[(usize, String)] -> &str -> String
placed e marks shown =
  Some mark = marks.iter ().rev ().find (\m -> m.0 < e.line) else return format! \-> "line {e.line} of `{shown}`: {e.message}"
  within = e.line - mark.0
  format! \-> "line {within} of `{shown}/{mark.1}`: {e.message}"

pub(crate) migrations : &Path -> &str -> Result (Vec PathBuf) String
migrations dir shown =
  entries = ((std::fs::read_dir dir).map_err (\e -> format! \-> "cannot read the directory `{shown}`: {e}"))?
  mut found : Vec PathBuf = Vec::new ()
  mut it = entries
  loop
    Some entry = it.next () else break
    Ok held = entry else continue
    path = held.path ()
    | !path.extension ().is_some_and (\e -> e == MIGRATION) || held.file_name ().to_string_lossy ().starts_with '.' =
      continue
    real = (path.canonicalize ().map_err (\e -> format! \-> "cannot read a migration of `{shown}`: {e}"))?
    | !real.starts_with dir || !real.is_file () =
      label = held.file_name ().to_string_lossy ().to_string ()
      return Err $ format! \-> "`{shown}/{label}` is a symbolic link out of `{shown}`, or not a file: a migration must live in the directory that is provided"
    found.push real
  found.sort ()
  | found.is_empty () =
    return Err $ format! \-> "the directory `{shown}` holds no `.sql` file, so there is no migration to read"
  Ok found
```

`declarations` generates the items. `type_name` turns a schema name into a type name
and `column_type` a column into a field type, consulting the attribute's mappings and
the built-in tables of [`schema`](schema.vlt.md) and
[`json_schema`](json_schema.vlt.md).

```voltaic
item_name : &Item -> Option String
item_name (Item::Fn f) = Some $ f.name.text.clone ()
item_name (Item::Data d) = Some $ d.name.text.clone ()
item_name (Item::Type t) = Some $ t.name.text.clone ()
item_name _ = None

refusal : &str -> Span -> Code -> String -> Unresolved
refusal name span code shown = Unresolved {
  name = name.to_string (),
  shown,
  span,
  code,
  related = Vec::new (),
}

declarations : &Schema -> &Provision -> &[Trivia] -> Span -> &str -> Result (Vec Item) (Code, String)
declarations schema asked derives span shown =
  mut items = Vec::new ()
  mut names : Vec String = Vec::new ()
  mut it = schema.enums.iter ()
  loop
    Some e = it.next () else break
    named = (type_name (&e.name) e.line shown $ &names)?
    names.push (named.clone ())
    mut variants            = Vec::new ()
    mut labels : Vec String = Vec::new ()
    mut it1 = e.labels.iter ()
    loop
      Some label = it1.next () else break
      variant = pascal label
      | !starts_upper (&variant)   =
        return Err (Code::SchemaName, format! \-> "line {e.line} of `{shown}`: the label `'{label}'` of `{e.name}` has no Rust name, because it does not begin with a letter")
      | labels.contains (&variant) =
        return Err (Code::SchemaName, format! \-> "line {e.line} of `{shown}`: two labels of `{e.name}` both become `{variant}`")
      labels.push (variant.clone ())
      variants.push (constructor variant ConstructorFields::Unit span)
    items.push (Item::Data $ data_decl named variants derives span)
  mut it = schema.tables.iter ()
  loop
    Some t = it.next () else break
    named = (type_name (&t.name) t.line shown $ &names)?
    names.push (named.clone ())
    mut fields = Vec::new ()
    mut it1 = t.columns.iter ()
    loop
      Some c = it1.next () else break
      ty = (column_type c schema asked shown)?
      fields.push (FieldDecl {
        name = ident (c.name.clone ()) span,
        ty = TypeExpr {
          text = ty,
          span,
        },
        visibility = Visibility::Public,
        leading = Vec::new (),
        span,
      })
    record = constructor (named.clone ()) (ConstructorFields::Record fields) span
    items.push (Item::Data $ data_decl named (vec! \-> record) derives span)
  Ok items

type_name : &str -> usize -> &str -> &[String] -> Result String (Code, String)
type_name written line shown taken =
  named = pascal written
  | !starts_upper (&named)  =
    return Err (Code::SchemaName, format! \-> "line {line} of `{shown}`: `{written}` has no Rust type name, because it does not begin with a letter")
  | taken.contains (&named) =
    return Err (Code::SchemaName, format! \-> "line {line} of `{shown}`: `{written}` becomes `{named}`, which an earlier table or type already is")
  Ok named

starts_upper : &str -> bool
starts_upper name = name.chars ().next ().is_some_and (\c -> c.is_ascii_uppercase ())

column_type : &Column -> &Schema -> &Provision -> &str -> Result String (Code, String)
column_type c schema asked shown =
  key     = canonical $ &c.ty
  short   = ((key.rsplit ':').next ().unwrap_or (&key)).to_ascii_lowercase ().replace '-' "_"
  defined = schema.enums.iter ().any (\e -> e.name == key) || schema.tables.iter ().any (\t -> t.name == key)
  element =
    | c.refers && defined                                                            = pascal $ &key
    | c.refers                                                                       =
      return Err (Code::SchemaType, format! \-> "line {c.line} of `{shown}`: `{c.name}` refers to `{key}`, which the schema does not define under `$defs`")
    | asked.mappings.iter ().find (\m -> m.0 == short) is Some m                     = m.1.clone ()
    | schema.enums.iter ().find (\e -> e.name.eq_ignore_ascii_case (&key)) is Some e = pascal $ &e.name
    | (builtin $ &key).or (json_builtin $ &key) is Some known                        = known.to_string ()
    | _                                                                              =
      return Err (Code::SchemaType, format! \-> "line {c.line} of `{shown}`: the column `{c.name}` is a `{key}`, which has no type in `std`: name one on the attribute, as in `@voltaic::provide \"{shown}\" {key} = some_crate::Type`")
  mut base  = element
  mut depth = 0
  loop
    | depth == c.list =
      break
    base := format! \-> "Vec<{base}>"
    depth += 1
  | c.nullable =
    return Ok $ format! \-> "Option<{base}>"
  Ok base
```

Syntax builders for the generated declarations.

```voltaic
ident : String -> Span -> Ident
ident text span = Ident {
  text,
  span,
}

constructor : String -> ConstructorFields -> Span -> Constructor
constructor name fields span = Constructor {
  name = ident name span,
  fields,
  field_visibility = Vec::new (),
  message = None,
  from = false,
  leading = Vec::new (),
  span,
}

data_decl : String -> Vec Constructor -> &[Trivia] -> Span -> DataDecl
data_decl name constructors derives span = DataDecl {
  name = ident name span,
  generics = Vec::new (),
  constructors,
  derives = Vec::new (),
  no_copy = false,
  is_newtype = false,
  is_union = false,
  visibility = Visibility::Public,
  span,
  leading = derives.to_vec (),
  refinement = None,
  params = Vec::new (),
  bounds = Vec::new (),
  range = None,
}
```

`resolved` finds the schema file from the path written in the attribute.

```voltaic
pub(crate) resolved : &Path -> &str -> Result PathBuf String
resolved from written =
  asked = Path::new written
  | asked.is_absolute () =
    return Err $ format! \-> "`{written}` is an absolute path: a schema is named relative to the `.vlt` that provides it"
  base = (from.parent ().filter (\p -> !p.as_os_str ().is_empty ())).unwrap_or (Path::new ".")
  real = ((base.join asked).canonicalize ().map_err (\e -> format! \-> "cannot read `{written}`, relative to the `.vlt`: {e}"))?
  home = (base.canonicalize ().map_err (\e -> format! \-> "cannot resolve the directory of the `.vlt`: {e}"))?
  root = repository_of $ &home
  | !real.starts_with (&root) =
    return Err $ format! \-> "`{written}` leads outside the repository, through `..` or a symbolic link: a schema must live inside it"
  Ok real

repository_of : &Path -> PathBuf
repository_of home =
  mut it = home.ancestors ()
  loop
    Some at = it.next () else break
    | (at.join ".git").exists () =
      return at.to_path_buf ()
  home.to_path_buf ()
```

What a build has to watch: `provided_paths` lists the schema files a program reads,
and `watched_by` and `provided_by` do the same starting from a source's path.

```voltaic
pub provided_paths : &Program -> &Path -> Vec PathBuf
provided_paths program from =
  mut found = Vec::new ()
  mut it = (provided_roots program from).into_iter ()
  loop
    Some path = it.next () else break
    | path.is_dir () = found.extend ((migrations (&path) "").unwrap_or_default ())
    | _              = found.push path
  found

provided_roots : &Program -> &Path -> Vec PathBuf
provided_roots program from =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Some hook = (voltaic_ast::leading item).iter ().find (\t -> is_provide t) else continue
    Ok asked = provision_of $ &hook.text else continue
    Ok path = resolved from $ &asked.path else continue
    found.push path
  found

pub watched_by : &Path -> Vec PathBuf
watched_by source =
  Ok raw = std::fs::read_to_string source else return Vec::new ()
  text = crate::literate::voltaic_text source raw
  Ok program = voltaic_parser::parse_source $ &text else return Vec::new ()
  provided_roots (&program) source
```

`module_listing` describes each item of a provided module as a name and its shape, for
the tools that show what a provider generated.

```voltaic
pub module_listing : &Program -> Vec (String, String, String)
module_listing program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Module m = item else continue
    Some members = &m.items else continue
    mut each = members.iter ()
    loop
      Some member = each.next () else break
      | member is Item::Data d                     = found.push (m.name.text.clone (), d.name.text.clone (), data_shape d)
      | member is Item::Fn f && f.owner.is_none () = found.push (m.name.text.clone (), f.name.text.clone (), fn_shape f)
      | _                                          = ()
  found

data_shape : &DataDecl -> String
data_shape d =
  | d.constructors.len () == 1 && &d.constructors[0].fields is ConstructorFields::Record fields =
    shown : Vec String = (fields.iter ().map (\f -> format! \-> "{f.name.text} : {(f.ty.text.trim ())}")).collect ()
    return format! \-> "data {{ {(shown.join ", ")} }}"
  names : Vec String = (d.constructors.iter ().map (\c -> c.name.text.clone ())).collect ()
  format! \-> "data = {(names.join " | ")}"

fn_shape : &voltaic_ast::FnDecl -> String
fn_shape f =
  mut parts : Vec String = (f.sig.params.iter ().map (\p -> p.ty.as_ref ().map_or (String::from "_") (\t -> t.text.trim ().to_string ()))).collect ()
  parts.push (f.sig.ret.as_ref ().map_or (String::from "()") (\t -> t.text.trim ().to_string ()))
  parts.join " -> "

pub provided_by : &Path -> Vec PathBuf
provided_by source =
  Ok raw = std::fs::read_to_string source else return Vec::new ()
  text = crate::literate::voltaic_text source raw
  Ok program = voltaic_parser::parse_source $ &text else return Vec::new ()
  provided_paths (&program) source

test "the attribute reads its path and its mappings"
  read = .expect "should read" $ provision_of "voltaic::provide(\"schema/app.sql\", uuid = uuid::Uuid, json = std::collections::BTreeMap<String, String>)"
  assert_eq! \-> read.path \-> "schema/app.sql"
  assert_eq! \-> read.mappings.len () \-> 2
  assert_eq! \-> read.mappings[1].1 \-> "std::collections::BTreeMap<String, String>"

test "a path alone is read in the spelling the lexer gives it"
  read = .expect "should read" $ provision_of "voltaic::provide = \"schema/app.sql\""
  assert_eq! \-> read.path \-> "schema/app.sql"
  assert! \-> read.mappings.is_empty ()

test "an attribute with no path is refused"
  assert! \-> (provision_of "voltaic::provide").is_err ()
  assert! \-> (provision_of "voltaic::provide(uuid = Uuid)").is_err ()

test "an absolute path is refused"
  failed = .expect_err "should refuse" $ resolved (Path::new "a.vlt") "/etc/passwd"
  assert! \-> failed.contains "absolute" \-> "{failed}"

test "a directory provides its migrations in name order, and nothing else"
  dir = (std::env::temp_dir ()).join (format! \-> "voltaic-migrations-{(std::process::id ())}")
  (std::fs::remove_dir_all $ &dir).ok ()
  (std::fs::create_dir_all $ &dir).expect "should create the directory"
  real = .expect "should resolve" $ dir.canonicalize ()
  assert! \-> (migrations (&real) "m").is_err ()
  (std::fs::write (real.join "002_b.sql") "").expect "should write"
  (std::fs::write (real.join "001_a.sql") "").expect "should write"
  (std::fs::write (real.join "notes.txt") "").expect "should write"
  found = .expect "should list" $ migrations (&real) "m"
  (std::fs::remove_dir_all $ &dir).ok ()
  names : Vec String = (found.iter ().map (\p -> p.file_name ().map_or_else String::new (\n -> n.to_string_lossy ().to_string ()))).collect ()
  assert_eq! \-> names \-> vec! \-> "001_a.sql".to_string () \-> "002_b.sql".to_string ()

test "a failure in a migration names its file and the line within it"
  marks = vec! \-> (0, "001_a.sql".to_string ()) \-> (4, "002_b.sql".to_string ())
  early = SchemaError {
    line = 3,
    message = "early".to_string (),
  }
  late = SchemaError {
    line = 6,
    message = "late".to_string (),
  }
  assert_eq! \-> placed (&early) (marks.as_slice ()) "m" \-> "line 3 of `m/001_a.sql`: early"
  assert_eq! \-> placed (&late) (marks.as_slice ()) "m" \-> "line 2 of `m/002_b.sql`: late"
```
