# Migrating from Voltaic 1 to Voltaic 2

The language is still Voltaic. What changed is its generation: new file extensions, 41
keywords (the nine control keywords `otherwise`, `until`, `when`, `guard`, `while`, `if`,
`case`, `of` and `for` are deleted), signature lines optional, receiver patterns in place
of the `instance` header, and `>>>`/`<<<` deleted.

**Voltaic 2.0.0 is the first half of the surface contraction.** What it ships is stated
in §3. The rest (`|>` deleted, no `pub`, `else`/`.must`/`~` replacing `try`/`catch`/`?`/
`??`/`<-`, inferred borrows, or-patterns, `as` casts and `ref`, and the cut to 11
keywords) is **Voltaic 3** (Industrial/voltaic#289), and is collected in §3.11. Code
written for 2.0.0 keeps compiling in the meantime, because none of those constructs is
deleted yet.

**Most of it is mechanical.** `voltaic migrate` does the mechanical part, refuses what
it cannot do, and proves its own work by generating byte-identical Rust. Some
constructs have no mechanical answer and §6 is the whole list.

- Normative: `docs/86 - Voltaic 2.md` (the language), `docs/87 - Voltaic 2 Surface
  Design.md` (the surface).
- Why: `docs/90 - 92 - The Charter Reversal.md`.
- The tool: `docs/101 - 103 - The Generation Migrator.md`.

---

## 1. Run the migrator

```bash
voltaic migrate src/            # classify and rewrite
voltaic migrate --dry-run src/  # classify only, write nothing
voltaic migrate --simplify src/ # pass 2: delete the signature lines inference reproduces (§1.1)
voltaic migrate --headers src/  # remove the `instance` header (§1.2)
voltaic migrate --review r.md src/  # write a checklist of what a person still reads
```

The respell transforms run in the default pass: `otherwise`, `guard`, `until`, `while`,
`if`, `case`/`of` and `for` each become the spelling 2.0.0 reads, listed under
"What ships today" below. Each deleted spelling is `VLT0118`, naming its replacement.

Every file is classified, and the class determines what happens:

| Class | What the migrator does |
|---|---|
| **auto** | rewrites it, and proves the rewrite by generating Rust byte-identical to what Voltaic 1 generated |
| **review** | rewrites it and names it in the report — the rewrite is correct, but you want to read it |
| **manual** | **refuses**, naming the construct and the line. §6. |

A `manual` file is left untouched. A half-migrated file that compiles is worse than one
that was skipped, which is why the tool refuses rather than guesses.

**What ships today, and what does not** (Industrial/voltaic#35, doc 86 §8.8). The
command, its three classes, `--dry-run`, the `.sdx` → `.vlt` rename and the gate are
built. The rewrites it carries are the `|>` collapse (§3.11; `|>` itself is still accepted) and the six wave-2
deletions — `| otherwise =` to `| _ =`, `guard e is p else` to `p = e else`, a
statement `if c` / `else if d` / `else` to the rows `| c =` / `| d =` / `| _ =`, a value
`x = if c` to `x =` over the same rows two columns further in (a trailing comment moves
after the row's `=`), `case e of` to pattern rows `| e is P =` (a guard joins with `&&`,
a typed arm binds its name with the type as the row's first line), `while c`
to a `loop` whose first statement is the row `| !(c) =` and `break` (`while e is p` to
`loop` then `p = e else break`), `until c` to the same with `| !!(c) =`, and `for p in e` to a cursor `mut it = (e).into_iter ()` over a `loop` whose first statement is `Some p = it.next () else break` (nested loops number their cursors `it1`, `it2`) — plus the
canonical form `voltaic fmt` prints. Two adjacent `else`-less `if`s need a blank line
between their ladders, and that line reaches the generated Rust, so such a file is
refused: add the blank line, review, and migrate the rest. The same holds for a
statement `case` beside another ladder. An `if` inside an argument, an `if` whose
condition spans lines and a one-arm `case` are `manual` (§6.5, §6.6). The constructs of §3.11
gain their transform in Voltaic 3 (#289), when each is deleted. Until then a file the
compiler can no longer read is refused with the parser's diagnostic. A file holding a
deleted spelling can only be gated against the Rust recorded beside it (`.xrs` or
`.vrs`), because no current compiler reads it; without one it is refused. `--simplify` is pass 2
(§1.1). `--review <file>` writes a checklist, one `- [ ]` line per construct a person
still has to read, so a `review` file's read can be recorded rather than remembered.

The classes are counted from the code: string literals are blanked first, so a
construct a string only names is not a finding. A nested optional written as an
explicit type is `review`, not `manual` — pass 1 keeps the type exactly as written,
so nothing flattens — and the note is there so pass 2 leaves it alone.

The gate has three parts. The rewrite must be a formatter fixpoint. Its generated Rust
must be byte-identical to the original's, which comes from the compiler when it can
read the original and otherwise from the `.xrs` or `.vrs` beside it. And its inferred
signatures are compared with the original's: a difference does not refuse the file,
because the Rust already proves the program unchanged, but it is printed as
`review:` with both lines, since one of the two spellings was inferred wrongly.

### 1.1 It migrates in two passes, and so should you

Pass 1 translates and **keeps your explicit types and modes as ascriptions**. The
output is correct and verbose: `&self` becomes `self @shared`, a signature line becomes
an inline ascription.

```bash
voltaic migrate --simplify src/
```

Pass 2 deletes the ascriptions the solver infers identically — gated by the same
byte-identity check, so a deletion that would change the program is refused.

Today that means **signature lines**: each is tried on its own, kept deleted only if
the file's generated Rust is byte-identical and still a formatter fixpoint without it,
and an `export` on the line moves to the first equation. A signature holding a nested
optional is never tried (§6.2). The run reports how many were load-bearing, per file
and in total; `--dry-run` reports without writing. Over Voltaic's own compiler, on
2026-12-07, 125 of 1,732 signature lines were deletable: 93% are load-bearing.

Run pass 1, commit, then run pass 2. The intermediate commit is ugly and it is the one
you can review.

### 1.2 Removing the `instance` header

```bash
voltaic migrate --headers src/
```

Plan 98 (Industrial/voltaic#31) deletes the `instance` header for a class declared in
Voltaic and for an inherent block. `--headers` rewrites every such block and nothing
else in the file:

- a member that takes `self` becomes a receiver equation, `area (self Square) = …`,
  with its signature line kept;
- a member that takes no `self` is defined the way it is called, `Square::unit = …`;
- `const X : t = v` becomes `const X Square : t = v`, and `type I = t` becomes
  `type I Square = t`;
- comments and `export` stay with each member.

A header stays where nothing else can say what it says: a foreign trait such as
`Display`, a `* -> *` class such as `Monad`, a multi-parameter class, `unsafe instance`,
a constrained or `given` instance, and a block carrying an attribute or written over a
type variable.

The gate is the same byte-identity check, with two differences it reports for review
rather than refusing: a comment above the header moves inside the `impl`, and two
headers for one type become one `impl`. A file the compiler cannot build (a diagnostics
fixture, say) is rewritten with a note saying nothing was compared. Running it twice
changes nothing the second time.

---

## 2. Extensions

| | Voltaic 1 | Voltaic 2 |
|---|---|---|
| source | `.sdx` | `.vlt` |
| generated Rust | `.xrs` | `.vrs` |
| source map | `.xrs.map` | `.vrs.map` |
| signature sidecar | — | `.vlt.sig` |

`.sdx` was accepted for one release, with a deprecation note naming
`voltaic migrate`. **Voltaic 3.0.0 no longer reads it**: `build`, `check` and `fmt`
refuse a `.sdx` with a pointer to `voltaic migrate`, and directory walks skip it.

Two renames reach your output rather than your source:

- generated identifiers go from `__rdx_a0` to `__vlt_a0`. Both prefixes stay reserved,
  so a program that used `__rdx_` before it was reserved keeps failing rather than
  starting to pass.
- diagnostic codes go from `RDX####` to `VLT####`, and are renumbered into ranges —
  `VLT04xx` types, `VLT06xx` modes, `VLT07xx` effects, `VLT08xx` refinements. If you
  match on codes in tooling, this is a breaking change.

---

## 3. The construct table

What 2.0.0 does with each Voltaic 1 construct. The **Class** column is the migrator's.
Anything 2.0.0 does **not** change is marked *unchanged*, and the constructs that wait
for Voltaic 3 are in §3.11, not here.

### 3.1 Definitions

| Voltaic 1 | Voltaic 2.0.0 | Class |
|---|---|---|
| `f : T -> U` on its own line | **optional** — inferred when inference reaches a written type; `VLT0128` when it reaches none. `voltaic sig` prints it; `--simplify` deletes the lines inference reproduces | auto |
| `f x = …` | unchanged | — |
| multiple equations | unchanged | — |
| `\| guard = …` | unchanged | — |
| `otherwise` | `_` (`VLT0118`) | auto |
| `where` group | unchanged | — |
| `name = expr`, `mut name = expr` | unchanged | — |

### 3.2 Control flow — nine keywords deleted

| Voltaic 1 | Voltaic 2.0.0 | Class |
|---|---|---|
| `if` / `else` / `else if` (statement) | ladder rows `\| c =` / `\| d =` / `\| _ =` | auto |
| `x = if c …` | `x =` over the same rows, two columns further in | auto |
| `if` inside an argument, or over a multi-line condition | bind the ladder first. §6.5 | **manual** |
| `case x of` | pattern rows `\| x is P =`; two or more rows on one scrutinee fold into a `match`, which rustc checks for exhaustiveness | auto |
| `case` with one arm | a binding, `(P) = e`. §6.6 | **manual** |
| `guard e is p else r` | the binding's `else` tail, `p = e else r` | auto |
| `when`, `until c` | a row `\| !!(c) =` and `break` in a `loop` | auto |
| `while c` | `loop` whose first statement is the row `\| !(c) =` and `break`; `while e is p` is `loop` then `p = e else break` | auto |
| `for p in e` | the cursor loop: `mut it = (e).into_iter ()`, then `loop` with `Some p = it.next () else break` (the emitter folds it back into Rust's `for`) | auto |
| `cond`, `switch`, `iff`, `unless`, `then` | the ladder | auto |
| `loop`, `break`, `continue` | unchanged | — |

Each deleted spelling is `VLT0118`, and its message names the replacement. `in` is
contextual now: it is a keyword only as the generator word of a comprehension.

### 3.3 Effects — *unchanged* in 2.0.0

`Result<T, E>`, `Option<T>`, `x?`, `try`, `catch`, `??`, `do .and_then` with `<-`,
`async` and `.await`, and `.unwrap` all keep their Voltaic 1 spelling and meaning. The
one change here is `errors E`, which is now `data E` with a display string per variant:

| Voltaic 1 | Voltaic 2.0.0 | Class |
|---|---|---|
| `errors E` | `data E` with a display string per variant | auto |
| `errors` positional `#{0}` | named payloads: `Missing (key String)` with `"{key}"` | auto |

The `else`/`.must`/`~` replacements, and the deletion of `try`/`catch`/`?`/`??`/`<-`,
are Voltaic 3 (§3.11).

### 3.4 Ownership — *unchanged* in 2.0.0

A receiver's mode may be left to inference (`self` in a receiver pattern), but `&T`,
`&mut T`, lifetimes and `.clone()` are written exactly as before. Inferred
non-receiver borrows are Voltaic 3 (§3.11).

### 3.5 Application order — the one that changes how code reads

| Voltaic 1 | Voltaic 2.0.0 | Class |
|---|---|---|
| `f x` | unchanged | — |
| `.trim raw` (receiver last) | still accepted in head position; `raw.trim` is the canonical form | auto |
| `.insert k v m` | still accepted; `m.insert k v` | auto |
| `raw \|> .trim \|> .len` | **deleted** (#289 wave 3): `VLT0118`. `(raw.trim ()).len ()` | auto |
| `f >>> g` | **deleted.** A lambda: `\x -> g (f x)`. §6.4 | **manual** |
| `g <<< f` | **deleted.** The same lambda. §6.4 | **manual** |
| `.ok $ read path` | unchanged | — |
| `.insert k _ m` (a hole) | `m.insert k _` — **the hole's position moves** | review |
| `(.name)` as a field selector | `(.name)` — unchanged | — |

The hole row is `review` because the hole marks a *position*, and reversing the
receiver order moves it. The migrator gets it right; you want to look.

### 3.6 Declarations

| Voltaic 1 | Voltaic 2.0.0 | Class |
|---|---|---|
| `data P { x : f64 }` | `data P { x f64 }` — juxtaposition, no `:` | auto |
| `deriving (Debug, Clone, Copy)` | computed from the fields; an explicit list is still accepted | — |
| a type that must **not** be `Copy` | `data !Copy P { … }` | review |
| `deriving (serde::Serialize)` | `#[derive(serde::Serialize)]` — a dependency's derive stays an attribute | auto |
| `deriving template` | **deleted.** §3.7, §6.3 | see §3.7 |
| `P : T ->` arm ascription | **deleted** (`VLT0118`) | auto |

### 3.7 Classes

| Voltaic 1 | Voltaic 2.0.0 | Class |
|---|---|---|
| `class C` with signatures | unchanged | — |
| `instance C T` header, for a class declared in Voltaic | **deleted** (`VLT0118`) — each member is an equation with a receiver pattern, `area (self Square) = …` | auto (`--headers`) |
| `instance T` (inherent) | the same receiver equations; a member with no receiver is `Square::unit = …`; `const X Square : t = v`; `type I Square = t` | auto (`--headers`) |
| a member signature restated inside an instance | kept as the equation's signature line | — |
| `instance Display T`, `* -> *`, multi-parameter, `unsafe`, constrained or attributed blocks | the header **stays** | — |
| an instance in a different file from its class | legal where the class publishes its `.vlt.sig` sidecar; the old `RDX0101` trap is gone | auto |
| `deriving template` whose body is the same for every type | a class-constraint receiver, `describe (s impl Display) = …`, when one blanket impl serves every type | review |
| `deriving template` forwarding to a field (`Field0`, `Fields`, `FieldNames`) | **no mechanical answer.** §6.3 | **manual** |

### 3.8 Modules — *unchanged* in 2.0.0

`import`, `use`, `mod`, `export` and `export(crate)` are as in Voltaic 1. No `pub`,
and no import deletion, until Voltaic 3 (§3.11).

### 3.9 Strings, macros, tests — *unchanged* in 2.0.0

`println! \-> "{name}"`, `"{x}"`, `\->` and `assert! \-> cond` are as in Voltaic 1; the hole marker moved from `#{` to `{` in #315 (§3.11).

### 3.10 Kept exactly

Sections `(+ 1)`. Holes `_`. Pattern synonyms. `over` and `:=`. `infixl 6 <+> = merge`.
Attributes. `rust` blocks. Comments as trivia, preserved into the output. The off-side
rule. Comprehensions, with `in` as the generator word.

### 3.11 Voltaic 2 → 3 (#289)

Voltaic 3 is the second half of the surface contraction (`docs/97 - 99 - The Surface
Contraction.md`). Each wave below gives the old spelling, the new one and what rewrites
it. Run `voltaic migrate src/` first (the default pass respells), then the flagged passes
in this order: `--propagate`, `--imports`, `--simplify`, `--headers`. Fixtures named
below live in `crates/voltaic-cli/tests/migrate/` as `<name>.vlt` beside
`<name>.migrated.vlt`, and the migrate suite gates every pair.

| Wave | Old (2.0) | New (3) | Rewritten by |
|---|---|---|---|
| 3 | `.f (.g x)`, `\|>` | `x.g ().f ()`, multi-line `.` chains | default pass |
| 4 | 41 keywords | 39 keywords | n/a (a count) |
| 6 | `export`, `export(crate)` | `pub`, `pub(crate)` | default pass; `--imports` |
| 7 | `try`, `catch`, `??`, hand-written `?` | `else`, `.must`, `~` | default pass; `--propagate` |
| 8 | `&x` on a non-receiver argument | inferred | manual |
| 9 | `#[derive(Debug)]`, `#![allow(x)]` | `@derive Debug`, `@!allow x` (#318); the old spelling is `VLT0118` | default pass (`attributes.vlt`) |
| #319 | `data P { x f64, y f64 }`, `deriving (Debug, Clone)` | `data P` with one `name type` field per line, `@derive Debug Clone`; the old spellings are `VLT0118` | default pass (`data_old.vlt`) |
| #315 | `"#{x}"`, `"#{x:.2}"`, a literal `{` or `}`, `\#{` | `"{x}"`, `"{x \| .2}"`, `{{` and `}}`, `#{{` | `voltaic migrate --interpolation` |
| #317 | `x := x + v` (same pure place both sides) | `x += v`; also `-= *= /= %= ^= &= \|= <<= >>=` | default pass (`voltaic fmt`) |
| 9 | ladders of `\| x is A =` rows | or-patterns, `as`, `ref` | manual |
| #320 | `area (self Square) = self.side`, `area : &self -> f64`, `{self.x}` | `area (it Square) = it.side` (or a member under its type, `area = side`), `area : &Self -> f64`, `{it.x}`; `self` is `VLT0118` | default pass (`retired_self.vlt`); `--members`, `--receivers`, `--it` |
| #316 | none: additive. `(_ + 1)` and `(10 - _)` are new spellings of the right and left sections, and `(.f)` is now a call when `f` is a declared or std method | nothing to migrate; a field named like a std method (`len`) is the one case that changes, write the lambda out | none |

#### Wave 3: `|>` deleted, multi-line `.` chains

```
count s = .len (.trim s)      -- 2.0
count s = s.trim ().len ()    -- 3.0
```

`|>` is `VLT0118`. The default pass joins a chain upward, parenthesises it and gives an
argument-less stage `()`. Fixtures: `pipeline`, `multi_pipe`, `ladder_pipe`.

#### Wave 4: 39 keywords, not 11

`try` left the keyword list (40 to 39) and `export` became `pub` (a respell, not a
cull). The count is asserted by the lexer's keyword test. **Why not 11 is declined**:
doc 97 M16 and `docs/DECLINED.md` record that the other construct-spelling keywords
(`import`, `module`, `class`, `data`, `type`, `test`, `errors`, ...) each earn a position
a name could not, so cutting them costs more than it saves. Nothing to migrate.

#### Wave 6: `pub`, no `export`, imports resolved

```
export(crate) double : u32 -> u32    -- 2.0
pub(crate) double : u32 -> u32       -- 3.0
```

`export` is `VLT0118`; the default pass respells every visibility form (fixture
`export_pub`). `voltaic migrate --imports` then deletes each `import` the resolver
proves redundant, and `VLT0501` reports a bare name that is ambiguous across the crate,
its dependencies and `std` (fixture `imports`). **Manual:** deleting `import` and
`module` themselves is declined, so about 340 import lines stay by design.

#### Wave 7: `else`, `.must` and `~` replace `try`, `catch`, `??`

```
fallback s = port s catch 0         -- 2.0
fallback s = (port s else 0)       -- 3.0
anonymous _ = label () ?? "anon"  -- 2.0
anonymous _ = (label () else "anon")  -- 3.0
```

The default pass respells `catch` and `??` to `else` (fixture `retired_else`) and drops
the `try` keyword from a function-tail block; a `try` bound to a name becomes a helper
function (fixture `retired_try`). `voltaic migrate --propagate` adds
`#![voltaic::propagate]`, removes the `?` it can now prove redundant and writes `~` where
a `Result` is kept as a value (fixtures `propagate`, `propagate_chain`).
**Manual:** a `?` the finder cannot see through (foreign-type chains, `?` before `is` or
`else`) stays, because propagation is opt-in per file and defaulting it on would change
the meaning of unmigrated files.

#### Wave 8: inferred borrows

A non-`Copy`, non-receiver parameter takes its borrow mode from the callee's signature,
so `.as_ref`, `.to_owned`, `.borrow` and `'a` are deleted where inferred. **Manual:**
the rewrite needs each callee's signature in scope, so `voltaic migrate --simplify`
deletes only signature lines and leaves borrows to be read by a person.

#### Wave 9: or-patterns, `as`, `ref`

Or-patterns (`| age is 13 or 14 =`), `n as u8` casts (`as T` ends the cast: a trailing `*` is
`VLT0104`), `&raw const` borrows and `ref` / `ref mut` binders are new spellings that no
2.0 program needs. **Manual:** nothing is deleted, so there is nothing to rewrite; a
ladder, a `: T` ascription and a binding keep working.

#### Implicit receivers: `self` is no longer a keyword (#320)

```
area : &self -> f64                    -- 2.0
area (self Square) = self.side * self.side

area : &Self -> f64                    -- 3.0
area (it Square) = it.side * it.side

data Square                            -- 3.0, a member under its type
  side f64

  area = side * side
```

The keyword count goes from 39 to 38 (doc 86 §9.1's list from eleven to ten). `self`
is `VLT0118` everywhere but an `import` (`import std::fmt::{self, Write}`) and a
`self::` path. The default pass respells it: a signature writes the receiver as its
type (`Self`, `&Self`, `&mut Self`, `mut Self`), and an equation, a body and a string
hole name it `it` (fixture `retired_self`). The tree still reads the old spelling when it
migrates, so the gate compares the generated Rust of both sides, and it must be
byte-identical. `voltaic migrate --members` then moves a receiver equation under its
type, where fields are in scope by name; `--receivers` drops a signature's receiver and
`--it` respells `self` alone, each with the same gate. **Manual:** a member whose body
already binds `it` (a loop cursor, a lambda parameter) is refused by the gate, because
`it` would then name two things; rename the local, or name the receiver
(`looped (c Counter) = …`).

#### Interpolation: `#{x:spec}` to `{x | spec}` (#315)

A hole is `{expr}`, its format spec follows ` | ` (the first depth-0 pipe with whitespace
on both sides, not `||`), a literal brace is doubled and a lone `}` stays literal. The old
lexer cannot be undone by the new one, so `voltaic migrate --interpolation <paths>` carries
its own copy of the old rules: it reads `#{x:spec}` and writes `{x | spec}`, doubles every
plain `{` and `}` inside a string, turns `\#{` into `#{{`, and leaves comments, raw strings,
verbatim macro bodies (`format!("{}", n)`) and an unterminated string exactly as written.
A file whose result no longer parses is refused and left untouched. Run it once, on a
2.0 tree: it is not idempotent, because `{x}` read under the old rules is a literal.
The fixture pair is `tests/migrate/interpolation.vlt` and `interpolation.migrated.vlt`, and
the migrated file builds to the Rust recorded in `interpolation.vrs`.

#### Compound assignment: `x := x op v` to `x op= v` (#317)

`=` binds a new name and `:=` mutates an existing `mut`; `:=` stays for plain
reassignment (`x := 0`) and compound operators replace the read-modify-write.

```
count := count + 1    -- 2.0
count += 1            -- 3.0
```

`voltaic fmt` rewrites it when the place is the same pure place on both sides (a name,
`self` field, field chain, or an index by a name or number) and the operator is one of
`+ - * / % ^ & | << >>`. The generated Rust changes from `x = x + v;` to `x += v;`, which
is equivalent, and the migrate gate accepts exactly that difference. Fixture:
`compound.vlt` beside `compound.migrated.vlt` and the recorded `compound.vrs`.

#### Kept by decision

| Kept | Why |
|---|---|
| `?` | the spelling for a call whose fallibility the finder cannot see; deleting it would make propagation implicit everywhere |
| `<-` | the bind of `do`; no other spelling reads as sequencing |
| `import` | the resolver makes it optional, and a visible dependency line is cheaper than a hidden one |
| `&` | the call-site borrow for a signed callee; inference cannot see a callee it has no signature for (wave 8d) |
| 38 keywords | each remaining keyword names a construct no position or name could carry (wave 4; #320 removed `self`) |

#### Still ahead: the surface of #321

Juxtaposed type arguments (#313), bracket-chosen comprehensions (#314), `print` (#315, interpolation done above), `.f` and `_` (#316), `op=` (#317), `@` attributes (#318),
off-side `data` (#319) and implicit receivers (#320, which deleted `self`, above) land with
their own transforms. Until they do, 2.0 spellings still compile.

---

## 4. What you gain

What 2.0.0 gives you that Voltaic 1 could not express, and one thing Rust cannot:

| | |
|---|---|
| **pattern rows folded into `match`** | `case` is gone, and two rows on one scrutinee are checked for exhaustiveness by rustc (§3.2) |
| **receiver patterns** | `area (self Square) = …` attaches a method to a class or a type with no `instance` header, and a class's equations may sit in another file (§3.7) |
| **refinements** | `head (xs [a] where xs.len > 0) = xs.0` — checked at compile time, erased at runtime, and `head []` does not compile. Rust cannot say this |

Or-patterns (`is_space ' ' \| '\t' \| '\n' = true`), `as` casts and `ref` / `ref mut`
patterns are **Voltaic 3** (§3.11); 2.0.0 still declines them.

And one tool with no Rust equivalent: `voltaic check --semver` diffs your crate's
inferred API against a previous version's and tells you what narrowed. A written
signature cannot be diffed against the signature it replaced, because the old one is
gone.

---

## 5. Working without signatures

The source stops carrying them. Four things give them back:

```bash
voltaic sig src/cursor.vlt           # the inferred judgement of every definition
voltaic sig --why peek               # why `shared` and not `unique`
```

- **`<file>.vlt.sig`** is generated by `voltaic fmt`, committed, and diffed in review.
  A change to an `export`ed definition's inferred type is a one-line diff in your pull
  request. It is also what downstream crates compile against — there is no cross-crate
  inference.
- **The LSP** shows every inferred judgement as an inlay hint, `--why` on hover, and a
  code action that writes an inferred signature into the source as an ascription.
- **`voltaic check --require-signatures`** demands a written ascription on every `export`ed
  definition, checked against inference. Off by default. Voltaic's own crates turn it
  on, and that is the recommendation for a published library: infer internally, state
  your API.

---

## 6. The constructs with no mechanical answer

These are the `manual` class. §6.1 and §6.2 are **Coming in Voltaic 3 (#289)**:
they describe the effect-row surface (§3.11, wave 7), which 2.0.0 does not have, so in
2.0.0 `do` and nested optionals are unchanged and the migrator refuses nothing for them.
§6.3 is a loss recorded in the specification rather than discovered by the tool; composition (§6.4) and the one-arm `case` (§6.6) were
found by the gate, and §6.5's two `if` shapes have no ladder spelling where they stand.

### 6.1 `do` over your own type — Coming in Voltaic 3 (#289)

*Not in 2.0.0: `do .and_then` over a user type still works. The rest of this section
describes the wave 7 surface.*

Voltaic 1's `do .and_then` works over **any** type with an `and_then`-shaped method.
Voltaic 2's effect row has a closed alphabet — `fail`, `none`, `async`, `io`, `mut`,
`panic`, `diverge` — so it cannot reach a user type.

Rewrite as an explicit chain:

```
# Voltaic 1
doubled = do .and_then
  n <- Tally { value = 5 }
  Tally { value = n * 2 }

# Voltaic 2
doubled = (Tally { value 5 }).and_then (n -> Tally { value (n*2) })
```

For a two-row block this is terser. **For a five-row chain, Voltaic 1 was terser**, and
the specification says so: doc 86 §5.6 records it as a debt rather than a decision, and
doc 93 §6 names the venue — a `with M` block modifier that names the type rather than
the method.

### 6.2 Nested optionals — Coming in Voltaic 3 (#289)

*Not in 2.0.0: `Option<Option<T>>` is not flattened and `~` is not wired. The rest of
this section describes the wave 7 surface.*

Voltaic 1 deliberately does not flatten `Option<Option<T>>`. An effect cannot nest, so
Voltaic 2 does flatten, and `~` recovers the shape:

```
# Voltaic 1: Option<&Option<String>>
nickname_of u = try
  profile = &(.as_ref u)? .profile
  Some (&(.as_ref profile)? .nickname)

# Voltaic 2: ?(?String)
nickname_of u = ~u.profile.nickname
```

Without the `~` you get `?String` — flattened, and silently. The migrator cannot tell
whether you relied on the nesting, so it refuses. **Read every one of these**; the
terser spelling is the lossy one here, which is the wrong way round and is why this is
`manual` rather than `review`.

### 6.3 `deriving template` forwarding to a field

`deriving template` is deleted (plan 98, owner decision Q9 on Industrial/voltaic#31,
2026-12-07). A class-constraint receiver replaces a template whose body is the same for
every type: `describe (s impl Display) = …` is one blanket impl. A template that reaches
a declaration's own fields — `Field0`, `Fields` or `FieldNames` — stamps a *different*
impl onto each type, which is substitution over the declaration's shape. Voltaic 2
declines that (`docs/DECLINED.md`, doc 87 §22.4) and names a future `macro` construct as
the venue.

Until then: write the impl out per type with receiver equations, as in
`fmt (m Meters) f = Display::fmt (&m.0) f`, or use a proc-macro crate.

### 6.4 Composition, `>>>` and `<<<`

Row 99 wave 3 deleted both operators (Industrial/voltaic#235). The replacement is a
lambda that applies both functions, and it is the same program — but not the same
*bytes*: Voltaic 1 lowered `f >>> g` to `|__vlt_1| g(f(__vlt_1))`, and a lambda you
write names its own binder, so its Rust says `|x| g(f(x))`. The binder cannot be
spelled `__vlt_1` either, because that prefix is reserved (`VLT0301`). No rewrite can
pass the byte-identity gate, so `voltaic migrate` refuses the file and names the line:

```
# Voltaic 1
loud = wrap >>> .to_uppercase

# Voltaic 2
loud = \s -> (wrap s).to_uppercase ()
```

A `>>>` that closes three nested generics, as in `Vec<Vec<Vec<i32>>>`, is not
composition and is not counted.

### 6.5 An `if` inside an expression, and a condition across lines

Row 99 wave 2 deleted `if` (Industrial/voltaic#274). A ladder stands at the start of a
statement or under a binding, so an `if` inside an argument, `f (if c …)`, has nowhere
to go. Bind it first:

```
# Voltaic 1
say (if n > 0
  "up"
else
  "down")

# Voltaic 2
shown =
  | n > 0 =
    "up"
  | _ =
    "down"
say shown
```

A condition whose brackets close on a later line is refused too, rather than guessed at:
join it onto one line, or bind the condition first.

### 6.6 A `case` with one arm

`case`/`of` became pattern rows (Industrial/voltaic#281), and two or more rows on one
scrutinee fold back into the same `match`. One row does not: it is an `if let` with no
`else`. The binding that says the same, `(P) = e` followed by the body, is a `let` where
Voltaic 1 wrote a one-arm `match`, so the Rust changes and the gate refuses it. Write the
binding — bracket `P` when it opens on a name and goes on, as in `(Tagged flag _) = e` —
and review it. A `case` whose arms are not two columns past it, an arm the migrator
cannot split into pattern and body, and a typed arm with a guard are refused the same way.

---

## 7. Compile times, and what to expect

Voltaic 2 solves where Voltaic 1 only transcribed. Three of the four stages are bounded
by construction — effect rows in at most 7 iterations per binding, modes in at most 2,
types linear in program size. The fourth, refinements, is the one with a policy.

**Refinements ship in Voltaic 2** (plan 97, `docs/95 - 97 - Refinements.md`). A
parameter may carry a predicate, `head (xs where len > 0) = xs[0]`, in which a bare member
name is the parameter's own (#554; the older `xs.len` still parses, and `voltaic fmt` and
`voltaic migrate` rewrite it), which every call site must establish at compile time and which leaves no trace in the generated Rust. The
stage needs **Z3** (`z3` on `PATH`, or `VOLTAIC_SOLVER`; `docs/COMPILER.md` §6 has the
pinned version). Its policy:

- the solver runs **only** where a refined function is called, so a crate with no
  refinements pays nothing and needs no Z3;
- every answered query is cached by its whole SMT-LIB2 script (`VOLTAIC_REFINE_CACHE`,
  else `~/.cache/voltaic/refine`), so a rebuild asks again only where something changed;
- a predicate outside the fragment is `VLT0801`, a query the solver cannot answer in
  time (or a missing solver) is **`VLT0802`, never a pass**, and a call that does not
  establish the predicate is `VLT0803`;
- `voltaic build --no-refine` skips the stage for a fast local loop.

*Corrected 2026-12-07 (#30): this section said refinements were not shipped and named the
flag `voltaic check --no-refine`. The flag landed on `voltaic build`.*

---

## 8. If something goes wrong

1. **`voltaic migrate --dry-run`** first, always. The report tells you the `manual`
   count before you change anything.
2. **Commit between the two passes.** The verbose intermediate is the reviewable state.
3. **A rejected file is untouched.** The migrator writes to a temporary path, checks
   byte-identity of the generated Rust, and only then moves it into place.
4. **The byte-identity gate is the proof.** If `voltaic migrate` accepted a file, the
   Rust it now generates is byte-for-byte what Voltaic 1 generated. A behaviour change
   after an accepted migration is a migrator bug — file it, with the file.
5. **It cannot see a deleted test.** A comparison between generated output and its
   source cannot detect something absent from both. **Count your tests before and
   after**, per crate. Voltaic's own plan 74 lost seven inline tests this way with every
   gate green, and `docs/101 - 103 - The Generation Migrator.md` §5.9 makes it a
   release criterion for exactly that reason.
