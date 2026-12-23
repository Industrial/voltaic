# 124 — Plan 126: Type providers

Industrial/voltaic#149. Doc 89 row 126. Written 2026-12-20.

A **type provider** generates declarations from a file the program does not own, such as a
database schema, so the types and the schema cannot drift apart. Voltaic's provider is
built in: `@voltaic::provide "app.sql"` above an inline module fills that module with one
`data` per table and enum of the schema, before Lattice runs.

```
@voltaic::provide "app.sql"
@derive Debug Clone PartialEq
module db
  pub label : &Users -> String
  label u = u.name.clone ()
```

`crates/voltaic-cli/tests/provide/app.vlt.md` is that program, with `app.sql` beside it and
`app.vrs` its golden. The pass is `crates/voltaic-driver/vlt/provide.vlt.md`, and the DDL
reader `crates/voltaic-driver/vlt/schema.vlt.md`.

Since 2026-12-21 the table of formats has three rows (§8 to §10): a `.sql` file, a
directory of `.sql` migrations, and a JSON Schema `.json` file.

## 1. Rulings this plan implements

The owner accepted every recommendation of the 2026-12-12 triage on #149.

| Q | Ruling | Where |
|---|---|---|
| 1 | A consumed attribute on an inline module, not a `provide … from` keyword pair. The keyword count stays where it is, and the seed already parses the attribute | §2 |
| 2 | Built in, as a closed table of formats. No hooks, because a hook runs user code inside the compiler (DECLINED.md, beside `comptime`) | §2 |
| 3 | The first format is a PostgreSQL-flavoured DDL subset: `CREATE TABLE` (columns, `NOT NULL`, `PRIMARY KEY`) and `CREATE TYPE … AS ENUM`. Anything else is a diagnostic naming the line | §3 |
| 4 | The parser is hand-written in `.vlt`, with no `sqlparser`, because a driver dependency is compiled into the seed | §3 |
| 5 | The ruled type mapping; an unmapped type is a diagnostic unless mapped on the attribute | §4 |
| 6 | PascalCase names with no singularising; columns keep their names; the module's `@derive` applies to every generated type | §4 |
| 7 | Paths relative to the `.vlt`, with escapes refused; the schema's hash joins the cache key; `watch` watches it | §5 |
| 8 | The provider runs before Lattice, so the generated types are ordinary declarations | §2 |
| — | JSON Schema is a later wave, shipped 2026-12-21 | §9 |

## 2. The attribute

`@voltaic::provide "<path>"`, optionally followed by type mappings,
`@voltaic::provide "app.sql" uuid = uuid::Uuid, numeric = f64`. The lexer hands the
driver `voltaic::provide = "app.sql"` for the first form and
`voltaic::provide("app.sql", uuid = uuid::Uuid, …)` for the second; `provision_of` reads
both. The format comes from what the path names: a `.sql` file, a `.json` file, or a
directory, which is read as migrations (§8).

It must sit above an inline `module` with a body (`VLT0180` otherwise). It is
**consumed**, like `@voltaic::lowering`, because an un-consumed `voltaic::` attribute is
rustc's `E0433`. A `@derive` on the same module is consumed with it and copied onto every
generated type. A `#[derive]` on a `mod` would be rustc's error anyway.

`provide` is the first step of `analyse_with`, before open records, template injection and
Lattice's walk, so every later stage sees the generated `data` as if the author had written
it. A refusal here returns at once rather than run Lattice over a module with its types
missing, which would print one unrelated error per use.

## 3. The DDL subset

`schema.vlt` tokenises the file (words, quoted names, `'strings'`, punctuation; `--`
comments are skipped), splits it on `;` and reads each statement:

- `CREATE TABLE [IF NOT EXISTS] name ( column, …, [PRIMARY KEY (a, b)] )`. A column is a
  name, a type of one or more words (`double precision`, `character varying`) with any
  `(n)` arguments dropped, and then `NOT NULL`, `NULL` or `PRIMARY KEY`. A table-level
  `PRIMARY KEY (…)` makes its columns not null.
- `CREATE TYPE name AS ENUM ('a', 'b', …)`.

- `ALTER TABLE`, `ALTER TYPE … ADD VALUE`, `DROP TABLE` and `DROP TYPE`, over what an
  earlier statement created (§8).

Everything else is `VLT0182`, naming the line: another statement (`CREATE INDEX`, `CREATE
VIEW`, …), a column clause such as `DEFAULT`, `UNIQUE`, `REFERENCES` or `CHECK`, a table
constraint other than `PRIMARY KEY`, a schema-qualified name and an unclosed quote. Reading
a clause the provider would then ignore would be a guess about what the author meant, so
the subset stays closed until a ruling widens it.

## 4. Types and names

| SQL | Rust |
|---|---|
| `smallint`, `int2` | `i16` |
| `integer`, `int`, `int4` | `i32` |
| `bigint`, `int8` | `i64` |
| `real`, `float4` | `f32` |
| `double precision`, `float8` | `f64` |
| `boolean`, `bool` | `bool` |
| `text`, `varchar`, `character varying`, `char`, `character` | `String` |
| `bytea` | `Vec<u8>` |
| an enum the schema declares | its generated type |

A nullable column is `Option<T>`. `numeric`, `timestamp`/`timestamptz` (also spelled `…
with time zone`), `uuid`, `json`/`jsonb`, arrays and every other type have no `std` image,
and are `VLT0183` unless the attribute maps them. A mapping is checked before the table, so
it can also replace a built-in mapping. The mapped type is written as Rust and emitted as
written, which is what keeps the no-implied-dependency rule: a generated file names a crate
only when its author typed that crate's name.

A table or enum becomes `pub data` named in PascalCase, splitting at every non-alphanumeric
character and with no singularising (`users` is `Users`, `user_tags` is `UserTags`). Labels
become variants the same way (`'in_review'` is `InReview`). Columns keep their names as
`pub` fields, and the emitter writes a Rust keyword as a raw identifier (`type` is
`r#type`). A name with no letter to begin it, two names that become one, and a generated
name already declared in the module are `VLT0184`, rather than renamed.

## 5. Paths, the cache and `watch`

The path is relative to the `.vlt`. An absolute path is `VLT0181`, and so is one whose
canonical form, with `..` and symbolic links resolved, lies outside the repository. The
repository is the nearest directory above the `.vlt` holding `.git`, or the `.vlt`'s own
directory when there is none. An unreadable file is `VLT0181` too.

`compile_dir`'s cache key already hashed the content of every upstream sidecar. The
provided schemas join that list, so editing only the schema is a cache miss, and they join
`Compiled::inputs`, so a build script reruns on them. A provided directory contributes each
of its migrations, so a new, edited or removed migration is a miss as well. `voltaic
watch` treats a `.sql` or `.json` file under the watched directory as a change (but not a
`.skel.json`, which the build itself writes), and watches a provided file or directory
that lies outside it.

## 6. Gates

- `crates/voltaic-cli/tests/provide.rs`: the golden and the run of every program under
  `tests/provide/` (`app`, `ledger`, `events`); a schema-only edit, a new migration and a
  JSON Schema edit each miss the cache, change the output and are rerun inputs; a `..` out
  of a scratch repository and a migration linked from outside its directory are
  `VLT0181`; and `voltaic sig` prints each program's `.members`.
- UI cases `crates/voltaic-cli/tests/ui/provide_*.vlt` for `VLT0180` to `VLT0184`, their
  schemas under `tests/ui/schema/`. Three are of the new formats:
  `provide_migration_order` (a migration altering a table no earlier one created, named by
  file and line), `provide_json_combinator` (`oneOf`) and `provide_json_dangling` (a
  `$ref` to nothing).
- Unit tests in `schema.vlt` (the subset, lines, PascalCase, the `ALTER` and `DROP`
  statements), `json_schema.vlt` (the JSON reader, the root and `$defs`, the built-in
  types), `provide.vlt` (both attribute spellings, the absolute path, a directory's
  migrations in name order, a failure placed in its file) and `watch_command.vlt` (`.sql`
  and `.json` are relevant, `.skel.json` is not).

## 7. What is left on #149

Nothing the ticket asked for. What a later ticket could take, each a widening that wants
its own ruling because the subset is closed on purpose (§3):

- **Wider DDL**: `DEFAULT`, `UNIQUE`, `REFERENCES` and `CHECK` are refused. A `CHECK`
  could one day become a refinement on the field.
- **Wider JSON Schema**: `oneOf`/`anyOf`/`allOf`, inline objects, maps
  (`additionalProperties`), and a `$ref` to another file (§9).
- **Lattice inside an inline module.** Lattice does not walk an inline `module`'s members
  at all, generated or written: `voltaic-lattice` has no arm for `Item::Module`. §2's
  ruling 8 holds for what it was written for, the *order* (the types exist before any
  later stage runs, so rustc sees ordinary declarations), but a function in the module is
  emitted from its written signature and not inferred. §10 lists the members from their
  declarations for that reason. Found 2026-12-21.
- **Spans.** Every generated node carries the attribute's span, so a diagnostic or an
  editor jump that lands on a generated type points at the attribute, not at the line of
  the schema. Not checked in the language server yet.

## 8. Migrations

`@voltaic::provide "migrations"` names a **directory**. Every `.sql` file directly in it is
read, in the order of its file name as bytes (`002_x.sql` before `010_y.sql`, and `10_y.sql`
before `2_x.sql`, so pad the numbers), and applied to one schema; the types are those of
the schema after the last file. `crates/voltaic-cli/tests/provide/ledger.vlt.md` and its
`ledger/` are the example, and the reader is `crates/voltaic-driver/vlt/migration.vlt.md`.

A hidden file and a file with another extension are ignored. A directory with no `.sql`
file is `VLT0181`. So is a migration that is a symbolic link out of the directory: §5's
rule is that a schema lives inside the repository, and a directory that is inside it must
not be a way around that.

The statements a migration adds, which a single `.sql` file may use too:

| Statement | Effect |
|---|---|
| `ALTER TABLE t ADD [COLUMN] [IF NOT EXISTS] c type [NOT NULL]` | a field is added last |
| `ALTER TABLE t DROP [COLUMN] [IF EXISTS] c` | the field is removed |
| `ALTER TABLE t ALTER [COLUMN] c SET NOT NULL` / `DROP NOT NULL` | the field stops or starts being an `Option` |
| `ALTER TABLE t ALTER [COLUMN] c [SET DATA] TYPE type` | the field's type changes |
| `ALTER TABLE t RENAME [COLUMN] a TO b` | the field is renamed |
| `ALTER TABLE t RENAME TO u` | the type is renamed |
| `ALTER TYPE e ADD VALUE [IF NOT EXISTS] 'label'` | a variant is added last |
| `DROP TABLE [IF EXISTS] t`, `DROP TYPE [IF EXISTS] e` | the type is removed |

Each alters what an **earlier** statement created; one that names something else is
`VLT0182`. So are an `ALTER TABLE` with several comma-separated actions, `ADD CONSTRAINT`,
`USING`, `CASCADE`, and `ADD VALUE … BEFORE`/`AFTER`: the first three would be read and
then ignored, and the last would put a variant where declaration order does not. A
refusal inside a directory names the file and the line within that file, `line 4 of
`schema/migrations/002_orders.sql``.

There is no "down" direction and no migration table: the provider reads files, and never
a database.

## 9. JSON Schema

`@voltaic::provide "events.json"` reads a JSON Schema document.
`crates/voltaic-cli/tests/provide/events.vlt.md` is the example, and the reader is
`crates/voltaic-driver/vlt/json_schema.vlt.md`. It holds its own JSON reader, under two hundred
lines of `.vlt`, for ruling 4's reason: `serde_json` in `voltaic-driver` would be compiled
into the seed.

**What becomes a type.** Each schema under `$defs` (or the older `definitions`), named by
its key in PascalCase, and the root schema when it has `properties` or an `enum`, named by
its `title`. A schema is one of:

- an object (`"type": "object"`) with `properties`, which becomes a record. A property
  that is not in `required`, or whose `type` is a list holding `"null"`, is an `Option`;
- a string `enum`, which becomes an enum, its labels variants as in §4.

**A property's type.**

| JSON Schema | Rust |
|---|---|
| `integer`; with `"format": "int32"` | `i64`; `i32` |
| `number`; with `"format": "float"` | `f64`; `f32` |
| `boolean` | `bool` |
| `string`, with any `format` | `String` |
| `array` with `items` | `Vec<T>`, nested as written |
| `"$ref": "#/$defs/name"` | that schema's generated type |

A mapping on the attribute is keyed by the `format` when there is one and by the `type`
otherwise, so `@voltaic::provide "events.json" date_time = u64` types every
`"format": "date-time"` property and `integer = i32` narrows every plain integer. A hyphen
in a format is written `_`, because an attribute's mapping key is a name. Unlike SQL, no
JSON type is refused for want of a mapping: every `type` has an image in `std`, and
`format` is an annotation, so an unmapped one stays a `String`.

**What is refused.** `VLT0182`, at the line of the keyword: `oneOf`, `anyOf`, `allOf`,
`not`, `if`, `patternProperties`, an `additionalProperties` other than `false`, an object
or `enum` declared in place inside a property (name it under `$defs`), a `$ref` to anything
but `#/$defs/<name>`, an array whose items may be `null`, a property whose name is not a
Rust field name, a root that declares a type with no `title`, and a document that is not
JSON. `VLT0183`: a `$ref` to a name the file does not define. `VLT0184`: the name clashes
of §4. A `$ref` to another file or to a URL is never followed, which is the ticket's "no
network access, ever" for this format.

A schema that refers to itself directly makes a struct of infinite size, which rustc
reports (`E0072`); through an array it is an ordinary `Vec`. The provider does not check
either, because rustc does.

## 10. `voltaic sig` and a module's members

`voltaic sig` used to list a file's top-level definitions only, so nothing a provider
generated appeared in it. It now runs the provider first and lists each inline module's
`data` and functions after the definitions, as `module::name : shape`.
`crates/voltaic-cli/tests/provide/app.members` is the listing for §0's program:

```
main : () ! io
db::AccountStatus : data = Active | Suspended | InReview
db::Users : data { id : i64, name : String, email : Option<String>, status : AccountStatus, score : Option<f64>, type : String }
db::UserTags : data { user_id : i64, tag : String }
db::label : &Users -> String
```

`voltaic sig --json` carries the same rows as `members`, each
`{"module", "name", "declared"}`, beside `definitions`; the key is absent from a file with
no inline module, so the `voltaic-sig/1` documents of every other file are unchanged.

Two limits, both deliberate:

- **These are declarations, not judgements.** A `definitions` row is what Lattice
  inferred, with its effect row. A `members` row is the written signature or the generated
  shape, because Lattice does not walk an inline module (§7). The two are kept in separate
  lists so that one cannot be read as the other.
- **A `.vlt.sig` sidecar is unchanged.** It publishes a file's top-level interface, and an
  inline module's members are not importable through it today.

A refusal of the provider is now a refusal of `voltaic sig` too, with the same diagnostic
as `build`, where it used to list the file as if the attribute were not there.
