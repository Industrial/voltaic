# SQL migrations after the first

A schema provided from a directory of migrations is the result of replaying them. The
first file creates tables; later ones alter them. This module applies the `ALTER` and
`DROP` statements the SQL provider reads to a [`schema`](schema.vlt.md) built so far.
[doc 124, Type Providers](<../../../docs/124 - 126 - Type Providers.md>) lists the subset.

`ended` refuses any token after the part of a statement that was read, and `optional`
skips a run of words when it is present.

```voltaic
import crate.schema.{Schema, SchemaError, SqlToken, column_of, failure, identifier, is_word, top_level}

CONSTRAINTS : &[&str] = &["constraint", "primary", "unique", "foreign", "check", "exclude"]

ended : &[SqlToken] -> usize -> Result () SchemaError
ended ts at =
  | ts.get at is Some extra =
    word = extra.text.to_ascii_uppercase!
    Err $ failure extra.line $ format "`{word}` here is outside the subset the SQL provider reads"
  | _                       = Ok ()

optional : &[SqlToken] -> usize -> &[&str] -> usize
optional ts at words =
  matched = words.iter!.enumerate!.all (w -> is_word ts (at + w.0) w.1)
  | matched = at + words.len!
  | _       = at
```

`alter_into` applies `ALTER TABLE`: adding, dropping and renaming a column, changing a
column's type or nullability, and renaming the table. `ALTER TYPE … ADD VALUE` goes to
`alter_type`, which adds a label to an enumeration.

```voltaic
pub(crate) alter_into : &[SqlToken] -> &mut Schema -> Result () SchemaError
alter_into ts schema =
  line = ts[0].line
  | is_word ts 1 "type"      = alter_type ts schema
  | not is_word ts 1 "table" = Err $ failure line $ String.from "`ALTER` is read only as `ALTER TABLE` and `ALTER TYPE … ADD VALUE`"
  | (top_level ts).len! > 1  = Err $ failure line $ String.from "an `ALTER TABLE` with several actions is outside the subset the SQL provider reads: write one statement per action"
  | _                        =
    named = optional ts 2 $ &["if", "exists"]
    name  = identifier ts named "the table's name"
    at    = named + 1
    | schema.tables.iter!.position (t -> t.name == name) is Some index =
      | is_word ts at "rename" and is_word ts (at + 1) "to" =
        renamed = identifier ts (at + 2) "the table's new name"
        (~ended ts $ at + 3)?
        schema.tables[index].name = renamed
        Ok ()
      | is_word ts at "rename"                              =
        from = optional ts (at + 1) $ &["column"]
        old  = identifier ts from "a column's name"
        | not is_word ts (from + 1) "to" = Err $ failure line $ format "`RENAME {old}` on `{name}` needs `TO` and the new name"
        | _                              =
          renamed = identifier ts (from + 2) "the column's new name"
          (~ended ts $ from + 3)?
          | schema.tables[index].columns.iter_mut!.find (c -> c.name == old) is Some column =
            column.name = renamed
            Ok ()
          | _                                                                               = Err $ failure line $ format "`{name}` has no column `{old}` to rename"
      | is_word ts at "add"                                 =
        from = optional ts (optional ts (at + 1) $ &["column"]) $ &["if", "not", "exists"]
        | CONSTRAINTS.iter!.any (c -> is_word ts from c) = Err $ failure line $ format "`ALTER TABLE {name} ADD` of a constraint is outside the subset the SQL provider reads: only a column is added"
        | _                                              =
          added = column_of $ &ts[from.min ts.len!..ts.len!]
          | schema.tables[index].columns.iter!.any (c -> c.name == added.name) = Err $ failure line $ format "`{name}` already has a column `{added.name}`"
          | _                                                                  =
            schema.tables[index].columns.push added
            Ok ()
      | is_word ts at "drop"                                =
        from    = optional ts (optional ts (at + 1) $ &["column"]) $ &["if", "exists"]
        dropped = identifier ts from "a column's name"
        (~ended ts $ from + 1)?
        before = schema.tables[index].columns.len!
        schema.tables[index].columns.retain (c -> c.name != dropped)
        | schema.tables[index].columns.len! == before and from == optional ts (at + 1) (&["column"]) = Err $ failure line $ format "`{name}` has no column `{dropped}` to drop"
        | _                                                                                          = Ok ()
      | is_word ts at "alter"                               =
        from    = optional ts (at + 1) $ &["column"]
        altered = identifier ts from "a column's name"
        | schema.tables[index].columns.iter!.position (c -> c.name == altered) is Some position =
          rest = from + 1
          | is_word ts rest "set" and is_word ts (rest + 1) "not" and is_word ts (rest + 2) "null"  =
            (~ended ts $ rest + 3)?
            schema.tables[index].columns[position].nullable = false
            Ok ()
          | is_word ts rest "drop" and is_word ts (rest + 1) "not" and is_word ts (rest + 2) "null" =
            (~ended ts $ rest + 3)?
            schema.tables[index].columns[position].nullable = true
            Ok ()
          | _                                                                                       =
            typed = optional ts (optional ts rest $ &["set", "data"]) $ &["type"]
            | typed == rest or typed >= ts.len! = Err $ failure line $ format "`ALTER COLUMN {altered}` on `{name}` is read as `SET NOT NULL`, `DROP NOT NULL` or `TYPE <type>`"
            | _                                 =
              respelled = vec $ ts[from].clone!
              respelled.extend (ts[typed..ts.len!].iter!.cloned!)
              | respelled.iter!.any (t -> not t.quoted and t.text.eq_ignore_ascii_case "using") = Err $ failure line $ format "`USING` on `ALTER COLUMN {altered}` is outside the subset the SQL provider reads: the provider reads types, and never converts a value"
              | _                                                                               =
                retyped = column_of $ respelled.as_slice!
                schema.tables[index].columns[position].ty = retyped.ty
                Ok ()
        | _                                                                                     = Err $ failure line $ format "`{name}` has no column `{altered}` to alter"
      | _                                                   = Err $ failure line $ format "this `ALTER TABLE {name}` is outside the subset the SQL provider reads: `ADD COLUMN`, `DROP COLUMN`, `ALTER COLUMN`, `RENAME COLUMN` and `RENAME TO`"
    | _                                                                = Err $ failure line $ format "`ALTER TABLE {name}`: no earlier statement creates `{name}`"

alter_type : &[SqlToken] -> &mut Schema -> Result () SchemaError
alter_type ts schema = 'done
  line = ts[0].line
  name = identifier ts 2 "the type's name"
  | schema.enums.iter!.position (e -> e.name == name) is Some index =
    | not is_word ts 3 "add" or not is_word ts 4 "value" = Err $ failure line $ format "`ALTER TYPE {name}` is read only as `ALTER TYPE {name} ADD VALUE '<label>'`"
    | _                                                  =
      at = optional ts 5 $ &["if", "not", "exists"]
      | (ts.get at).filter (t -> t.quoted) is Some label =
        | ts.len! > at + 1                                      =
          break 'done Err $ failure line $ format "`ALTER TYPE {name} ADD VALUE` with `BEFORE` or `AFTER` is outside the subset the SQL provider reads: a label is added last"
        | not schema.enums[index].labels.contains (&label.text) = schema.enums[index].labels.push label.text.clone!
        Ok ()
      | _                                                = Err $ failure line $ format "`ALTER TYPE {name} ADD VALUE` needs the label as a quoted string"
  | _                                                               = Err $ failure line $ format "`ALTER TYPE {name}`: no earlier statement creates the enum `{name}`"
```

`drop_into` applies `DROP TABLE` and `DROP TYPE`.

```voltaic
pub(crate) drop_into : &[SqlToken] -> &mut Schema -> Result () SchemaError
drop_into ts schema =
  line = ts[0].line
  | not is_word ts 1 "table" and not is_word ts 1 "type" = Err $ failure line $ String.from "`DROP` is read only as `DROP TABLE` and `DROP TYPE`"
  | _                                                    =
    named   = optional ts 2 $ &["if", "exists"]
    dropped = identifier ts named "the name to drop"
    (~ended ts $ named + 1)?
    known = schema.tables.len! + schema.enums.len!
    | is_word ts 1 "table" = schema.tables.retain (t -> t.name != dropped)
    | is_word ts 1 "type"  = schema.enums.retain (e -> e.name != dropped)
    missing = schema.tables.len! + schema.enums.len! == known and named == 2
    | missing = Err $ failure line $ format "`DROP` names `{dropped}`, which no earlier statement creates"
    | _       = Ok ()
```
