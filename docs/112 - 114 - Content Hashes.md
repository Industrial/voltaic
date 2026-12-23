# 112 — Plan 114: Content hashes for definitions

Industrial/voltaic#55, item 22 of the technology list in #49. Every top-level definition gets
a hash of its normalised syntax tree, combined with the hashes of the same-crate definitions
it names. Renaming a local, reformatting, or editing a comment leaves the hash alone; changing
what the definition does moves it, and moves the hash of every definition that reaches it.
`voltaic hash` prints the hashes, writes them to a `<file>.vlt.hash` sidecar and checks that
sidecar. #54 (resumable `do`) is the first consumer: it uses the hash as its build identity.

## 1. Rulings this plan implements

The owner accepted every recommendation of the 2026-12-12 triage update on #55 on the same
day.

| # | Ruling | Where it lands |
|---|---|---|
| 1 | BLAKE3, already a `voltaic-driver` dependency, written as 64 hex characters | §4 |
| 2 | Normalisation strips spans, trivia and layout, and local binders including the implicit `it`; it normalises `$` against application, which must agree with #459's fmt fold, and imports against resolved paths through `names.vlt` (#352). A `voltaic fmt` run or `voltaic migrate --imports` must not change a hash. Top-level names stay part of the identity | §2 |
| 3 | Merkle-style over same-crate definitions; names from outside the crate enter by path text | §3 |
| 4 | The `.vlt` tree is hashed, under a `vh1:` tag. The compiler's fingerprint is not an input | §4 |
| 5 | A committed `<file>.vlt.hash` sidecar, written by `--emit` and checked by `--check`, kept apart from `.vlt.sig` | §5 |
| 6 | A hash is stable for a given `vhN` tag, and only for it | §4 |
| 7 | Three slices: the normalisation rules with their fixtures, the hash with its sidecar, and the CLI | §7 |

Also asked for with the rulings: a `.vlt.md` literate file (#158) is hashed as the module it
translates to, so editing its prose does not change a definition's hash (§2.6).

## 2. What normalisation does

`crates/voltaic-driver/vlt/hash.vlt.md` holds the pipeline and `alpha.vlt` the binder pass. A
file goes through six steps before anything is hashed, and each step is one of the ruling's
clauses.

### 2.1 Comments are deleted, not blanked

The source is lexed and every comment the lexer reports as trivia (`--`, `-- |`, `-- !`,
`{- … -}`) is blanked. A line that held nothing but a comment is then **deleted**, not left
blank. That difference is load-bearing: a blank line between two guard rows ends a ladder
(`differ/ladder_split`), while a comment line between them does not, so blanking a comment
line would hash a different program from the one written. Attributes are trivia too and are
kept, because `@derive` changes the program.

### 2.2 Layout is whatever `voltaic fmt` prints

The comment-free text is parsed, printed by `voltaic_fmt::format`, and the printout is parsed
again. That is how a `voltaic fmt` run is guaranteed not to move a hash: fmt is idempotent,
so a file and its formatted twin reach the same printout. It is also how fmt's rewrites — a
one-clause guard ladder over a parameter printed as equations, an import list merged — are
normalised without a second copy of their rules.

The printer is not a pure function of the tree: it reads the source to keep some layout the
author chose, which is why the tree that is hashed is the **re-parsed** printout rather than
the printer's input.

### 2.3 Spans and blank lines are dropped from the tree

What is hashed is the `Debug` rendering of the normalised item, with every `(start, end)`
span dropped, every `BlankLines` trivium removed, and every field that holds its default —
`None`, `false`, `[]` — left out. A blank line is not deleted from the text before parsing,
because it can end a ladder (§2.1); it is deleted from the rendered tree, where it can no
longer change what parses.

Leaving defaults out is what keeps the tag usable while the language grows. A feature that
adds a field to a node, as #156 added `range` to `DataDecl` while this plan was in review,
leaves every existing program with that field at its default, so their hashes do not move.
Within one compiler the elision loses nothing, because a node's fields are fixed and an absent
one can only have held its default.

### 2.4 Local binders become positions

`alpha.vlt` walks each definition with a stack of scopes. Every binder — a parameter, a
`let` or pattern binding, a lambda parameter, a `for` binder and cursor, a case arm's
pattern, a pattern in a condition, a comprehension's draw, a `where` entry, a local function —
is renamed `__vlt_l<n>` in the order binders are met, and each use is renamed to the binder
it resolves to, innermost first. A user identifier may not start with `__vlt_` (AGENTS.md), so
no renamed local can collide with a written name.

- **The implicit `it`.** Every clause binds `it` as its first position, unless its first
  pattern is a receiver pattern, whose binder takes that position instead. So `area (s
  Square)` and `area (shape Square)` hash alike (`same/receiver`).
- **A punned field** is expanded first: `Point { x }` in a pattern or a record is `Point { x =
  x }`, so renaming the local does not leave the field name behind.
- **A signature's parameter names** are positions too: the parser copies a single clause's
  parameter names into the signature, and they are binders, not identity.
- **`where` entries** are bound before the clause body and before each other, so they may
  refer to one another in any order.
- **A format string** a macro receives as a plain literal has each `{name}` that names a local
  renamed with it. An interpolated string is already a tree and needs nothing.

Not renamed: a type variable, a name inside a `rust!` hatch or a verbatim macro body, and a
field or method name. The first is a binder this milestone leaves alone; the other two are
Rust text the parser does not read.

### 2.5 `$`, parentheses and method calls

`f $ g x`, `f (g x)` and fmt's fold of one into the other are the same call. Every call's
`is_dollar` is cleared, and every argument is wrapped in parentheses exactly when it is not
atomic, so both spellings render one tree (`same/dollar`). `x.f $ y` parses as a call of the
field `x.f` and `x.f (y)` as a method call; both emit `x.f(y)`, so the first is rewritten as
the second.

### 2.6 Imports become the paths they name

The file's imports, together with the ones `names.vlt` would insert for a bare type name it
resolves, are read into a table from the name in scope to its full path. A free name, a path's
head, a pattern's constructor and every word of a type are spelled through it, so `import
std::collections::HashMap` followed by `HashMap` hashes like a bare `HashMap` that `names.vlt`
resolves, and like `std::collections::HashMap` written in full (`same/imports`). That is the
ruling's guarantee that `voltaic migrate --imports`, which deletes exactly the imports
`names.vlt` can re-derive, never moves a hash. Import items themselves are not definitions and
are not hashed.

A **literate** `.vlt.md` is translated (#158) before step 1, and its prose becomes comments,
which step 1 deletes. A prose edit therefore moves nothing, and a `.vlt.md` hashes like the
`.vlt` with the same code (`same/literate`).

## 3. What a definition is, and what it depends on

A definition is a top-level `fn` (a method inside a `data` block is named `Type::method`), a
`data`, a type alias, a `class`, an `instance` (named `instance <Class> <Target>`), a
constant, a `test` (named `test "…"`), a pattern synonym, an operator declaration, a `unit`
and an `extern` block. Its name is part of its identity: two definitions with the same body
and different names hash differently, as Unison's do not, because Voltaic's names are what
other code and the emitted Rust refer to. A name defined twice in one file is told apart as
`name #2`.

The **unit** is a crate. A file under a directory named `vlt` is hashed together with every
`.vlt` and `.vlt.md` beside it; any other file stands alone. A definition depends on:

- a definition in its own file that it names bare;
- a definition in another file of the unit that it names as `crate::<file>::<name>`, directly
  or through an import (`unit/`);
- every method of the unit with the name of a method it calls with `.name`. Lattice is not run,
  so the receiver's type is unknown and every method of that name is taken. That can only make
  a hash move more often than it must, never less.

The hash of a definition covers its own normalised tree and, for each dependency, the
dependency's name and **hash**. A group of mutually recursive definitions is hashed as one:
the group's digest covers every member's tree and every dependency outside the group, and a
member's hash is the digest with its name (`differ/mutual`). So changing a literal moves the
definition, everything that names it, everything that names those, and nothing else
(`differ/literal`, `differ/method`).

A name from outside the crate — `std`, another crate, a Rust path — enters by the text it
resolves to, and nothing more: not that crate's version, not its signature. `std::cmp::max`
and `std::cmp::min` differ (`differ/outside_path`); a new release of a dependency changes no
hash. `.vlt.sig` is not an input either, since it is derived from the tree already hashed.

## 4. The hash

BLAKE3 over length-prefixed fields: the tag, then each member's name and normalised tree, then
each outside dependency's name and hash, sorted. It is written `vh1:` and 64 hexadecimal
characters. Nothing about the compiler enters it — not its version, not the `Fingerprint`
the incremental cache keys on (doc 15), not the emitted Rust. The cache and this hash share
nothing: the cache keys on raw source bytes because any change to them may change its output,
which is the opposite of what is wanted here.

**Stability is per tag.** Two machines and two clean builds give the same hash for the same
source under `vh1`. Any change that moves a hash for unchanged source — a new normalisation, a
change to the tree's shape or to its `Debug` rendering — must bump the tag to `vh2`, and no
promise is made across tags. The fixture sidecars are what catch such a change: the tree is
rendered by derived `Debug`, so renaming a node or a field, or a field whose default is not
one of the three that are elided, moves hashes, and `every_fixture_sidecar_is_current` fails
until someone decides between a bug and a new tag.

## 5. The sidecar and the command

```
voltaic hash <file-or-dir>...              # name<TAB>vh1:hash, one line per definition
voltaic hash --emit <file-or-dir>...       # write <file>.vlt.hash beside each file
voltaic hash --check <file-or-dir>...      # fail naming every stale or missing sidecar
voltaic hash --json <file-or-dir>...       # [{"file", "name", "hash"}]
voltaic hash --normalised <file-or-dir>... # each definition's normalised tree
```

The sidecar is the plain output: one line per definition in source order, `name`, a tab, the
hash, with no header and no timestamp, so a diff is local to the definitions whose hashes
moved. It is separate from `.vlt.sig` because the two change on different edits: a signature
moves when the API does and a hash when behaviour might, and folding one into the other would
churn every signature line on any body edit. For a `.vlt.md` the sidecar is `<file>.vlt.md.hash`,
as its `.vlt.sig` is `<file>.vlt.md.sig`.

With more than one file the plain output prefixes each line with the file. `--normalised`
prints what is hashed, which is the answer to "why did this hash move".

The compiler's own crates commit no `.vlt.hash` sidecars, and `voltaic fmt` writes none. The
sidecar is for a project that wants its definitions' identities under review; the compiler is
already gated on its generated Rust, and a sidecar that every concurrent change to a crate
would have to regenerate is cost with no reader.

## 6. Fixtures

`crates/voltaic-cli/tests/hash/` is the rules as pairs, run by `crates/voltaic-cli/tests/hash.rs`:

| Case | Rule | Pair |
|---|---|---|
| `same/rename_local` | §2.4 | parameters, loop cursor, lambda, guard-pattern binders renamed |
| `same/reformat` | §2.2 | hand layout, and `a.vlt` is exactly what `voltaic fmt` makes of it |
| `same/comments` | §2.1 | line, trailing and doc comments added |
| `same/dollar` | §2.5 | `Some (n + 1)` / `Some $ n + 1`, and a method's argument |
| `same/imports` | §2.6 | `import std::collections::HashMap`, a bare `HashMap`, and the path in full |
| `same/receiver` | §2.4 | `area (s Square)` / `area (shape Square)` |
| `same/order` | §3 | two definitions in either order |
| `same/literate` | §2.6 | a `.vlt` and a `.vlt.md` with prose between its blocks |
| `differ/literal` | §3 | `answer` 41 → 42 moves `answer`, `doubled` and `reported`, not `unrelated` |
| `differ/rename_top` | §3 | renaming `step` moves its caller; a top-level name is identity |
| `differ/outside_path` | §3 | `std::cmp::max` → `min` |
| `differ/mutual` | §3 | one edit inside a recursive pair moves both and their caller |
| `differ/ladder_split` | §2.1 | a blank line that ends a ladder is a different program |
| `differ/method` | §3 | a method's body moves a caller that reaches it with `.name` |
| `unit/` | §3 | an edit in `numbers.vlt` moves `lib.vlt`'s `scaled`, which imports it |

Each `same` case's files must hash alike name for name; each `differ` pair must move exactly the names
in its `changes.txt`. Every fixture carries its `.vlt.hash` sidecar, checked with `--check` on
every CI run, which is the "same on two machines" criterion: the hashes were written on one
machine and are checked on another. The corpus is excluded from `vlt-fmt.sh` and
`fmt_roundtrip.rs`, because its `b.vlt` files are deliberately unformatted.

## 7. Slices

The ruling split the work into three slices — the normalisation rules with their fixtures,
the hash with its sidecar, and the CLI — and asked for as many as could ship. All three
shipped in one pull request, because each slice's gate is the next one's
code: the fixtures are checked through the command, and the command is a thin reader of the
sidecar functions.

## 8. What is left

- **Type variables are not renamed.** `f : a -> a` and `f : b -> b` hash differently. They are
  binders, but a signature's type text is not parsed into a tree the walk can scope.
- **A local named inside Rust text** — a `rust!` hatch, a verbatim macro body — is not
  renamed, so renaming it moves the hash.
- **A method call reaches every method of that name** in the crate (§3), over-approximating.
  Lattice knows the receiver's type and could narrow it; doing so would make the hash depend on
  inference, which this milestone keeps out.
- **Cross-crate dependencies are text.** A workspace dependency's own hashes could enter the
  Merkle tree instead of its path; #54 does not need it.
