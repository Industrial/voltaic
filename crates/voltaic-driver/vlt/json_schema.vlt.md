# A JSON Schema as a provided schema

A type provider can read a JSON Schema file. This module parses JSON, with the line of
every node kept for diagnostics, and reads the schema into the same `Schema` of tables
and enumerations that the SQL reader in [`schema`](schema.vlt.md) produces, so
[`provide`](provide.vlt.md) generates declarations from either. [doc 124, Type Providers](<../../../docs/124 - 126 - Type Providers.md>) is the
design.

`Json` is a JSON value and `Node` a value with its line. A number keeps its text.

```voltaic
import crate::schema::{Column, Enumeration, Schema, SchemaError, Table}

const KINDS : &[&str] = &["integer", "number", "string", "boolean"]
const COMBINATORS : &[&str] = &["oneOf", "anyOf", "allOf", "not", "if", "patternProperties"]
```

A `Reader` is a cursor over the characters. `peek`, `skip` and `expect` are its
primitives, and `failure` builds an error at a line.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Json
  = Null
  | Bool bool
  | Number String
  | Text String
  | List (Vec Node)
  | Object (Vec (String, Node))

@derive Debug Clone PartialEq Eq
pub(crate) data Node
  pub(crate) value Json
  pub(crate) line  usize

  pub(crate) member : &str -> Option (&Node)
  member name =
    | &value is Json::Object members =
      return (members.iter ().find (\m -> m.0 == name)).map (\m -> &m.1)
    None

  pub(crate) text : Option (&str)
  text =
    | &value is Json::Text written =
      return Some $ written.as_str ()
    None

@derive Debug Clone PartialEq Eq
pub(crate) data Reader
  pub(crate) chars (Vec char)
  pub(crate) at    usize
  pub(crate) line  usize

failure : usize -> String -> SchemaError
failure line message = SchemaError {
  line,
  message,
}

peek : &Reader -> Option char
peek r = (r.chars.get r.at).copied ()

skip : &mut Reader -> ()
skip r =
  loop
    Some c = peek r else break
    | !c.is_whitespace () =
      break
    r.line += usize::from $ c == '\n'
    r.at += 1
  ()

expect : &mut Reader -> char -> Result () SchemaError
expect r wanted =
  skip r
  | peek r != Some wanted =
    return Err $ failure r.line $ format! \-> "expected `{wanted}` in the JSON"
  r.at += 1
  Ok ()
```

`parse_json` reads one value and refuses trailing text. `value` dispatches on the first
character to `string`, `object`, `list` or a bare word.

```voltaic
pub(crate) parse_json : &str -> Result Node SchemaError
parse_json text =
  mut r = Reader {
    chars = text.chars ().collect (),
    at = 0,
    line = 1,
  }
  root = (value $ &mut r)?
  skip $ &mut r
  | peek (&r) is Some extra =
    return Err $ failure r.line $ format! \-> "`{extra}` follows the end of the JSON document"
  Ok root

value : &mut Reader -> Result Node SchemaError
value r =
  skip r
  line = r.line
  Some c = peek r else return Err $ failure line $ String::from "the JSON ends where a value should be"
  | c == '{' =
    return object r
  | c == '[' =
    return list r
  | c == '"' =
    written = (string r)?
    return Ok (Node {
      value = Json::Text written,
      line,
    })
  word = bare r
  found =
    | word == "null"                                                                        = Json::Null
    | word == "true"                                                                        = Json::Bool true
    | word == "false"                                                                       = Json::Bool false
    | word.chars ().next ().is_some_and (\first -> first.is_ascii_digit () || first == '-') = Json::Number word
    | _                                                                                     =
      return Err $ failure line $ format! \-> "`{word}` is not a JSON value"
  Ok (Node {
    value = found,
    line,
  })

bare : &mut Reader -> String
bare r =
  mut word = String::new ()
  loop
    Some c = peek r else break
    | !(c.is_alphanumeric () || c == '-' || c == '+' || c == '.') =
      break
    word.push c
    r.at += 1
  | word.is_empty () && peek r is Some c =
    word.push c
    r.at += 1
  word

string : &mut Reader -> Result String SchemaError
string r =
  start = r.line
  r.at += 1
  mut written = String::new ()
  loop
    Some c = peek r else return Err $ failure start $ String::from "a JSON string is not closed"
    r.at += 1
    | c == '"'  =
      break
    | c == '\n' =
      return Err $ failure start $ String::from "a JSON string is not closed on its line"
    | c != '\\' =
      written.push c
      continue
    Some escaped = peek r else return Err $ failure start $ String::from "a JSON string is not closed"
    r.at += 1
    | escaped == 'n'                                      = written.push '\n'
    | escaped == 't'                                      = written.push '\t'
    | escaped == 'r'                                      = written.push '\r'
    | escaped == 'b'                                      = written.push '\u{8}'
    | escaped == 'f'                                      = written.push '\u{c}'
    | escaped == 'u'                                      = written.push (unicode r start)?
    | escaped == '"' || escaped == '\\' || escaped == '/' = written.push escaped
    | _                                                   =
      return Err $ failure start $ format! \-> "`\\{escaped}` is not a JSON escape"
  Ok written

unicode : &mut Reader -> usize -> Result char SchemaError
unicode r start =
  mut digits = String::new ()
  loop
    | digits.len () == 4 =
      break
    Some c = peek r else break
    digits.push c
    r.at += 1
  code = (u32::from_str_radix (&digits) 16).ok ()
  Some found = code.and_then char::from_u32 else return Err $ failure start $ format! \-> "`\\u{digits}` is not a character the provider reads"
  Ok found

object : &mut Reader -> Result Node SchemaError
object r =
  line = r.line
  r.at += 1
  mut members : Vec (String, Node) = Vec::new ()
  loop
    skip r
    | peek r == Some '}'   =
      r.at += 1
      break
    | !members.is_empty () =
      (expect r ',')?
      skip r
    quoted = peek r == Some '"'
    | !quoted =
      return Err $ failure r.line $ String::from "expected a member's name, in quotes"
    name = (string r)?
    (expect r ':')?
    held = (value r)?
    members.push (name, held)
  Ok (Node {
    value = Json::Object members,
    line,
  })

list : &mut Reader -> Result Node SchemaError
list r =
  line = r.line
  r.at += 1
  mut items : Vec Node = Vec::new ()
  loop
    skip r
    | peek r == Some ']' =
      r.at += 1
      break
    | !items.is_empty () = (expect r ',')?
    items.push (value r)?
  Ok (Node {
    value = Json::List items,
    line,
  })
```

`read_json_schema` declares one type per entry under `$defs` or `definitions`, and one
for the root when the root has `properties` or an `enum`, named by its `title`. A
schema that declares nothing is an error.

```voltaic
pub read_json_schema : &str -> Result Schema SchemaError
read_json_schema text =
  root = (parse_json text)?
  Json::Object _ = &root.value else return Err $ failure root.line $ String::from "a JSON Schema is an object"
  mut schema = Schema::default ()
  defs       = (root.member "$defs").or (root.member "definitions")
  | defs is Some held =
    Json::Object members = &held.value else return Err $ failure held.line $ String::from "`$defs` is an object of named schemas"
    mut it = members.iter ()
    loop
      Some named = it.next () else break
      (declare (&named.0) (&named.1) $ &mut schema)?
  rooted = (root.member "properties").is_some () || (root.member "enum").is_some ()
  | rooted =
    Some title = (root.member "title").and_then (\t -> t.text ()) else return Err $ failure root.line $ String::from "the root schema declares a type, and its `title` is that type's name: add one, or move the schema under `$defs`"
    (declare title (&root) $ &mut schema)?
  empty = schema.tables.is_empty () && schema.enums.is_empty ()
  | empty =
    return Err $ failure root.line $ String::from "the schema declares no type: the provider reads the schemas under `$defs` and a root object with a `title`"
  Ok schema
```

`declare` turns one named schema into an enumeration, when it has an `enum` of
strings, or a table whose columns are its properties. `column` reads one property: its
kind, whether `required` lists it, a `$ref` to another type, an array's items. A
combinator such as `oneOf` is refused by name.

```voltaic
declare : &str -> &Node -> &mut Schema -> Result () SchemaError
declare name node schema =
  | node.member "enum" is Some labels                                =
    Json::List items = &labels.value else return Err $ failure labels.line $ format! \-> "the `enum` of `{name}` is a list of strings"
    mut found = Vec::new ()
    mut it = items.iter ()
    loop
      Some item = it.next () else break
      Some label = item.text () else return Err $ failure item.line $ format! \-> "the `enum` of `{name}` holds a value that is not a string, and a variant needs a name"
      found.push (label.to_string ())
    | found.is_empty () =
      return Err $ failure labels.line $ format! \-> "`{name}` has no labels"
    schema.enums.push (Enumeration {
      name = name.to_string (),
      labels = found,
      line = node.line,
    })
    return Ok ()
  | (node.member "type").and_then (\t -> t.text ()) != Some "object" =
    return Err $ failure node.line $ format! \-> "`{name}` is neither an object nor a string `enum`, and only those become a type"
  mut each = COMBINATORS.iter ()
  loop
    Some word = each.next () else break
    | node.member word is Some at =
      return Err $ failure at.line $ format! \-> "`{word}` in `{name}` is outside the subset the JSON Schema provider reads"
  | node.member "additionalProperties" is Some at && at.value != Json::Bool false =
    return Err $ failure at.line $ format! \-> "`additionalProperties` in `{name}` is outside the subset the JSON Schema provider reads: a generated type has exactly its `properties`"
  mut required : Vec String = Vec::new ()
  | node.member "required" is Some listed =
    Json::List items = &listed.value else return Err $ failure listed.line $ format! \-> "`required` in `{name}` is a list of property names"
    required.extend (items.iter ().filter_map (\i -> i.text ().map (\t -> t.to_string ())))
  mut columns = Vec::new ()
  | node.member "properties" is Some held =
    Json::Object members = &held.value else return Err $ failure held.line $ format! \-> "`properties` in `{name}` is an object"
    mut it = members.iter ()
    loop
      Some property = it.next () else break
      columns.push (column (&property.0) (&property.1) (!required.contains (&property.0)) name)?
  schema.tables.push (Table {
    name = name.to_string (),
    columns,
    line = node.line,
  })
  Ok ()

kinds_of : &Node -> Result (Vec String, bool) SchemaError
kinds_of node =
  Some held = node.member "type" else return Ok (Vec::new (), false)
  mut found : Vec String = Vec::new ()
  | held.text () is Some one               = found.push (one.to_string ())
  | &held.value is Json::List alternatives = found.extend (alternatives.iter ().filter_map (\a -> a.text ().map (\t -> t.to_string ())))
  | found.is_empty ()                      =
    return Err $ failure held.line $ String::from "`type` is a name or a list of names"
  nullable = found.iter ().any (\k -> k == "null")
  found.retain (\k -> k != "null")
  Ok (found, nullable)

is_field : &str -> bool
is_field name = name.chars ().next ().is_some_and (\c -> c.is_ascii_alphabetic () || c == '_') && name.chars ().all (\c -> c.is_ascii_alphanumeric () || c == '_')

column : &str -> &Node -> bool -> &str -> Result Column SchemaError
column field at optional owner =
  | !is_field field =
    return Err $ failure at.line $ format! \-> "the property `{field}` of `{owner}` is not a name a Rust field can have"
  mut nullable = optional
  mut list     = 0
  mut here     = at
  loop
    kinds = (kinds_of here)?
    | kinds.1 && list > 0 =
      return Err $ failure here.line $ format! \-> "the items of `{field}` in `{owner}` may be `null`, which is outside the subset the JSON Schema provider reads"
    nullable := nullable || kinds.1
    | here.member "$ref" is Some held                                   =
      Some target = held.text ().and_then (\t -> (t.strip_prefix "#/$defs/").or (t.strip_prefix "#/definitions/")) else return Err $ failure held.line $ format! \-> "the `$ref` of `{field}` in `{owner}` is read only as `#/$defs/<name>`: a schema in another file or at a URL is never fetched"
      return Ok (Column {
        name = field.to_string (),
        ty = target.to_string (),
        nullable,
        line = at.line,
        list,
        refers = true,
      })
    | kinds.0.len () == 1 && kinds.0[0] == "array"                      =
      Some items = here.member "items" else return Err $ failure here.line $ format! \-> "the array `{field}` of `{owner}` has no `items`, so its element has no type"
      list += 1
      here := items
      continue
    | (here.member "enum").or (here.member "properties") is Some inline =
      return Err $ failure inline.line $ format! \-> "`{field}` of `{owner}` declares a type in place: name it under `$defs` and refer to it with `$ref`, so the generated type has a name"
    | kinds.0.len () != 1 || !KINDS.contains (&kinds.0[0].as_str ())    =
      return Err $ failure here.line $ format! \-> "`{field}` of `{owner}` has no single `type` the provider reads: `integer`, `number`, `string`, `boolean`, `array`, or a `$ref`"
    kind = &kinds.0[0]
    ty =
      | (here.member "format").and_then (\f -> f.text ()) is Some format = format! \-> "json:{kind}:{format}"
      | _                                                                = format! \-> "json:{kind}"
    return Ok (Column {
      name = field.to_string (),
      ty,
      nullable,
      line = at.line,
      list,
      refers = false,
    })
```

`json_builtin` maps a JSON kind to a Rust type.

```voltaic
pub json_builtin : &str -> Option (&'static str)
json_builtin key =
  | key == "json:integer:int32"                              =
    return Some "i32"
  | key == "json:number:float"                               =
    return Some "f32"
  | key == "json:boolean"                                    =
    return Some "bool"
  | key == "json:integer" || key.starts_with "json:integer:" =
    return Some "i64"
  | key == "json:number" || key.starts_with "json:number:"   =
    return Some "f64"
  | key == "json:string" || key.starts_with "json:string:"   =
    return Some "String"
  None

test "a document parses with its lines"
  root = .expect "should parse" $ parse_json "[1, true, null,\n \"a\\n\\u0041\", [], -2.5e3]"
  Json::List items = &root.value else panic! \-> "a list"
  assert_eq! \-> items.len () \-> 6
  assert_eq! \-> items[3].text () \-> Some "a\nA"
  assert_eq! \-> items[3].line \-> 2
  assert_eq! \-> items[5].value \-> Json::Number $ String::from "-2.5e3"

test "a trailing comma and trailing text are refused"
  assert! \-> (parse_json "[1,]").is_err ()
  assert! \-> (parse_json "[1] 2").is_err ()
  assert! \-> (parse_json "[tru]").is_err ()

test "a built-in type follows the kind and its format"
  assert_eq! \-> json_builtin "json:integer" \-> Some "i64"
  assert_eq! \-> json_builtin "json:integer:int32" \-> Some "i32"
  assert_eq! \-> json_builtin "json:number:float" \-> Some "f32"
  assert_eq! \-> json_builtin "json:string:uuid" \-> Some "String"
  assert_eq! \-> json_builtin "integer" \-> None

test "an object's members are named in quotes, after the first as well"
  assert! \-> (parse_json "[1, 2]").is_ok ()
  root = .expect "should parse" $ parse_json "{{\"a\": 1, \"b\": [true]}}"
  assert! \-> (root.member "b").is_some ()
  assert! \-> (root.member "c").is_none ()
  assert! \-> (parse_json "{{\"a\": 1, b: 2}}").is_err ()

test "the root and the named schemas all become types"
  found = .expect "should read" $ read_json_schema "{{\"title\": \"order\", \"type\": \"object\", \"required\": [\"id\"], \"properties\": {{\"id\": {{\"type\": \"integer\"}}, \"lines\": {{\"type\": \"array\", \"items\": {{\"$ref\": \"#/$defs/line\"}}}}}}, \"$defs\": {{\"line\": {{\"type\": \"object\"}}, \"state\": {{\"enum\": [\"open\"]}}}}}}"
  names : Vec (&str) = (found.tables.iter ().map (\t -> t.name.as_str ())).collect ()
  assert_eq! \-> names \-> vec! \-> "line" \-> "order"
  assert_eq! \-> found.enums.len () \-> 1
  order = &found.tables[1]
  assert! \-> !order.columns[0].nullable && order.columns[1].nullable
  assert_eq! \-> order.columns[1].list \-> 1
  assert! \-> order.columns[1].refers
  assert! \-> (read_json_schema "{{\"type\": \"object\"}}").is_err ()
```
