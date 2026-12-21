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

`crates/voltaic-cli/tests/provide/app.vlt` is that program, with `app.sql` beside it and
`app.vrs` its golden. The pass is `crates/voltaic-driver/vlt/provide.vlt`, and the DDL
reader `crates/voltaic-driver/vlt/schema.vlt`.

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
| — | JSON Schema is a later wave | §7 |

## 2. The attribute

`@voltaic::provide "<path>"`, optionally followed by type mappings,
`@voltaic::provide "app.sql" uuid = uuid::Uuid, numeric = f64`. The lexer hands the
driver `voltaic::provide = "app.sql"` for the first form and
`voltaic::provide("app.sql", uuid = uuid::Uuid, …)` for the second; `provision_of` reads
both. The format comes from the extension, and the table has one row, `.sql`.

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

Everything else is `VLT0182`, naming the line: another statement (`CREATE INDEX`, `ALTER
TABLE`, …), a column clause such as `DEFAULT`, `UNIQUE`, `REFERENCES` or `CHECK`, a table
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
`Compiled::inputs`, so a build script reruns on them. `voltaic watch` treats a `.sql` file
under the watched directory as a change, and watches a provided schema that lies outside
it.

## 6. Gates

- `crates/voltaic-cli/tests/provide.rs`: the golden and the run of every program under
  `tests/provide/`; a schema-only edit misses the cache, changes the output and is a rerun
  input; a `..` out of a scratch repository is `VLT0181`.
- UI cases `crates/voltaic-cli/tests/ui/provide_*.vlt` for `VLT0180` to `VLT0184`, their
  schemas under `tests/ui/schema/`.
- Unit tests in `schema.vlt` (the subset, lines, PascalCase), `provide.vlt` (both attribute
  spellings, the absolute path) and `watch_command.vlt` (`.sql` is relevant).

## 7. What is left on #149

- **JSON Schema**, the second format, as ruled.
- **A migrations directory** (several files, applied in order), and `ALTER TABLE`.
- **Wider DDL**: `DEFAULT`, `UNIQUE`, `REFERENCES` and `CHECK` are refused today. A
  `CHECK` could one day become a refinement on the field.
- **`voltaic sig`** does not list a module's members yet, generated or written, so the
  generated types appear in the `.vrs` and to Lattice but not in `sig`'s listing.
- **Spans.** Every generated node carries the attribute's span, so a diagnostic or an
  editor jump that lands on a generated type points at the attribute, not at the line of
  the schema. Not checked in the language server yet.
