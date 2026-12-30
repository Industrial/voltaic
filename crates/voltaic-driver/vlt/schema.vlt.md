# A SQL schema, read

The SQL type provider reads `CREATE TABLE` and `CREATE TYPE … AS ENUM` statements and
nothing else it does not have to. This module is the reader: a tokenizer, a statement
parser for that subset, and the `Schema` the provider generates declarations from.
[doc 124, Type Providers](<../../../docs/124 - 126 - Type Providers.md>) lists the subset.

A `Column` has a name, a SQL type, nullability, an array depth and whether its type
refers to another declared type. A `Table` is named columns and an `Enumeration` named
labels. A `Schema` is both lists, and a `SchemaError` a line with a message.
`SqlToken` is one token with its line.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Column
  pub name     String
  pub ty       String
  pub nullable bool
  pub line     usize
  pub list     usize
  pub refers   bool

@derive Debug Clone PartialEq Eq
pub data Table
  pub name    String
  pub columns (Vec Column)
  pub line    usize

@derive Debug Clone PartialEq Eq
pub data Enumeration
  pub name   String
  pub labels (Vec String)
  pub line   usize

@derive Debug Clone Default PartialEq Eq
pub data Schema
  pub tables (Vec Table)
  pub enums  (Vec Enumeration)

@derive Debug Clone PartialEq Eq
pub data SchemaError
  pub line    usize
  pub message String

@derive Debug Clone PartialEq Eq
pub(crate) data SqlToken
  pub(crate) text   String
  pub(crate) line   usize
  pub(crate) quoted bool
```

`parse_schema` splits the tokens at semicolons and applies each statement to the
schema in order.

```voltaic
MODIFIERS : &[&str] = &["not", "null", "primary", "default", "unique", "references", "check", "constraint", "collate", "generated"]

pub parse_schema : &str -> Result Schema SchemaError
parse_schema text =
  all = sql_tokens text
  schema = Schema.default!
  statement : Vec SqlToken = Vec.new!
  it = all.into_iter!
  loop
    Some t = it.next! else break
    | not t.quoted and t.text == ";" =
      done = std.mem.take $ &mut statement
      (~statement_into done.as_slice! $ &mut schema)?
      ()
    | _                              = statement.push t
  (~statement_into statement.as_slice! $ &mut schema)?
  Ok schema
```

`sql_tokens` tokenizes: words, quoted identifiers, string literals and punctuation,
with comments dropped.

```voltaic
pub(crate) failure : usize -> String -> SchemaError
failure line message = SchemaError line: line message: message

pub(crate) sql_tokens : &str -> Result (Vec SqlToken) SchemaError
sql_tokens text = 'done
  chars : Vec char = text.chars!.collect!
  mut found = Vec.new!
  i = 0
  line = 1
  loop
    | i >= chars.len! =
      break
    c = chars[i]
    | c == '\n'                                     =
      line += 1
      i += 1
      ()
    | c.is_whitespace!                              =
      i += 1
      ()
    | c == '-' and chars.get (i + 1) == Some (&'-') =
      loop
        | i >= chars.len! or chars[i] == '\n' =
          break
        i += 1
      ()
    | c == '\'' or c == '"'                         =
      start     = line
      mut value = String.new!
      i += 1
      loop
        | i >= chars.len!                                  =
          break 'done Err $ failure start $ String.from "a quoted name or string is not closed"
        | chars[i] == c and chars.get (i + 1) == Some (&c) =
          value.push c
          i += 2
          ()
        | chars[i] == c                                    =
          i += 1
          break
        | _                                                =
          line += usize.from $ chars[i] == '\n'
          value.push chars[i]
          i += 1
      found.push (SqlToken text: value line: start quoted: (c == '\''))
      ()
    | c.is_alphanumeric! or c == '_'                =
      mut word = String.new!
      loop
        | i >= chars.len! or not (chars[i].is_alphanumeric! or chars[i] == '_' or chars[i] == '.') =
          break
        word.push chars[i]
        i += 1
      found.push (SqlToken text: word line: line quoted: false)
      ()
    | _                                             =
      found.push (SqlToken text: c.to_string! line: line quoted: false)
      i += 1
  Ok found
```

`statement_into` dispatches on a statement's first words. `CREATE TABLE` and
`CREATE TYPE` are read here, `ALTER` and `DROP` in [`migration`](migration.vlt.md),
and statements that declare no type are skipped.

```voltaic
pub(crate) is_word : &[SqlToken] -> usize -> &str -> bool
is_word ts at expected = (ts.get at).is_some_and (t -> not t.quoted and t.text.eq_ignore_ascii_case expected)

line_at : &[SqlToken] -> usize -> usize
line_at ts at = (ts.get at).map_or_else (-> ts.last!.map_or 1 (t -> t.line)) (t -> t.line)

statement_into : &[SqlToken] -> &mut Schema -> Result () SchemaError
statement_into ts schema =
  | ts.is_empty!                                   = Ok ()
  | is_word ts 0 "create" and is_word ts 1 "table" =
    table = table_of ts
    schema.tables.push table
    Ok ()
  | is_word ts 0 "create" and is_word ts 1 "type"  =
    found = enum_of ts
    schema.enums.push found
    Ok ()
  | is_word ts 0 "alter"                           = crate.migration.alter_into ts schema
  | is_word ts 0 "drop"                            = crate.migration.drop_into ts schema
  | _                                              =
    opening : Vec String = ((ts.iter!.take 3).map (t -> t.text.clone!)).collect!
    shown = opening.join " "
    Err $ failure ts[0].line $ format "`{shown}` is not a statement the SQL provider reads: the subset is `CREATE TABLE`, `CREATE TYPE … AS ENUM`, `ALTER TABLE`, `ALTER TYPE … ADD VALUE`, `DROP TABLE` and `DROP TYPE`"
```

`table_of` reads a table: its name and, from the parenthesised list split by
`top_level`, one column per entry that is not a table constraint. `column_of` reads a
column's name and type and scans its modifiers for `NOT NULL` and `PRIMARY KEY`.

```voltaic
pub(crate) identifier : &[SqlToken] -> usize -> &str -> Result String SchemaError
identifier ts at what =
  | ts.get at is Some t =
    | t.quoted or t.text.contains '.' or not t.text.chars!.next!.is_some_and (c -> c.is_alphabetic! or c == '_') = Err $ failure t.line $ format "expected {what}, a plain name, and found `{t.text}`"
    | _                                                                                                          = Ok $ t.text.clone!
  | _                   = Err $ failure (line_at ts at) $ format "expected {what}"

table_of : &[SqlToken] -> Result Table SchemaError
table_of ts = 'done
  line = ts[0].line
  at   = 2
  | is_word ts 2 "if" and is_word ts 3 "not" and is_word ts 4 "exists" =
    at = 5
  name = identifier ts at "the table's name"
  at += 1
  | not is_word ts at "(" or not is_word ts (ts.len! - 1) ")" = Err $ failure line $ format "`CREATE TABLE {name}` needs its columns in parentheses"
  | _                                                         =
    parts    = top_level $ &ts[at + 1..ts.len! - 1]
    columns  = Vec.new!
    mut keys = Vec.new!
    it = parts.into_iter!
    loop
      Some part = it.next! else break
      | is_word part 0 "primary" and is_word part 1 "key"                                                                                        =
        keys.extend (key_names part)
        ()
      | is_word part 0 "constraint" or is_word part 0 "unique" or is_word part 0 "foreign" or is_word part 0 "check" or is_word part 0 "exclude" =
        break 'done Err $ failure (line_at part 0) $ format "a table constraint `{(part[0].text)}` on `{name}` is outside the subset the SQL provider reads: only `PRIMARY KEY (…)`"
      | _                                                                                                                                        = columns.push (column_of part)
    it = keys.into_iter!
    loop
      Some key = it.next! else break
      Some column = columns.iter_mut!.find (c -> c.name == key) else break 'done Err $ failure line $ format "`PRIMARY KEY` on `{name}` names `{key}`, which is not one of its columns"
      column.nullable = false
    Ok (Table name: name columns: columns line: line)

pub(crate) top_level : &[SqlToken] -> Vec (&[SqlToken])
top_level ts =
  found       = Vec.new!
  depth : i32 = 0
  start       = 0
  it = ts.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.1.quoted                     = ()
    | pair.1.text == "("                = depth += 1
    | pair.1.text == ")"                = depth -= 1
    | pair.1.text == "," and depth == 0 =
      found.push (&ts[start..pair.0])
      start = pair.0 + 1
  | start < ts.len! = found.push (&ts[start..ts.len!])
  found

key_names : &[SqlToken] -> Result (Vec String) SchemaError
key_names part =
  | not is_word part 2 "(" or not is_word part (part.len! - 1) ")" = Err $ failure (line_at part 0) $ String.from "`PRIMARY KEY` names its columns in parentheses"
  | _                                                              =
    mut names = Vec.new!
    it = (top_level $ &part[3..part.len! - 1]).into_iter!
    loop
      Some one = it.next! else break
      names.push (identifier one 0 "a column's name")
    Ok names

pub(crate) column_of : &[SqlToken] -> Result Column SchemaError
column_of part = 'done
  line = line_at part 0
  name = identifier part 0 "a column's name"
  at = 1
  words : Vec String = Vec.new!
  array = false
  loop
    Some t = part.get at else break
    | not t.quoted and MODIFIERS.contains (&t.text.to_ascii_lowercase!.as_str!) =
      break
    | not t.quoted and t.text == "("                                            =
      at = skip_group part at
      ()
    | not t.quoted and t.text == "["                                            =
      array = true
      at += 1
      ()
    | not t.quoted and t.text == "]"                                            =
      at += 1
      ()
    | _                                                                         =
      words.push t.text.to_ascii_lowercase!
      at += 1
  | words.is_empty! = Err $ failure line $ format "the column `{name}` has no type"
  | _               =
    ty = words.join " "
    | array = ty.push_str "[]"
    nullable = true
    loop
      | at >= part.len!                                           =
        break
      | is_word part at "not" and is_word part (at + 1) "null"    =
        nullable = false
        at += 2
        ()
      | is_word part at "null"                                    =
        at += 1
        ()
      | is_word part at "primary" and is_word part (at + 1) "key" =
        nullable = false
        at += 2
        ()
      | _                                                         =
        word = part[at].text.to_ascii_uppercase!
        break 'done Err $ failure part[at].line $ format "`{word}` on the column `{name}` is outside the subset the SQL provider reads: a column takes `NOT NULL`, `NULL` and `PRIMARY KEY`"
    Ok (Column name: name ty: ty nullable: nullable line: line list: 0 refers: false)
```

`enum_of` reads an enumeration's labels.

```voltaic
skip_group : &[SqlToken] -> usize -> usize
skip_group part from =
  depth : i32 = 0
  at          = from
  loop
    Some t = part.get at else break
    at += 1
    | not t.quoted and t.text == "(" = depth += 1
    | not t.quoted and t.text == ")" = depth -= 1
    closed = depth <= 0
    | closed =
      break
  at

enum_of : &[SqlToken] -> Result Enumeration SchemaError
enum_of ts = 'done
  line = ts[0].line
  name = identifier ts 2 "the type's name"
  | not is_word ts 3 "as" or not is_word ts 4 "enum"         = Err $ failure line $ format "`CREATE TYPE {name}` is read only as `CREATE TYPE {name} AS ENUM (…)`"
  | not is_word ts 5 "(" or not is_word ts (ts.len! - 1) ")" = Err $ failure line $ format "`CREATE TYPE {name} AS ENUM` needs its labels in parentheses"
  | _                                                        =
    labels = Vec.new!
    it = (top_level $ &ts[6..ts.len! - 1]).into_iter!
    loop
      Some one = it.next! else break
      | one.len! != 1 or not one[0].quoted =
        break 'done Err $ failure (line_at one 0) $ format "each label of `{name}` is a quoted string, as in `'active'`"
      labels.push one[0].text.clone!
    | labels.is_empty! = Err $ failure line $ format "`{name}` has no labels"
    | _                = Ok (Enumeration name: name labels: labels line: line)
```

`pascal` turns a SQL name into a type name, `builtin` maps a SQL type to a Rust type,
and `canonical` normalises a SQL type's spelling before either lookup.

```voltaic
pub pascal : &str -> String
pascal name =
  out   = String.new!
  upper = true
  it = name.chars!
  loop
    Some c = it.next! else break
    | not c.is_alphanumeric! =
      upper = true
    | _                      =
      | upper = out.extend c.to_uppercase!
      | _     = out.push c
      upper = false
  out

pub builtin : &str -> Option (&'static str)
builtin ("smallint" or "int2") = Some "i16"
builtin ("integer" or "int" or "int4") = Some "i32"
builtin ("bigint" or "int8") = Some "i64"
builtin ("real" or "float4") = Some "f32"
builtin ("double precision" or "float8") = Some "f64"
builtin ("boolean" or "bool") = Some "bool"
builtin ("text" or "varchar" or "character varying" or "char" or "character") = Some "String"
builtin "bytea" = Some "Vec<u8>"
builtin _ = None

pub canonical : &str -> String
canonical ty =
  | ty == "timestamp with time zone"    = String.from "timestamptz"
  | ty == "timestamp without time zone" = String.from "timestamp"
  | ty == "time with time zone"         = String.from "timetz"
  | ty == "time without time zone"      = String.from "time"
  | _                                   = ty.to_string!

test "a table and an enum parse"
  found = .expect "should parse" $ parse_schema "CREATE TYPE mood AS ENUM ('happy', 'sad');\ncreate table users (\n  id bigint primary key,\n  name text not null,\n  -- a comment\n  bio varchar(200),\n  mood mood\n);\n"
  assert_eq found.enums.len! 1
  assert_eq found.enums[0].labels (vec "happy".to_string! "sad".to_string!)
  assert_eq found.tables[0].name "users"
  columns = &found.tables[0].columns
  assert_eq columns.len! 4
  assert $ not columns[0].nullable and not columns[1].nullable and columns[2].nullable
  assert_eq columns[2].ty "varchar"
  assert_eq columns[3].line 7

test "a column's type arguments do not swallow what follows them"
  found = .expect "should parse" $ parse_schema "CREATE TABLE t (a varchar(20) NOT NULL, b numeric(10, 2))"
  assert $ not found.tables[0].columns[0].nullable
  assert_eq found.tables[0].columns[1].ty "numeric"

test "a table primary key makes its columns not null"
  found = .expect "should parse" $ parse_schema "CREATE TABLE pairs (a integer, b integer, PRIMARY KEY (a, b))"
  assert $ found.tables[0].columns.iter!.all (c -> not c.nullable)

test "another statement names its line"
  failed = .expect_err "should refuse" $ parse_schema "CREATE TABLE t (a integer);\n\nCREATE INDEX i ON t (a);\n"
  assert_eq failed.line 3
  assert (failed.message.contains "CREATE INDEX i") "{failed.message}"

test "a default is outside the subset"
  failed = .expect_err "should refuse" $ parse_schema "CREATE TABLE t (\n  a integer DEFAULT 0\n)"
  assert_eq failed.line 2
  assert (failed.message.contains "DEFAULT") "{failed.message}"

test "names become PascalCase with no singularising"
  assert_eq (pascal "users") "Users"
  assert_eq (pascal "user_accounts") "UserAccounts"
  assert_eq (pascal "in progress") "InProgress"

test "a migration alters what an earlier statement created"
  found = .expect "should parse" $ parse_schema "CREATE TYPE mood AS ENUM ('happy');\nCREATE TABLE users (id bigint PRIMARY KEY, name text, old integer);\nALTER TABLE users ADD COLUMN email varchar(320) NOT NULL;\nALTER TABLE users DROP COLUMN old;\nALTER TABLE users ALTER COLUMN name SET NOT NULL;\nALTER TABLE users ALTER COLUMN id TYPE integer;\nALTER TABLE users RENAME COLUMN name TO full_name;\nALTER TABLE users RENAME TO people;\nALTER TYPE mood ADD VALUE 'sad';\nCREATE TABLE gone (a integer);\nDROP TABLE gone;\n"
  assert_eq found.tables.len! 1
  assert_eq found.tables[0].name "people"
  names : Vec (&str) = (found.tables[0].columns.iter!.map (c -> c.name.as_str!)).collect!
  assert_eq names (vec "id" "full_name" "email")
  assert_eq found.tables[0].columns[0].ty "integer"
  assert $ found.tables[0].columns.iter!.all (c -> not c.nullable)
  assert_eq found.enums[0].labels.len! 2

test "a migration that names nothing created is refused at its line"
  failed = .expect_err "should refuse" $ parse_schema "CREATE TABLE t (a integer);\nALTER TABLE u ADD COLUMN b integer;\n"
  assert_eq failed.line 2
  assert (failed.message.contains "no earlier statement creates `u`") "{failed.message}"
  several = .expect_err "should refuse" $ parse_schema "CREATE TABLE t (a integer);\nALTER TABLE t ADD b numeric(4, 2), ADD c integer;\n"
  assert (several.message.contains "several actions") "{several.message}"
  converted = .expect_err "should refuse" $ parse_schema "CREATE TABLE t (a integer);\nALTER TABLE t ALTER COLUMN a TYPE bigint USING a::bigint;\n"
  assert (converted.message.contains "USING") "{converted.message}"
  constraint = .expect_err "should refuse" $ parse_schema "CREATE TABLE t (a integer);\nALTER TABLE t ADD CONSTRAINT k UNIQUE (a);\n"
  assert (constraint.message.contains "constraint") "{constraint.message}"
```
