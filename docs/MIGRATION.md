# Migrating to Voltaic 4

The language is still Voltaic. What changed is its generation, in three steps, and this
guide covers all three. **Coming from 3.x, go to §3.12**: it is the Voltaic 3 → 4 guide,
with the upgrade commands in order and every rewrite `voltaic migrate` makes.

**Voltaic 1 → 2 (2.0.0)** is the first half of the surface contraction: new file
extensions, the nine control keywords `otherwise`, `until`, `when`, `guard`, `while`,
`if`, `case`, `of` and `for` deleted, signature lines optional, receiver patterns in
place of the `instance` header, and `>>>`/`<<<` deleted. §1 to §3.10 and §6.3 to §6.6
describe that step as 2.0.0 shipped it.

**Voltaic 2 → 3 (3.0.0)** is the second half (Industrial/voltaic#289) and the beautiful
surface (Industrial/voltaic#321): `|>` deleted, `export` to `pub`, `else`/`.must`/`~`
in place of `try`/`catch`/`??`, type arguments by juxtaposition, `{x}` interpolation,
`@` attributes, brace-free `data`, and `self` no longer a keyword. **§3.11 is that
guide**, one entry per change with its `voltaic migrate` transform. A program written
for 2.0.0 does not compile under 3.0.0 until it is migrated: each retired spelling is
`VLT0118`, and the diagnostic names its replacement.

**Voltaic 3 → 4 (4.0.0)** is the smaller, more English surface (Industrial/voltaic#503):
`and`/`or`/`not`, bare lambdas, `!` calls, macros called like functions, `=` to reassign,
dotted paths, propagation by default, inferred borrows, `mut`, `move`, `async` and `const`,
labelled records, and `newtype` and `errors` merged into `data`. **§3.12 is that guide.**
The 4.0 migrator reads 3.x only, so a 2.0 or 0.x tree goes through 3.1.0 first.

**Most of it is mechanical.** `voltaic migrate` does the mechanical part, refuses what
it cannot do, and proves its own work against the Rust the previous generation
generated. Some constructs have no mechanical answer: §6 lists them for the 1 → 2 step,
and §3.11 marks each one **manual** for 2 → 3.

- Normative: `docs/86 - Voltaic 2.md` (the language), `docs/87 - Voltaic 2 Surface
  Design.md` (the surface).
- Why: `docs/90 - 92 - The Charter Reversal.md`.
- The tool: `docs/101 - 103 - The Generation Migrator.md`.

---

## Which release you start from

**3.x `voltaic migrate` takes generation-1 (Voltaic 0.x) source and generation-2 (2.0)
source directly.** There is no first hop: one run reads the old code, respells it to 3.0,
and proves the result against the Rust the old release generated. What the tool needs
from you is the binary of **the release the code was written for**, passed as
`--original`, because no 3.x compiler can read the old spelling and so cannot say what
it meant.

Install the release your project used beside the current one, each under its own root:

```bash
cargo install voltaic-cli --version 0.3.0 --root ~/voltaic-0.3   # or the 0.x you used
cargo install voltaic-cli --version 2.0.0 --root ~/voltaic-2.0   # for a 2.0 tree
cargo install voltaic-cli --version 3.0.1 --root ~/voltaic-3     # the migrator itself
```

Then, from the project:

```bash
# a generation-1 (0.x) tree: pass the 0.x binary it was written for
~/voltaic-3/bin/voltaic migrate --dry-run --original ~/voltaic-0.3/bin/voltaic src/
~/voltaic-3/bin/voltaic migrate --original ~/voltaic-0.3/bin/voltaic src/
~/voltaic-3/bin/voltaic migrate --simplify src/

# a generation-2 (2.0) tree: pass 2.0.0; the 2 → 3 passes of §3.11 follow
~/voltaic-3/bin/voltaic migrate --original ~/voltaic-2.0/bin/voltaic src/
~/voltaic-3/bin/voltaic migrate --original ~/voltaic-2.0/bin/voltaic --interpolation src/
```

A generation-1 file has `if`, `for`, `case`/`of` and the other deleted keywords
respelled to 3.0 in the same run. The constructs that stay manual are listed in §6
(1 → 2, §6.3 to §6.6) and §3.11 with §6.7 (2 → 3); a file holding one is refused and
left untouched. `crates/voltaic-cli/tests/migrate/generation_one.vlt` is a small
generation-1 file the tests classify. If a 3.x tool printed hundreds of `VLT0118` and
`VLT0103` errors at your 0.x source, you ran the compiler rather than the migrator:
run `voltaic migrate` as above.

---

## 1. Run the migrator

```bash
voltaic migrate src/            # classify and rewrite
voltaic migrate --dry-run src/  # classify only, write nothing
voltaic migrate --simplify src/ # pass 2: delete the signature lines inference reproduces (§1.1)
voltaic migrate --headers src/  # remove the `instance` header (§1.2)
voltaic migrate --review r.md src/  # write a checklist of what a person still reads
voltaic migrate --strict src/   # demand byte-identical Rust, not Rust equal in spelling
voltaic migrate --json src/     # the classification and the report as one JSON document
voltaic migrate --original <binary> src/  # build the old Rust with an older voltaic (§3.11)
```

The 2 → 3 passes are `--interpolation`, `--propagate`, `--imports`, `--members`,
`--receivers` and `--it`, each described in §3.11. A rewrite flag selects one pass, so
run them one at a time.

A file already in Voltaic 3, and every literate `.vlt.md` page, then takes the 4.0
rewrites, each gated, with a page's prose left byte for byte as it was. §3.12 is that
guide: the commands in order, the dry-run report, and every rewrite.
`--only <rewrite>` runs one of them and `--until <rewrite>` the default pass up to it
([doc 142 §2.4](<142 - 142 - The Turn to Voltaic 4.md#24-one-run>)).

The respell transforms run in the default pass: `otherwise`, `guard`, `until`, `while`,
`if`, `case`/`of` and `for` each become the spelling 2.0.0 reads, listed under
"What ships today" below. Each deleted spelling is `VLT0118`, naming its replacement.

Every file is classified, and the class determines what happens:

| Class | What the migrator does |
|---|---|
| **auto** | rewrites it, and proves the rewrite by generating the Rust the previous generation generated: equal after whitespace, parentheses, braces, commas and import order, or byte-identical under `--strict` |
| **review** | rewrites it and names it in the report — the rewrite is correct, but you want to read it |
| **manual** | **refuses**, naming the construct and the line. §6. |

A `manual` file is left untouched. A half-migrated file that compiles is worse than one
that was skipped, which is why the tool refuses rather than guesses.

**What ships today, and what does not** (Industrial/voltaic#35, doc 86 §8.8). The
command, its three classes, `--dry-run`, the `.sdx` → `.vlt` rename and the gate are
built. The rewrites it carries are the `|>` collapse (§3.11) and the six wave-2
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
condition spans lines and a one-arm `case` are `manual` (§6.5, §6.6). The 2 → 3
transforms are listed in §3.11. A file the compiler can no longer read, and the default
pass cannot respell, is refused with the parser's diagnostic. A file holding a
deleted spelling can only be gated against the Rust recorded beside it (`.xrs` or
`.vrs`) or the Rust `--original <binary>` builds, because no current compiler reads it;
with neither it is refused. `--simplify` is pass 2
(§1.1). `--review <file>` writes a checklist, one `- [ ]` line per construct a person
still has to read, so a `review` file's read can be recorded rather than remembered.

The classes are counted from the code: string literals are blanked first, so a
construct a string only names is not a finding. A nested optional written as an
explicit type is `review`, not `manual` — pass 1 keeps the type exactly as written,
so nothing flattens — and the note is there so pass 2 leaves it alone.

The gate has three parts. The rewrite must be a formatter fixpoint. Its generated Rust
must equal the original's (after whitespace, parentheses, braces, commas and import
order by default, byte for byte under `--strict`), which comes from the compiler when it
can read the original and otherwise from the `.xrs` or `.vrs` beside it or from
`--original`. And its inferred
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
and a `pub` on the line moves to the first equation. A signature holding a nested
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
- comments and `pub` stay with each member.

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
Anything 2.0.0 does **not** change is marked *unchanged*. Much of what is *unchanged*
here changes in 3.0.0, and §3.11 has all of it.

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

### 3.11 Voltaic 2 → 3 (#289, #321)

Voltaic 3.0.0 is the second half of the surface contraction (`docs/97 - 99 - The Surface
Contraction.md`, Industrial/voltaic#289) and the beautiful surface the owner ruled on
2026-12-09 (Industrial/voltaic#321). Every retired spelling is refused as `VLT0118`, and
the diagnostic's help names the replacement. This section gives, for each change, the
2.0 spelling, the 3.0 spelling and the `voltaic migrate` pass that rewrites it, or
**manual** and why.

Each example below is a fixture under `crates/voltaic-cli/tests/migrate/`: `<name>.vlt`
is the input, `<name>.migrated.vlt` is what the pass must write, byte for byte, and
`crates/voltaic-cli/tests/migrate.rs` runs the binary over every pair.
`crates/voltaic-cli/tests/migration_guide.rs` holds this section to those files.

#### Running it on a 2.0 tree

```bash
voltaic migrate --dry-run src/                       # classify, write nothing
voltaic migrate --original ~/bin/voltaic-2.0.0 --interpolation src/  # strings, in files that need nothing else
voltaic migrate --original ~/bin/voltaic-2.0.0 src/  # the default pass: every respell
voltaic migrate --propagate src/                     # optional: implicit propagation
voltaic migrate --imports src/                       # optional: delete proven imports
voltaic migrate --members src/                       # optional: members under their type
voltaic migrate --simplify src/                      # optional: delete inferred signatures
voltaic fmt src/                                     # the 3.0 canonical form
```

Four things to know before the first run:

- **Keep your 2.0.0 binary.** The 3.0 compiler cannot read a file that holds a retired
  spelling, so the gate compares the migrated file's Rust with what the old compiler
  generated. It takes that from the `.vrs` beside the file, when a 2.0 `voltaic build`
  left one there, and otherwise from `--original <binary>`, which runs that binary's
  `build` on a copy of the file. With neither, the file is refused and untouched.
- **One pass per run.** A rewrite flag selects its pass and nothing else, so
  `--propagate --imports` runs one of the two. Run them one at a time and commit
  between them. Every flagged pass but `--interpolation` reads 3.0 source, so the
  default pass goes before them.
- **Strings first, once.** `voltaic migrate --interpolation` (below) rewrites the
  strings of a file that needs nothing else. A file that also holds another retired
  spelling it reports as *left for the default pass* and does not touch, because its
  result would still not parse. The default pass then takes that file whole: it tries
  the file as written, and when the gate refuses that, with its strings read by the
  2.0 rules, and writes whichever the old Rust proves (`mixed_hole.vlt`,
  `mixed_brace.vlt`, `mixed_literal.vlt`). `--interpolation` is gated like the
  default pass, against the `.vrs` beside the file or an `--original` build, and
  refuses a file that has neither. So running it over a tree that is already 3.0,
  where it would double the braces, is refused and writes nothing.
- **A `do` block is no reason to refuse a file** (§6.1). `do` is unchanged in 3.0, and
  the retired spellings beside one are respelled like any others (`do_block.vlt`).

The gate accepts generated Rust that is equal after whitespace, parentheses, braces,
commas and import order, and says so in a note; `--strict` demands byte identity. That
allowance stops at a string literal: inside one, every character is compared, so a
literal `{` that became a hole is a difference and not a spelling.

It also forgives a closure's `move`: `move |x|` and `|x|` compare equal. 3.0 leaves
the keyword off the outermost closure of a comprehension where 2.0 wrote it, and rustc
checks the capture either way, so a closure that needed the `move` fails to compile
instead of running differently. `--strict` does not forgive it.

#### The table

| Change | Voltaic 2.0 | Voltaic 3.0 | Rewritten by |
|---|---|---|---|
| wave 3 | `x \|> .f`, receiver-last `.f x` | `x.f ()`; a chain continues on the next line with a leading `.name` | default pass (`pipeline.vlt`, `multi_pipe.vlt`, `ladder_pipe.vlt`) |
| wave 4, #320 | 41 keywords | 38: `try` and `self` are no longer keywords, and `export` became `pub` | nothing to rewrite |
| wave 6 | `export`, `export(crate)`, `export(super)`, `export(in path)` | `pub`, `pub(crate)`, `pub(super)`, `pub(in path)` | default pass (`export_pub.vlt`) |
| wave 6 | an `import` the resolver can prove | may be deleted; an ambiguous bare name is `VLT0501` | `--imports` (`imports.vlt`); `import` itself stays |
| wave 7 | `e catch v`, `e ?? v` | `(e else v)` | default pass (`retired_else.vlt`), and **manual** against a 2.0 build, whose Rust differs (§6.7) |
| wave 7 | `f x = try` over a body | the body, without `try` | default pass (`retired_try.vlt`), and **manual** against a 2.0 build (§6.7); a `try` bound to a name is **manual** |
| wave 7 | a hand-written `?` on every fallible call | implicit under `@!voltaic::propagate`; `~e` keeps the `Result` as a value | `--propagate` (`propagate.vlt`, `propagate_chain.vlt`); opt-in, `?` stays legal |
| wave 7 | `.unwrap ()` | `.must` is a new spelling; `.unwrap ()` still compiles | none: additive |
| wave 8 | `&x` at a call | unchanged for a signed callee; inferred only for an unsigned, private, free function | none: nothing is refused |
| wave 9 | a ladder of `\| x is A =` rows, `: T` ascriptions | or-patterns (`13 or 14`), `n as u8`, `ref` and `ref mut` are new | none: additive |
| #313 | `Vec<i32>`, `Result<i32, String>`, `Option<Vec<u32>>` | `Vec i32`, `Result i32 String`, `Option (Vec u32)` | default pass (`type_arguments.vlt`, `assoc_generic.vlt`); a lowercase head is respelled in a signature and **manual** anywhere else |
| #314 | `[n \| n in xs] : Vec i32`, a set or map built by hand | `[…]` defaults to `Vec`, `{c \| c in xs}` is a `BTreeSet`, `{k: v \| k in xs}` a `BTreeMap` | none: additive, and an ascription is never removed |
| #315 | `"#{x}"`, `"#{x:.2}"`, a literal `{` or `}`, `\#{` | `"{x}"`, `"{x \| .2}"`, `{{` and `}}`, `#{{` | `--interpolation` (`interpolation.vlt`); beside another retired spelling, the default pass (`mixed_hole.vlt`, `mixed_brace.vlt`, `mixed_literal.vlt`) |
| #315 | `println! \-> "…"` | `print "…"` is a new spelling; `println! \->` still compiles | none: additive |
| #316 | `(\x -> x + 1)`, `(\c -> c.is_ascii_digit ())` | `(_ + 1)` and `(.is_ascii_digit)` are new spellings | none: additive, with one change of meaning (below) |
| #317 | `x := x + v` | `x += v`, and `-= *= /= %= ^= &= \|= <<= >>=`; `:=` stays for plain reassignment | default pass and `voltaic fmt` (`compound.vlt`) |
| #318 | `#[derive(Debug)]`, `#[doc = "x"]`, `#![allow(x)]` | `@derive Debug`, `@doc "x"`, `@!allow x` | default pass (`attributes.vlt`) |
| #319 | `data P { x : f64, y : f64 }`, `deriving (Debug, Clone)` | `data P` over one `name type` field per line, `@derive Debug Clone` above it | default pass (`data_old.vlt`) |
| #320 | `area : &self -> f64`, `area (self Square) = self.side`, `"{self.x}"` | `area : &Self -> f64`, `area (it Square) = it.side`, `"{it.x}"` | default pass (`retired_self.vlt`) |
| #320 | a receiver equation beside its type | a member under its type, reading fields by name | `--members` (`members.vlt`), `--receivers` (`receivers.vlt`); optional |
| #321 11c | `head (xs where xs.len > 0)` | `head (xs where len > 0)`; the old spelling still parses | `voltaic fmt` |

#### Wave 3: `|>` deleted, multi-line `.` chains

`|>` is `VLT0118`, and a method call is written receiver-first. The default pass joins a
chain upward, parenthesises it and gives an argument-less stage its `()`.

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/multi_pipe.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/multi_pipe.migrated.vlt}}
```

#### Wave 4: 38 keywords, not eleven

Voltaic 2.0.0 had 41. `try` left the list, `self` left it with #320, and `export`
became `pub`, which is a respell and not a cull. The lexer's keyword test asserts the
count. Doc 97's cut to eleven construct-spelling keywords is **declined**
(`docs/DECLINED.md`): `import`, `module`, `class`, `data`, `type`, `test` and the rest
each hold a position a name could not. Nothing to migrate beyond the three spellings
above, each of which has its own row.

#### Wave 6: `pub`, and imports the resolver proves

`export` is `VLT0118`. The default pass respells every visibility form:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/export_pub.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/export_pub.migrated.vlt}}
```

`voltaic migrate --imports` then deletes each `import` the resolver proves redundant,
and leaves one whose name is spelled only inside a `rust` block or a macro argument. A
bare name that is ambiguous across the crate, its dependencies and `std` is `VLT0501`.

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/imports.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/imports.migrated.vlt}}
```

**Manual, by decision:** `import` and `module` themselves are kept, so `--imports` is
optional and an import line you want to keep visible may stay.

#### Wave 7: `else`, `.must` and `~` replace `try`, `catch` and `??`

`catch` and `??` are `VLT0118`. The default pass respells both to `else`:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/retired_else.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/retired_else.migrated.vlt}}
```

`try` over an indented body is `VLT0118`. Where the `try` is a function's whole body,
`?` returning from the block and `?` returning from the function are the same return, so
the default pass deletes the keyword:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/retired_try.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/retired_try.migrated.vlt}}
```

**Against the Rust a 2.0 build generated, all three are manual.** 3.0 lowers `else`
to the `unwrap_or` family where 2.0 wrote a `match`, and a function without its `try`
has no closure, so the respelled file cannot generate the Rust the original did and the
gate refuses it. The refusal says `manual` and names the construct; §6.7 is what to do.
The two fixtures above record the Rust of their migrated form, which is why they pass.

**Manual:** a `try` bound to a name, `held = try` over a body. Its `?` returned from the
block and not from the function, so no respelling in place keeps the meaning. Write the
body as a helper function that returns the `Option` or `Result`, and call it.

**Manual:** `else` needs the type of the value on its left. On a method call Lattice
has no signature for, `xs.first ().copied () else 0` is `VLT0704`. Call a function with
a written or inferred result type on the left instead, bind the value with its type
first (`held : Option u32 = xs.first ().copied ()`, then `held else 0`), or write
`.unwrap_or 0`.

`voltaic migrate --propagate` is optional. It adds `@!voltaic::propagate` to a file,
removes each `?` the compiler now supplies and writes `~` where a `Result` or `Option`
is kept as a value:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/propagate.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/propagate.migrated.vlt}}
```

`?` stays legal with or without the attribute, and `<-` stays the bind of `do`. `.must`
is new and `.unwrap ()` still compiles; `examples/else_must.vlt.md` runs all four spellings.

#### Wave 8: inferred borrows

Nothing is refused, so there is nothing to migrate. Lattice supplies a borrow only for an
unsigned, private, free function; an argument to a signed function or a method that
takes `&T` still needs its `&` written, and `&` in a type stays (`docs/DECLINED.md`).
**Manual, and optional:** deleting a `&` that inference now supplies is a reading job,
because it depends on the callee having no signature.

#### Wave 9: or-patterns, `as`, `ref`

Or-patterns (`| age is 13 or 14 =`), `n as u8` casts, `&raw const` borrows and `ref` /
`ref mut` binders are new spellings that no 2.0 program needs. Nothing is deleted, so
there is no transform. `examples/or_pattern.vlt.md`, `examples/cast.vlt.md` and
`examples/raw_borrow.vlt.md` run them.

#### Type arguments by juxtaposition (#313)

`<…>` around type arguments is `VLT0118` wherever a juxtaposed spelling exists. The
default pass respells an upper-case head, and parenthesises a nested application:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/assoc_generic.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/assoc_generic.migrated.vlt}}
```

Angle brackets stay where nothing else can say what they say: a lifetime argument
(`Parser<'a>`, `for<'a>`), a const argument (`Foo<3>`), an associated-type binding
(`impl Iterator<Item = X>`), a `given <…>` signature and, as above, a generic
associated type declared in a class. The text inside `given <…>` is Rust's own and is
never respelled. A lower-case head is respelled in a signature (`pure : a -> m<a>`
becomes `pure : a -> m a`), and an application that is itself an argument takes
parentheses (`nickname Option<String>` becomes `nickname (Option String)`).
**Manual:** type arguments on a lower-case head outside a signature, which the pass
does not touch; the `VLT0118` names the line.

#### Brackets choose the comprehension's container (#314)

Additive. `{c | c in xs}` collects into a `BTreeSet`, `{k: v | k in xs}` into a
`BTreeMap`, and a `[n | n in xs]` bound to a name with no ascription collects into a
`Vec` where 2.0 left rustc to ask for an annotation. An ascription still overrides the
default. **No transform, on purpose:** `: Vec i32` also fixes the element type, so
removing it can change the program, and `voltaic migrate` leaves every ascription as
written. `crates/voltaic-cli/tests/run/comprehension_containers.vlt.md` runs the forms.

#### Interpolation is `{x}`, and `print` (#315)

A hole is `{expr}` in every string literal. Its format spec follows ` | `, a literal
brace is doubled, and a lone `}` stays literal. The new lexer cannot undo the old one,
so `voltaic migrate --interpolation` carries its own copy of the old rules:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/interpolation.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/interpolation.migrated.vlt}}
```

Comments, raw strings, verbatim macro bodies (`format!("{}", n)`) and an unterminated
string are left exactly as written. **It is for 2.0 strings:** `{x}` read under the old
rules is a literal and would be doubled, which changes the Rust, so the gate refuses a
file whose strings are already 3.0 (`crates/voltaic-cli/tests/migrate/v2/gate/twice.vlt`). A
file whose result parses only once the default pass has respelled the rest of it is
left untouched for that pass, which reads its strings by the same old rules and proves
the result against the old Rust:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/mixed_brace.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/mixed_brace.migrated.vlt}}
```

A file whose result parses under neither is refused and untouched.

`print "…"` is a plain function over a string literal and lowers to `println!`.
`println! \-> "…"` still compiles and nothing rewrites it.
`crates/voltaic-cli/tests/run/print_function.vlt.md` runs it.

#### `.f` and `_` (#316)

Additive. `(_ + 1)` and `(10 - _)` are new spellings of the right and left sections, and
`(.f)` is a call when `f` is a declared method or one in the standard method table.
**The one change of meaning:** `(.len)` over a record with a *field* named `len` used
to select the field and is now the method call `r.len ()`. Write the lambda,
`(\r -> r.len)`, where the field is meant.

#### Compound assignment (#317)

`=` binds a new name and `:=` mutates an existing `mut`. `:=` stays for a plain
reassignment, and the read-modify-write becomes a compound operator. The default pass
and `voltaic fmt` both rewrite it, where the place is the same pure place on both sides
(a name, a field chain, an index by a name or a number) and the place is the left
operand:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/compound.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/compound.migrated.vlt}}
```

The generated Rust changes from `x = x + v;` to `x += v;`, and the gate accepts exactly
that difference, against the original and against a recorded 2.0 build alike.
`x := x + v` is not refused, so this one is a formatting change.

`voltaic fmt` has one more rewrite that changes the Rust: a guard ladder of pattern rows
on one parameter becomes equations, so an `if let` chain becomes a `match`. The default
pass does not make it. It writes the ladder as it found it, and the last step of the
run, `voltaic fmt src/`, is where that change happens and where you review it.

#### Attributes are `@` (#318)

`#[…]` and `#![…]` are `VLT0118`. `@name` takes its arguments by juxtaposition, `@!` is
the inner form, and a glued parenthesis (`@cfg(test)`) reaches Rust as written. `#`
inside a string or a `rust """` block is untouched. The default pass respells every
attribute line; this fixture also holds a braced `data`, which the same pass respells:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/attributes.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/attributes.migrated.vlt}}
```

#### `data` has no braces, and `deriving` is gone (#319)

A braced `data` declaration and a `deriving` clause are `VLT0118`. Fields sit one per
line as `name type`, and the derive list is `@derive` on the line above. Record
literals and record patterns keep their braces.

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/data_old.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/data_old.migrated.vlt}}
```

#### `self` is no longer a keyword (#320)

The receiver is implicit. `self` is `VLT0118` everywhere but an `import`
(`import std::fmt::{self, Write}`) and a `self::` path. The default pass respells it:
a signature writes the receiver as its type (`Self`, `&Self`, `&mut Self`, `mut Self`),
and an equation, a body and a string hole name it `it`. The word in a comment or in a
string's text stays.

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/retired_self.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/retired_self.migrated.vlt}}
```

That is all 3.0 requires. Two optional passes then reach the spelling the book teaches.
`voltaic migrate --members` moves each receiver equation under its type, where a field
is in scope by its name:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/members.migrated.vlt}}
```

`voltaic migrate --receivers` drops a borrowed receiver from a member's signature
(`current : &Self -> u32` becomes `current : u32`) and turns a member that takes its
receiver by value, or not first, back into a receiver equation
(`crates/voltaic-cli/tests/migrate/receivers.migrated.vlt`). `--it` is the `self` to
`it` respelling alone, which the default pass already includes.

**Manual:** an equation whose body already binds `it` (a loop cursor, a lambda
parameter) is refused by name, because `it` would name two things. Rename the local, or
name the receiver: `looped (c Counter) = …`. A member whose receiver mode Lattice
infers differently from the written one is refused by `--receivers` the same way, and
keeps its signature.

#### The implied subject of a refinement (#321 row 11c, #554)

Inside a parameter's `where`, a bare lower-case name is a member of that parameter:
`head (xs where len > 0)`. The 2.0 spelling `xs.len` still parses, and `voltaic fmt`
prints the implied form, so formatting is the migration.

#### What else 3.0.0 changes

None of these is a surface respelling, and none has a transform.

| Change | What to do |
|---|---|
| **`.sdx` is no longer read** (#35). `build`, `check` and `fmt` refuse the file and directory walks skip it | `voltaic migrate <file>.sdx` still reads it, renames it to `.vlt` and migrates it (§2) |
| **`voltaic lean` is removed**, with the `voltaic-lean` crate and its documentation (#500) | delete the command from scripts and CI. There is no replacement: a proof that the author must write by hand is declined (`docs/DECLINED.md`) |
| **Refinements are experimental** (#500). Refined parameters, refined `data`, contracts and ranged integers work as they did, and a refinement is erased, so no generated Rust depends on a proof | nothing to rewrite. Treat a proof as a check that may still change, not as a guarantee (§7) |
| **A refinement proof accounts for integer overflow** (#612). `\| i + 1 < xs.len () = get xs i` no longer proves `i < xs.len`, because `i + 1` may wrap; the call is `VLT0803`, naming the arithmetic | add the guard that rules the overflow out: `\| i < xs.len () && i + 1 < xs.len () =` |
| **`x is P` is a `bool`** wherever a `bool` may stand (#595) | additive. Outside a ladder condition the pattern may not bind a name (`VLT0140`): make the test a ladder row |
| **Adjacent guard rows are one ladder** (#621). This was already the behaviour; it is now documented | two independent tests need a blank line or a statement between them |
| **A bare mention of an imported function that takes no arguments is its call** (#20 Q2), as it already was for one declared in the same file | a call written `modules ()` is unchanged. Where the function itself was meant as a value, pass a lambda that calls it |
| **An arrow nested inside a type is `VLT0136`** (#305): `Vec (u8 -> u8)`, `(u8 -> u8) -> u8` | these reached rustc as invalid Rust before. Write Rust's own spelling, `Box (dyn Fn(u8) -> u8)` |
| **`voltaic fmt` prints a different canonical form**: parallel lines aligned (#311), blank lines between items decided (#130), `$` before the last of several arguments (#122) | run `voltaic fmt` after the migration, and commit that diff on its own |

#### Kept by decision

| Kept | Why |
|---|---|
| `?` | the spelling for a call whose fallibility the finder cannot see; propagation is opt-in per file |
| `<-` and `do` | the bind of do-notation; no other spelling reads as sequencing (§6.1) |
| `import`, `module` | the resolver makes an import optional, and a visible dependency line is cheaper than a hidden one |
| `&` | the call-site borrow for a signed callee; inference cannot see a callee it has no signature for |
| `:=` | plain reassignment of a `mut`; only the read-modify-write moved to `op=` |
| `println! \->` | `print` is the short form, and every other macro keeps the `!` spelling |
| `f x` | call-site parentheses, `f(x, y)`, were declined by the owner (#321 row 12) |
| 38 keywords | each remaining keyword names a construct no position or name could carry |

### 3.12 Voltaic 3 → 4

Voltaic 4 (Industrial/voltaic#503) makes the surface smaller and more English: `and`, `or`
and `not` for `&&`, `||` and `!`; lambdas without the backslash; `!` on every call that takes
no arguments; macros called like functions; plain `=` for reassignment, with `:=` gone;
`.` as the only path separator; errors that propagate with no `?`; borrows, `mut`, `move`,
`async` and `const` inferred instead of written; records built with labels; `newtype` and
`errors` merged into `data`; and `instance`, `given`, `continue`, `with`, `union`, `extern`,
`static` and `unsafe` retired from the keyword list. The generated Rust is the same Rust:
every rewrite below except `continue` and `return` is proven against it.

**Status, 2026-12-31.** This section is written for the 4.0.0 release and is checked again
when that release is cut (`docs/138 - Voltaic 4 Plan of Plans.md` §8, step 5, runs every
command here verbatim from the installed binary). Batch 10 has closed the additive window
for most of the surface: the compiler refuses each spelling in the first table below with
`VLT0118`, and its help names the 4.0 replacement. `voltaic migrate` skips that check, so
the 4.0 migrator still reads every 3.x spelling. Some 3.x spellings still build, because
the migrator cannot yet rewrite every case alone; each is in the second table with the
ticket that retires it, and each entry below says so where it applies.

| Refused with `VLT0118` | 4.0 spelling | Entry |
|---|---|---|
| `name! \-> a \-> b` | `name a b` | #510 |
| `x.f ()`, `String.new ()`, `(g) ()`: `()` as an empty argument list after a method, a path or a bracketed callee | `x.f!`, `String.new!`, `(g)!` | #509 |
| `&&`, `\|\|`, prefix `!` | `and`, `or`, `not` | #506 |
| `\x -> e` | `x -> e` | #507 |
| `x := v` | `x = v` | #511 |
| `a::b` outside a `rust` block or a macro's verbatim body | `a.b` | #512 |
| a written `move` on a closure | nothing: it is inferred | #519 |
| `newtype`, `errors` | `data` | #522 |
| `fn(a) -> b`, `impl Fn(a) -> b`, `dyn Fn(a) -> b` | `fn (a -> b)`, `(a -> b)`, `dyn (a -> b)` | #525 |
| `union`, `static`, `unsafe`, an `extern` block | a `rust` block | #524 |
| `with`, `continue` | `do h` or a lambda; a row with the rest beneath it | #526 |
| `@!voltaic::propagate`, and a written `?` the compiler supplies itself (both errors after analysis) | nothing: propagation is the default | #513 |
| `f ()` with no arguments, a bare name's included | `f!` | #509 |
| `.must` | `.must!` | #509 |
| `a.len!=0`, a `!=` glued to a name (`VLT0173`) | `a.len != 0` | #509 |

| Still builds after batch 10 | 4.0 spelling | Retired by |
|---|---|---|
| a record built with braces, `Point { x = 1 }` | `Point x: 1` | #515 |
| `instance` | a class block under the type, or the top-level block with no keyword | #523, #527 |
| `given <…>` | a clause, `Into String t => t -> String` | #523 |
| `return` | the function's result | #526 |
| a written `mut` on a binding | nothing: it is inferred | #518 |
| a written `const` | nothing: it is inferred | #521 |
| `async` on a signature, an `async` block | nothing, or `@async` | #520 |

A bare `name!` reads as the call `name()` unless the compiler knows `name` is a macro, so a
function from a `rust` block or a dependency it cannot see is written `name!` too, and the
bare `f ()` is refused with the rest. The version in the tree is still 3.1.0 until the
release. Propagation is the default (#513).

#### Starting from 3.x, 2.0 or 0.x

**The 4.0 migrator reads Voltaic 3 (3.0.x or 3.1.x) and nothing older** (ruling Q5, doc 142
§0). Code written for 2.0.0, or for a 0.x release, is migrated to 3 first with the 3.1.0
migrator, exactly as §3.11 and *Which release you start from* at the top of this guide say,
and then to 4 as below.

```bash
# a 2.0 tree: first to 3, with 3.1.0 and the 2.0.0 binary the code was written for
cargo install voltaic-cli --version 2.0.0 --root ~/voltaic-2.0
cargo install voltaic-cli --version 3.1.0 --root ~/voltaic-3.1
~/voltaic-3.1/bin/voltaic migrate --original ~/voltaic-2.0/bin/voltaic --interpolation src/
~/voltaic-3.1/bin/voltaic migrate --original ~/voltaic-2.0/bin/voltaic src/
# commit, check the tree builds and its tests pass under 3.1.0, then continue below
```

A 0.x tree takes the same route with its own 0.x binary in place of 2.0.0.

#### The upgrade, command by command

Install the previous compiler and the new one side by side, each under its own root, and
confirm each answers with its version:

```bash
cargo install voltaic-cli --version 3.1.0 --root ~/voltaic-3.1
cargo install voltaic-cli --version 4.0.0 --root ~/voltaic-4.0
~/voltaic-3.1/bin/voltaic --version    # voltaic 3.1.0
~/voltaic-4.0/bin/voltaic --version    # voltaic 4.0.0
```

Then, from the project, on a clean and committed tree:

```bash
# 0. the baseline: it builds and its tests pass under 3.1.0; record the test count
cargo test

# 1. the pre-pass: every plain .vlt in 3.1.0's canonical form (a .vlt.md page needs none)
find src -name '*.vlt' -exec ~/voltaic-3.1/bin/voltaic fmt {} +
git commit -am 'voltaic fmt under 3.1.0'

# 2. the dry run: what is mechanical and what is not, writing nothing
~/voltaic-4.0/bin/voltaic migrate --dry-run --original ~/voltaic-3.1/bin/voltaic src/
~/voltaic-4.0/bin/voltaic migrate --dry-run --json --original ~/voltaic-3.1/bin/voltaic src/ > migrate4.json

# 3. the default pass: every registered rewrite, in order, each gated
~/voltaic-4.0/bin/voltaic migrate --original ~/voltaic-3.1/bin/voltaic src/
git commit -am 'voltaic migrate to 4.0'

# 4. the manual sites the report named, by hand; then run step 3 again until it refuses nothing

# 5. the two rewrites outside the default pass, held to your tests rather than to identity,
#    each its own commit: `continue` first, then `return`, which reads the rows it wrote
~/voltaic-4.0/bin/voltaic migrate --only continue src/
cargo test                       # the same count and result as step 0
git commit -am 'voltaic migrate: continue'
~/voltaic-4.0/bin/voltaic migrate --only return src/
cargo test                       # the same count and result as step 0
git commit -am 'voltaic migrate: return'

# 6. the 4.0 canonical form and the build dependencies
find src \( -name '*.vlt' -o -name '*.vlt.md' \) -exec ~/voltaic-4.0/bin/voltaic fmt {} +
#    in Cargo.toml: voltaic-driver = "=4.0.0" and voltaic-diag = "=4.0.0" under [build-dependencies]
cargo test
```

What each step is for, and what to know before running it:

- **`--original` is the release the source was written for.** For a 3.x file the 4.0
  migrator reads the source itself and generates both sides of the gate in process, so the
  3.1.0 binary is consulted only when a file still holds a spelling older than 3.0, which
  the 3.0 respelling step then needs the old compiler to judge. Passing it costs nothing,
  and it is how the release gate runs the migration (doc 138 §8, step 4).
- **The pre-pass matters for plain `.vlt` files.** The default pass first puts a plain file
  in the 3.0 canonical form, and a run that does only that writes the file and stops there:
  the file is counted as written with no `4.0 rewrites:` line under it. Formatting under
  3.1.0 first makes the dry run show the 4.0 rewrites of every file. If you skipped it,
  running step 3 a second time does the rest. A literate `.vlt.md` page goes straight to
  the 4.0 rewrites, which change only its code blocks: a rewrite that would touch a prose
  line is refused, and the page's prose is compared byte for byte before the write.
- **One run applies every rewrite, in order** (ruling Q28). Per file the rewrites run in
  memory, each gated against the text before it, and at the first refusal the file is
  written with **the prefix that passed**. Every prefix is itself a gated program, so a
  half-migrated file is a correct 3.x/4.0 file, never a broken one. The order is in
  `crates/voltaic-driver/vlt/migrate4.vlt.md` (`DEFAULT_PASS`): `shadow_rename`, `reassign`,
  `macro_call`, `words`, `lambda`, `bang_call`, `unit_tail`, `operator`, `synonym`, `over`,
  `dotted`, `record`, `newtype`, `arrow_type`, `headers`, `given`, `hatch`, `with`,
  `propagate`, `propagate_default`, `borrow`, `mut`, `move`, `async`, `const`. A 2.0 or 0.x
  file the 3.0 pass rewrites gets them in the same run, over the text that pass wrote.
- **A rerun resumes.** Each file migrated gets a ledger beside it, `<file>.migrate4`, listing
  the rewrites that have run on it, so a later run never applies a rewrite before one that
  precedes it in the order. Delete the ledgers once the migration is committed and complete.
- **`--only <rewrite>` runs one rewrite and `--until <rewrite>` the default pass up to and
  including it**, for reviewing one change at a time. `continue` and `return` are
  reached only by `--only`.
- **`--crates <a,b>` names crates to read as dependencies** when a file's `Cargo.toml` is
  not above it, so `dotted` can tell a crate's path from a module's (#799). A file that
  does not build alone, whose own diagnostics are the same before and after, is respelled
  and reported as review rather than refused.
- **The `continue` and `return` rewrites change the Rust** (`let … else { continue }`
  becomes `if let`, and `let … else { return v; }` a `match`), so no identity gate can
  prove them. They require only that each file still builds; your test suite is the proof,
  which is why step 5 runs each on its own and counts the tests. Each writes the sites it
  has a shape for and lists every other one as `manual:` with its line, for a hand edit.
- **Count your tests before and after.** A comparison of generated output against its
  source cannot see something absent from both (§8, item 5).

#### The dry-run report

`voltaic migrate --dry-run` prints one block per file and a summary, and writes nothing:

```text
src/geometry.vlt: auto
  4.0 rewrites: macro_call, lambda, bang_call, unit_tail, dotted, arrow_type, propagate, move
src/app.vlt.md: page
  4.0 rewrites: macro_call, unit_tail, propagate
src/record.vlt: auto
  4.0 rewrites: macro_call, unit_tail
  refused: the 4.0 rewrite `record` refused at line 28: manual: `p { x = 99 }` updates a value whose type the source does not name; write `Point x: 99 ...p`, or `r = p` and then `r.x = 99`; the rewrites before it were kept
src/scope.vlt.md: page
  refused: the 4.0 rewrite `reassign` refused at line 185: manual: this `:=` assigns a name bound at the same depth, where `=` binds a new one (#511): move the assignment into the block that follows it, or rebind the name and let `mut` be inferred; the rewrites before it were kept
2 files: 2 auto, 0 review, 0 manual
dry run: nothing was written
```

How to read it:

| Line | Means |
|---|---|
| `<path>: auto` / `review` / `manual` | a plain `.vlt`, classified by the 3.0 classifier (§1). For a 3.x file this is almost always `auto`; a `review` finding under it (`<path>:<line>: review: <construct>`) is a note from that classifier, not from a 4.0 rewrite |
| `<path>: page` | a literate `.vlt.md`; pages are not classified, so they are not in the summary's counts |
| `4.0 rewrites: …` | the rewrites that changed the file, in the order they ran, each one proven. A file with this line and no `refused:` line is **entirely mechanical** |
| `refused: the 4.0 rewrite `X` refused at line N: …` | **manual work**: the rewrite `X` could not prove its change at line `N`, and the reason says what to write instead. The rewrites before `X` are kept; those after it **were not tried**, so a file can hold more manual sites than its one `refused:` line shows |
| no rewrite line and no `refused:` line | already 4.0, or nothing in it changes |
| `N files: A auto, R review, M manual` | the plain `.vlt` files and their 3.0 classes, not the 4.0 work |
| `dry run: nothing was written` | the run wrote neither files nor ledgers |

So the measure of how much of a port is mechanical is **the files with a `refused:` line
against the files with a `4.0 rewrites:` line**, and not the `auto` count. `--json` gives
the same report as data: `"refused"` at the top level counts every file the 4.0 pass stopped
on, pages included, and each entry of `"files"` carries `"path"`, `"rewrites"` (the list that
ran) and, when it stopped, `"refused"` (the reason). With `--json` a dry run that would refuse
anything exits 1. Without `--dry-run` the summary's last line is
`<W> written, <F> refused and left untouched`, in which a refused file that was written with
its passing prefix is counted under *refused*.

Over the 104 example sources of the tree at `49354530` (still in 3.x spelling), the dry
run found 90 entirely mechanical, 13 stopping at a rewrite (`headers` 4, `newtype` 2,
`record` 2, `lambda` 2, `reassign`, `propagate` and `dotted` 1 each) and 1 with nothing to
change; `docs/144 - Voltaic 4 Measurements.md` §1.4 records the run.

#### What is refused, and why

A rewrite refuses rather than guesses: a change it cannot prove leaves the code as it was
and names the line. Every refusal below is one of four kinds, and each subsection that
follows lists its own with the 4.0 spelling to write by hand.

| Kind | Example | Why the migrator cannot do it |
|---|---|---|
| **The meaning would change** | `x := v` with `x` bound at the same depth (#511); a binding named `not` (#506) | in 4.0 the same text means something else (a new binding, an operator), so no spelling is byte-identical |
| **The source does not say** | `p { x = 99 }` with `p`'s type unnamed (#515); a call whose type Lattice cannot see, used as a payload (#513); a `move` or `mut` a callee Voltaic cannot see needs (#518, #519) | the 4.0 spelling needs a fact the file does not state: a type name, a signature |
| **Not mechanical** | `continue` nested in an arm or labelled (#526); an instance for a type another file declares (#523); a constructor renamed by `newtype` (#522) | the program has to be restructured, not respelled |
| **Not yet in this release** | Rust's newline-less `print!` (#510) | the 4.0 spelling exists and the rewrite does not; the 3.x spelling is listed with the release that refuses it |

A refusal leaves a file that builds. Fix the site by hand, as the reason says, and run the
default pass again: the ledger resumes at the rewrite that refused.

#### The rewrites

Each subsection gives the 3.x spelling, the 4.0 spelling and the rewrite that respells it,
named `migrate4/<name>` after its page under `crates/voltaic-driver/vlt/migrate4/`, or **manual** and why. Each example is a fixture under
`crates/voltaic-cli/tests/migrate4/<rewrite>/`, beside its `.migrated.vlt.md`, and
`crates/voltaic-cli/tests/migrate4.rs` runs the migrator over every pair.

#### Macros called like functions (#510)

A macro is called the way a function is: its name, then its arguments by juxtaposition,
each an atom (bracket anything larger). The compiler writes the `!`. A macro that takes no
arguments is a `!` call (#509), so `unreachable!` and `todo!` are spelled as before.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `println! \-> "{a} {b}"` | `print "{a} {b}"` (lowers to `println!` at every arity) | `migrate4/macro_call` |
| `assert_eq! \-> a + 1 \-> b` | `assert_eq (a + 1) b` | `migrate4/macro_call` |
| `assert! \-> a < b` | `assert (a < b)` | `migrate4/macro_call` |
| `vec! \-> vec! \-> true` | `vec (vec true)` | `migrate4/macro_call` |
| `loud! \-> a` (a `macro_rules!` in a `rust` block) | `loud a` | `migrate4/macro_call` |
| `print! \-> "x"` (Rust's newline-less `print!`) | `std.print "x"` | **manual**: the path changes the Rust; `migrate4/lambda` then refuses the file by name (`lambda/newline_print.vlt.md`) |
| `loud! \->` over an indented block | `loud $` over the same block | `migrate4/macro_call` (`macro_call/multi_line.vlt.md`) |
| `name! {…}` spaced, or an indented body | the glued body `name!{…}`, `name![…]`, `name!(…)` | **manual** (not yet rewritten) |
| a crate macro with no interface | `@voltaic::macro` on its import, then `name a b` | **manual** |

A name in callee position is a macro when nothing nearer binds it (a local, a parameter, a
function, constant or plain import of the file), and it is a `macro_rules!` of the file, a
name imported under `@voltaic::macro`, or one of Rust's standard macros, alone or after
`std.`, `core.` or `alloc.`. A local named `format` is therefore called, not the macro.
A name that is both a function of the file and a `macro_rules!` in it is `VLT0174`.

`name! \-> a` is `VLT0118` after batch 10 (`retired/retired_bang_macro.vlt.md`); a
verbatim body glued to the `!` is not.

Fixture: `crates/voltaic-cli/tests/migrate4/macro_call/calls.vlt.md` and its
`.migrated.vlt.md`.

#### `!` on every no-argument call (#509)

A `!` glued after a name, a path, a `.member` or a closing `)` is a call with no
arguments. It ends the call, so `assert_eq c.count! 3` passes two arguments; in 3.x,
`pair v.len () 3` was `pair(v.len, (), 3)`, and the `!` spelling has one reading.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `c.bump ()` | `c.bump!` | `migrate4/bang_call` |
| `xs.iter ().copied ().sum ()` | `xs.iter!.copied!.sum!` | `migrate4/bang_call` |
| `String::new ()`, `answer ()` | `String::new!` (`String.new!` once `migrate4/dotted` runs), `answer!` | `migrate4/bang_call` |
| `(s.on_click) ()` | `(s.on_click)!` | `migrate4/bang_call` |
| `mut it = xs.into_iter ()` then `Some x = it.next () else break` | `mut it = xs.into_iter!` then `Some x = it.next! else break` | `migrate4/bang_call`, from the `for` the parser folds the loop into |
| `counts.borrow_mut ()[at]` | `counts.borrow_mut![at]` (an index after a `.member`) | `migrate4/bang_call` |
| `pair v.len () 3` | unchanged: the `()` is a unit argument | not rewritten |
| a bare `f ()` whose `f` the file does not define, from a `rust` block or a dependency | `f!` | `migrate4/bang_call`: a bare `name!` is the call unless the name is a known macro |
| `(port "80").must` | `(port "80").must!` | `migrate4/bang_call` |
| `a.len!=0` (3.x: not-equal) | `a.len != 0` | **manual**: refused as `VLT0173`, because Voltaic 4 reads `a.len!` in it |

A bare `name!` is a macro call only when the name is a `macro_rules!` of the file, an
import under `@voltaic::macro` or in an interface file's macros, or one of Rust's standard
macros, and nothing nearer binds it; any other name is the call `name()`. A crate macro
that takes nothing and that Voltaic cannot see is marked on its import, or written with its
body, `name!()`.

`f! x` at the head of an application is `VLT0172`: write `(f!) x` to apply the result, or
`f x` to pass `x`. A unit variant takes no `!` (`None!` is rustc's `E0618`).

`()` written as an empty argument list after a method, a path or a bracketed callee is
`VLT0118` after batch 10 (`retired/retired_empty_call.vlt.md`); a constructor's unit
argument, `Ok ()`, and a bare `f ()` are not.

Fixture: `crates/voltaic-cli/tests/migrate4/bang_call/calls.vlt.md` and its
`.migrated.vlt.md`.

#### `and`, `or`, `not` (#506)

Rust's boolean operators are spelled as words, at the same rungs: `and` is `&&`, `or` is
`||`, and `not` is prefix `!`, including bitwise not on an integer. `not` binds as `!` does,
tighter than every binary operator, so `not a == b` is `(not a) == b`; a negated pattern
test is written `not (x is Some _)`. After `is`, `or` continues the pattern (Q8), so a
disjunction whose left operand is a test brackets the test.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `loaded && !stale \|\| forced` | `loaded and not stale or forced` | `migrate4/words` |
| `!!x`, `!(a && b)` | `not not x`, `not (a and b)` | `migrate4/words` |
| `head is None \|\| s > 2` | `(head is None) or s > 2` | `migrate4/words` (the brackets do not reach the Rust) |
| `\| o is Some n && n > 5 =` | `\| o is Some n and n > 5 =` | `migrate4/words` |
| a binding or function named `and` or `not` | a new name | **manual**: a raw `r#not` reaches the Rust as `r#not`, so no rename is byte-identical |

`x is A or y > 0` is `VLT0170`: the `or` took `y` as a pattern and `>` cannot follow one;
write `(x is A) or y > 0`. `@!` attributes, `data !Copy` and `!=` are not negations and do
not change.

`&&`, `||` and a prefix `!` are `VLT0118` after batch 10
(`retired/retired_logical_operators.vlt.md`).

Fixtures: `crates/voltaic-cli/tests/migrate4/words/symbols.vlt.md` and
`test_before_or.vlt.md`, each with its `.migrated.vlt.md`; `named_not.vlt.md` is the
manual case.

#### Lambdas without the backslash (#507)

A lambda is `x -> body`. It stands unbracketed only at the start of an expression slot —
after `(`, `[`, `,`, `=`, `$`, `->`, `else` or `move`, or at the start of a line — so a
lambda passed as an argument is bracketed, as every 3.x program already wrote it. A typed
parameter is bracketed with its type.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `xs.map (\x -> x * 2)` | `xs.map (x -> x * 2)` | `migrate4/lambda` |
| `(\-> 42)`, `spawn $ \-> work 1` | `(-> 42)`, `spawn $ -> work 1` | `migrate4/lambda` |
| `\a -> \b -> a + b` | `a -> b -> a + b` | `migrate4/lambda` |
| `move \x -> x + n` | `move x -> x + n` | `migrate4/lambda` |
| `\c : char -> c.is_ascii ()` | `(c : char) -> c.is_ascii ()` | `migrate4/lambda` |

`xs.map x -> x * 2` (a lambda as a juxtaposed argument), `(c : char -> …)` (a typed
parameter without brackets) and `(Some x -> x)` (a constructor as a parameter) are each
`VLT0171`. The rewrite runs after `migrate4/macro_call`, because a 3.x macro's `\->`
arguments are not lambdas; on a file that still has one it refuses.

A backslash lambda is `VLT0118` after batch 10 (`retired/retired_backslash_lambda.vlt.md`).

Fixtures: `crates/voltaic-cli/tests/migrate4/lambda/plain.vlt.md` and its
`.migrated.vlt.md`; `macro_first.vlt.md` is the refused order.

#### A record is built with labels (#515)

A construction is the constructor followed by `label: value` for every field. On one line
each value is one operand (a name, literal, path, bracketed expression, list or `!` call);
beneath the constructor each line is one field and its value runs to the end of the line,
so a value that is itself a construction opens a block of its own. The spread `...base`
comes last. Fields may come in any order and are evaluated in the order written. Patterns
keep their braces.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `Point { x = 10, y = 20 }` | `Point x: 10 y: 20` | `migrate4/record` |
| `Point { x, y }` | `Point x: x y: y` | `migrate4/record` (the Rust keeps `Point { x, y }`) |
| `Point { y = 7, ...q }` | `Point y: 7 ...q` | `migrate4/record` |
| `Shape::Circle { radius = 2 }` | `Shape::Circle radius: 2` | `migrate4/record` |
| `area &Rect { w = 3, h = 4 }` | `area (&Rect w: 3 h: 4)` | `migrate4/record` |
| a construction too long for a line, or with a value that is not one operand | the constructor, then one `label: value` per line | `migrate4/record` |
| `p { x = 99 }` | `Point x: 99 ...p`, or `r = p` then `r.x = 99` | **manual**: the source does not name `p`'s type |

`Point 1 y: 2` (a positional value), `Meters value: 3.0` (labels on a tuple constructor)
and `area Rect w: 3 h: 4` (the labels go to `area`; bracket the construction) are each
`VLT0146`. A missing, unknown or repeated field is rustc's error, reported at the label.

Braces are still accepted after batch 10. The rewrite cannot yet reach a formatter fixpoint
with a labelled record inside a list or a tuple, or with a line starting `*` after a
multi-line record, so #515 refuses braces once those are fixed.

Fixtures: `crates/voltaic-cli/tests/migrate4/record/constructions.vlt.md` and its
`.migrated.vlt.md`; `value_update.vlt.md` is the manual case.

#### No closing `()` line, no `: ()` signature (#508)

A body whose last line is a statement (a binding, an assignment, a `loop`, a nested item)
returns `()`, and so does one whose last line is a call that gives `()`. A body whose last
line is a value returns it. So `main` needs neither `main : ()` nor a closing `()`. An
arrow signature keeps its `-> ()`: `grow : f64 -> ()` stays as written.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `main : ()` above `main =` | `main =` | `migrate4/unit_tail` |
| a `()` line closing a body after a statement or a unit call | deleted | `migrate4/unit_tail` |
| `fill : ()` above a body ending in `map.insert k v` | kept: without it `fill` returns the `Option` | `migrate4/unit_tail` keeps it |

The rewrite deletes one candidate at a time and keeps a deletion only when the generated
Rust is byte-identical, so a `()` or a `: ()` that changes what a function returns stays.
A member's `: ()` signature, indented under its type, is left as written. `main` ending in
a value, such as `map.insert k v`, is rustc's `E0277`; write `_ = map.insert k v`.

Nothing is refused here. Doc 139 §12 rules that a redundant `()` tail is the formatter's to
remove rather than an error; `voltaic fmt` does not remove it yet, so `migrate4/unit_tail`
is what deletes it.

Fixtures: `crates/voltaic-cli/tests/migrate4/unit_tail/tails.vlt.md` and its
`.migrated.vlt.md`.


#### Dotted paths (#512)

`.` is the only path separator: modules, types, associated items, fields and methods are
all reached with it, and `::` appears only in the generated Rust, in `rust` blocks and in
macro verbatim bodies. A chain that starts at a bare name reads its head in this order: a
value in scope (the chain stays a field or method access), a module (`crate`, `super`,
`self`, `std`, `core`, `alloc`, a `module` or `import` of the file, a sibling module, a
dependency in `Cargo.lock`), a type, and finally letter case. Where a path ends is read
from the page: a call (`!` or arguments) ends it, after a type exactly one segment
belongs to it, and an `ALL_CAPS` segment is a constant.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `import std::fmt::{self, Write}` | `import std.fmt.{self, Write}` | `migrate4/dotted` |
| `std::fs::read_to_string path` | `std.fs.read_to_string path` | `migrate4/dotted` |
| `Vec::new!`, `u32::MAX` | `Vec.new!`, `u32.MAX` | `migrate4/dotted` |
| `Counter::start : u32 -> Self` | `Counter.start : u32 -> Self` | `migrate4/dotted` |
| `\| s is Shape::Circle r =` | `\| s is Shape.Circle r =` | `migrate4/dotted` |
| `x : std::path::Path`, `Self::Item` | `x : std.path.Path`, `Self.Item` | `migrate4/dotted` |
| `"{inner::deeper::deep}"` | `"{inner.deeper.deep}"` | `migrate4/dotted` |
| a local named like a module the file imports with `{self}`, read with `.` | a renamed local, or an aliased import | **manual**: the rewrite refuses the file with `VLT0502` |

`VLT0502` names both readings when a dotted head is a value in scope and also a module or
type the file claims (`fmt` bound as a local beside `import std.fmt.{self}`); rename the
local or alias the import. A dependency the file never imports does not collide: the local
wins. `VLT0503` is a lowercase head that is no local, no module of the crate and no
dependency, in a file with no glob import.

`::` outside a `rust` block or a macro's verbatim body is `VLT0118` after batch 10
(`retired/retired_double_colon.vlt.md`). An attribute's path is not a path expression and
keeps `::`.

Fixtures: `crates/voltaic-cli/tests/migrate4/dotted/paths.vlt.md` with its
`.migrated.vlt.md`; `collision.vlt.md` is the manual case.

#### Borrows inferred at call sites (#514)

An argument is written bare, and the compiler writes `&` or `&mut` from the callee's
parameter type: a function or method of the same file, a function a sibling publishes in
its sidecar, or a dependency's imported signature. `&` stays in types, and an explicit
`&x` stays legal.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `head (&ys)` to `head : &[i64] -> i64` | `head ys` | `migrate4/borrow` |
| `grow (&mut ys)` to `grow : &mut Vec i64 -> ()` | `grow ys` | `migrate4/borrow` |
| `t.add (&xs)` to `add : &mut Self -> &Vec u32 -> ()` | `t.add xs` | `migrate4/borrow` |
| `size (&ys)` to `size : &a -> usize` | kept: a type variable is never borrowed for | `migrate4/borrow` keeps it |
| `std::fs::read_to_string (&path)` (`P: AsRef<Path>`) | kept | `migrate4/borrow` keeps it |
| `s.push_str (&word)` and other `std` methods | kept: the imported `std` rows carry a method's result, not its parameters | `migrate4/borrow` keeps it |

The rewrite deletes only the borrows the inference marks, and the page's gate proves the
Rust byte-identical. Where Voltaic cannot see a parameter type, rustc's `E0308` is mapped
back with *"write `&xs`"*; a value a by-value call moved is `E0382`, with *"pass `&xs` …
or `xs@clone`"*. No clone is ever inserted.

There is no retired spelling to refuse: an explicit `&x` stays legal (doc 140 §6.5).

Fixtures: `crates/voltaic-cli/tests/migrate4/borrow/written.vlt.md` and its `.migrated.vlt.md`.

#### Borrows the migrator keeps written (#688, adds to #514's entry)

`migrate4/borrow` deletes a written `&` only where it can show the inference writes the
same one back, and keeps every other `&`, which is legal 4.0. After `voltaic migrate` a
file can therefore still hold `&` the compiler would infer; that is expected, not a
missed migration.

| Kept written | Why |
|---|---|
| `f (&x)` where the inference leaves `x`'s type unsettled | the build would pass `x` as written |
| one of two guards on the same subject, `\| f (&a) is Ok _ =` / `\| f (&a) is Err e =` | the two are one `match`; deleting in one alone splits it |
| a `&` whose deletion unsettles another argument, or moves a definition's judged type | the result is checked against a second inference |
| any `&` in a definition with no written signature that takes arguments | the `&` is evidence for the signature Lattice infers |

Delete such a `&` by hand once the surrounding code gives the inference what it needs, a
written signature most often; the compiler's `E0308` names any that must stay.

#### `mut` is inferred from use (#518)

A binding is `mut` in the Rust when something mutates it: an assignment, a compound
assignment, a write through a field or index, `&mut x` (written or inferred), `x@unique`,
a method taking `&mut self` (`push`, `Iterator::next`), including inside a closure.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `mut n = 0` then `n += 1` | `n = 0` | `migrate4/mut` |
| `mut xs = Vec::new ()` then `xs.push 3` | `xs = Vec::new ()` | `migrate4/mut` |
| `mut found = …` passed bare to a `&mut Vec u8` parameter, `walk block found` | `found = …` | `migrate4/mut`: #514 lends it `&mut` and records the binder, which the inference reads |
| `mut spare = 1`, never mutated | kept: the inference would not write it | **manual** (delete it; rustc warned it unused) |
| `mut it = text.split_whitespace ()` then a `loop` stepping `it.next ()` | `it = text.split_whitespace ()` | `migrate4/mut`: the cursor loop is one `for` with or without the `mut` |
| a cursor whose name is bound in an enclosing block | kept: without `mut` it could be an assignment to that name, so the loop is not folded | **manual** (rename the cursor, or delete the `mut` by hand) |
| `mut x` mutated only by a method whose receiver Lattice cannot see | kept | **manual**: write `x@unique` at the use, or import the method's signature |
| a parameter copied into a `mut` local to mutate it | the parameter mutated directly: emitted `mut xs: Vec i32` | **manual** (a new spelling, not a deletion) |
| (no 3.x spelling) | a pattern binder mutated: emitted `Some(mut v)` | nothing to rewrite |

Where Voltaic cannot see a method's receiver mode, rustc's `E0596` is mapped back with
*"write `it@unique.next!`, or import the method's signature"*.

**Ruling, 2027-01-01 (#518).** A binding that only #514's inferred borrow mutates, as in
`walk_block block found tail` with a `&mut Vec` parameter, is `mut` by a record #514 keeps:
the borrow pass returns the binders it lends `&mut`, and the inference reads them. The owner
chose this over having #518 repeat #514's reasoning, and over leaving the `mut` written
([doc 141 §4.2](<140 - 141 - What Is Implicit.md#42-the-lowering>)).

A written `mut` on a binding is still accepted after batch 10 (#518), and by the owner's
ruling of 2027-01-01 it stays legal where the inference cannot prove it: a migrated file is
done when no `mut` the compiler infers is written. The crossing of 2027-01-01 deleted 496 in
the compiler's crates and examples (lattice 140, parser 63, emit 23, fmt 16, lexer 10, ast
5, diag 4, ts 2; driver 225, lsp 4, seed 2, cli 1; examples 1), outside the files #845 was
rewriting. The `mut x =` left are ones the inference cannot see: a field type from another
file (a sidecar publishes a field's name, not its type), a free function from another file,
and a `std` call outside the tables (#518's follow-up).

Fixtures: `crates/voltaic-cli/tests/migrate4/mut/written.vlt.md` and its `.migrated.vlt.md`.

#### `move` inferred where a closure escapes (#519)

A closure is written without `move`, and the compiler writes `move` where the closure
escapes the frame that owns a capture and some capture would otherwise be taken by
reference: a closure returned as an `impl` or a `Box`, or passed to `std::thread::spawn` or
to a parameter of the same file written `'static` or `Box`. `x@owned` on a capture forces
`move` on its closure. A closure whose every capture it consumes gets no `move`, since Rust
already takes those by value.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `adder n = move \x -> x + n` (`-> impl Fn(i32) -> i32`) | `adder n = (x -> x + n)` | `migrate4/move` |
| `std::thread::spawn $ move \-> work n` with `n` only read | `std::thread::spawn (-> work n)` | `migrate4/move` |
| `xs.into_iter ().filter (move \x -> *x > k)` returned as `impl Iterator` | without `move` | `migrate4/move` |
| `move` on a closure handed to a callee Voltaic cannot see | kept | **manual**: write `n@owned` on one capture, or import the callee's signature |
| `move` on an escaping closure whose every capture it consumes | kept | **manual**: inference writes no `move` there, so deleting it changes the Rust; delete it by hand if nothing else needs it |

Where Voltaic cannot see that a callee keeps a closure, rustc's `E0373` is mapped back with
*"mark a capture `n@owned`, or import `f`'s signature"*.

A written `move` on a closure is `VLT0118` after batch 10 (`retired/retired_move.vlt.md`);
`x@owned` is the 4.0 way to force it. An `async move` block is not a closure and is still
accepted (#520).

Fixtures: `crates/voltaic-cli/tests/migrate4/move/written.vlt.md` and its `.migrated.vlt.md`.

#### Errors propagate by default (#513)

In a function returning `Result` or `Option`, a call Lattice knows can fail, of the same
kind, passes its failure up with no mark; `~e` keeps the value. This holds in every file.
The retired `@!voltaic::propagate`, and a written `?` the compiler would supply itself, are
each the error `VLT0118`. A `?` where the compiler does not propagate (a statement, an
`is` scrutinee, an argument, a bare name) is still accepted, because deleting it there
changes what the code does. Whether a call propagates
depends on where its value goes (doc 140 §7.1): a statement, the function's tail, `~`, a
parameter or ascription typed `Result`/`Option`, the scrutinee of `is` and the left of
`else` keep the value; a payload position or a fresh binding used as the payload
propagates. An unsigned function gets its inferred error union.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `x = (parse a)?` | `x = parse a` | `migrate4/propagate` |
| `r = parse a` then `r is Ok v` | `r = ~parse a` | `migrate4/propagate` |
| `describe (parse a)`, a `Result` parameter | unchanged; no longer propagated (was rustc's `E0308`) | nothing to rewrite |
| a call whose type Lattice cannot see, used as the payload | a signed helper or an imported signature | **manual**: no `?` can be inferred |
| a value used only in `{x:?}` or passed to `assert_eq!` (`VLT0717`, a warning) | `~` or a typed binding | **manual**: a type changes the Rust |
| `@!voltaic::propagate` | deleted (it is the error `VLT0118`) | `migrate4/propagate_default`, after `propagate`, identical Rust |
| `h = (halved n)?`, where the compiler supplies the `?` | `h = halved n` (the written `?` is the error `VLT0118`) | `migrate4/propagate` in a file it arms; `migrate4/propagate_default` in a file written for 4.0 |
| `h = (~halved n)?` | `h = halved n` | `migrate4/propagate_default`, identical Rust |
| a file with no attribute that rustc builds as well read as 3.x as armed | unchanged, reported for review | **manual**: nothing says which reading it was written for, so no `~` is written |

`propagate` reads a file with no attribute as 3.x, and a file written for 4.0 looks the
same. It writes `~` only where rustc reports more errors for the file armed than read as
3.x; with fewer it reports the file as already relying on the default (#785), and with as
many, which is what a file that fits either reading gives and what a crate's file that does
not build alone gives, it reports that both readings are as plausible and writes nothing.
It used to mark those, which put `~` before calls 4.0 already propagates. A `?` the default
supplies in a file written for 4.0 is deleted by `propagate_default`, the first rewrite that
reads the file as 4.0 does: each written `?` is tried, with its brackets and a `~` just
inside them, and kept out only where the Rust and the sidecar are byte-identical without it.

A written `?` stays legal where no 4.0 spelling gives the same Rust, by the owner's ruling
of 2027-01-01 on #513 (doc 140 §7.8):

- on a statement, `(p.expect t "…")?`, whose value 4.0 discards (Q1);
- on the scrutinee of `is` or the left of `else`, `(postfix p e)? is Ok grown`, where 4.0
  keeps the value (Q2);
- on a bare name or field, `split = arrow?`, which 4.0 copies (Q4; doc 140 §7.1, Q-D);
- on a call whose fallibility the finder does not see, a method on a foreign or `std` type
  outside its tables, `body.stmts.split_first!?` (Q3). Reading a call's fallibility from
  its type, doc 140 §7.2, moves to 4.x (#842).

Only a `?` the compiler supplies is an error, so a migrated file is done when none is left.
In the compiler's own crates that was 31 of 371 at the 2027-01-01 census; the crossing of
the same day deleted 17 in 11 files, and the rest sit in the files #845 was rewriting.

Fixtures: `crates/voltaic-cli/tests/migrate4/propagate/calls.vlt.md`,
`propagate_default/armed.vlt.md` and `propagate_default/supplied.vlt.md`, each beside its
`.migrated.vlt.md`; `propagate/relies.vlt.md` and `propagate/ambiguous.vlt.md` are the
files left for review. The two refusals are `retired/retired_propagate_attribute.vlt.md` and
`retired/retired_written_question.vlt.md`.

#### `async` is inferred (#520)

A function that awaits (`<-`) a call to an async function of its file is `async` without
the marker, to a fixed point along a chain of them. Two shapes have nothing to infer from
and take `@async`, an attribute that never reaches the `.vrs`: a function that must be async
but awaits nothing, above its signature, and a block that is a future value, above its
binding. The written marker after a signature's `:` is `VLT0118` since 2027-01-01
(`ui/retired_async_marker.vlt.md`). An `async` or `async move` block stays a block
modifier, by the owner's ruling of the same day (doc 140 §9.8).

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `quadruple : async i32 -> i32` (awaits `double`) | `quadruple : i32 -> i32` | `migrate4/async` |
| `double : async i32 -> i32` (awaits nothing) | `@async` above `double : i32 -> i32` | `migrate4/async` |
| `work = async` over a block | `@async` above `work =` | `migrate4/async` |
| `owned_len s = async move …` under a written `impl Future` | unchanged | nothing: `async move` is the 4.0 block modifier (doc 140 §9.8) |
| an async class member with no default body | unchanged | **not yet**: `@async` on a class signature is not implemented |

Fixture: `crates/voltaic-cli/tests/migrate4/async/markers.vlt.md` and its `.migrated.vlt.md`.

#### `const fn` is inferred (#521)

A private function that is pure, total and built only from the const-safe list, pattern
rows included, is emitted `const fn` with no marker (doc 140 §10.1, §10.8); a published
one never is. The written marker after a signature's `:` is `VLT0118` since 2027-01-01
(`ui/retired_const_marker.vlt.md`). A local `const` item and an associated `const` keep
the keyword, which is their 4.0 spelling (doc 140 §10.8).

By the owner's ruling of 2027-01-02 (doc 140 §10.9), a written `const` on a module-scope
value is `VLT0118` too (`ui/retired_module_const.vlt.md`), and `VLT0150` replaces
`VLT0145`: a module-scope value rustc cannot compute is `VLT0150`, whose help names
`@lazy`. `VLT0145` is retired and its number is not reused.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| a private pure function on primitives | unchanged source; its Rust gains `const` | nothing to rewrite (a reviewed golden diff) |
| `const NAME : T = v` | `NAME : T = v` | `migrate4/const`; an interior-mutable one, which is `VLT0150` without `const` and `VLT0118` with it, is **manual**: a `static` in a `rust` block, or a local passed where it is used |
| `twice : const u32 -> u32` on a private function inference makes `const fn` | `twice : u32 -> u32` | `migrate4/const` |
| a `const` marker on a published function | moved to a `rust` block | **manual** (none in the corpus) |
| `pub(crate) const LIMIT : u32 = 3` | `pub(crate) LIMIT : u32 = 3` | `migrate4/const` (#815) |
| `const SIDES Square : u32 = 4`, filling a class's constant | `SIDES Square = 4`, its type the class's | `migrate4/const`, for every type filling it (`examples/class.vlt.md`'s `Square` and `Circle`) |
| a class's requirement `const SIDES : u32`, an inherent `pub const CORNERS Square : u32 = 4`, a local `const LIMIT : i32 = 5` | unchanged | nothing: the keyword is their 4.0 spelling (doc 140 §10.8) |

Fixture: `crates/voltaic-cli/tests/migrate4/const/markers.vlt.md` and its `.migrated.vlt.md`.

#### Plain `=` reassigns, and `:=` is gone (#511)

`target = value` reads its target by where the name is bound. At the **same depth** (the same
statement list), or not bound at all, it binds a new name, a Rust shadow, so its type may
change. Bound in an **enclosing scope** (an outer block, a loop or guard body's parent, a
closure's enclosing function) it **assigns** to that binding, and `mut` is inferred for it
(#518). A function's parameters, and the binders a pattern row, a loop or a lambda introduces,
are at the depth of the body they guard, so `text = text.trim!` there is still a rebinding.
In a member, a bare name that is a field of the receiver assigns to the field. A place that is
not a bare name (`p.x`, `xs[i]`, `*r`) is always an assignment, and `_ = e` discards. A
rebinding at the same depth keeps the old value alive to the end of the block; write
`drop x` first when it must go sooner (ruling Q-A).

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| an inner-scope `x = e` over an outer `x` (a shadow) | `x_inner = e`, with every use it reaches | `migrate4/shadow_rename` (its inner-shadow half), alpha-identity gated; it runs first, before anything changes meaning |
| `x := v`, `x` bound in an outer scope | `x = v` | `migrate4/reassign` |
| `p.x := v`, `xs[i] := v`, `*r := v` | `p.x = v`, `xs[i] = v`, `*r = v` | `migrate4/reassign` |
| `_ := e` | `_ = e` | `migrate4/reassign`; the Rust gains `let _ =`, the one difference its gate accepts |
| `x := v` with `x` bound **at the same depth** | move the assignment into the block that follows, or rebind and let `mut` be inferred | **manual**: at the same depth `x = v` binds a new `x`, so the Rust changes from assignment to `let` (5 in the compiler, doc 140 §5.4) |
| a shadow inside an inner block that itself shadows the name | rename one by hand | **manual**: one new name cannot keep both apart |
| `(a, b) := pair` with `a` outer and `b` new | bind `b` on its own line | **manual**; in 4.0 the mixed pattern is `VLT0303` |

`VLT0303` refuses a pattern that would assign some names and bind others. The lint `VLT1008`
names an inner `=` that binds a new name nothing reads, when the name is within two edits of
an outer one: *"`cuont` is a new binding and is never read; did you mean `count`?"*. `:=`
is `VLT0118` (`retired/retired_colon_equals.vlt.md`).

Fixtures: `crates/voltaic-cli/tests/migrate4/reassign/assigns.vlt.md` and
`shadow_inner/inner.vlt.md`, each beside its `.migrated.vlt.md`;
`reassign_same_depth/same_depth.vlt.md` and `shadow_inner/nested.vlt.md` are the manual
cases.

#### `newtype` and `errors` merge into `data` (#522)

A `newtype` is a one-field `data` with the layout promise written as Rust's own attribute,
`@repr transparent`, which the emitter puts where `newtype` put `#[repr(transparent)]`, on
the line after the derives. An `errors` block is a `data` whose variants end in their
message; the contextual `from` before a variant's one field is the conversion `from T as V`
wrote, and gives the same `impl From<T>`.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `newtype Meters = Meters f64` | `@repr transparent` then `data Meters f64` | `migrate4/newtype` |
| `pub newtype Qid = Qid (pub u64)` | `@repr transparent` then `pub data Qid (pub u64)` | `migrate4/newtype` |
| `errors ConfigError` with rows `Missing String "missing key: {0}"` | `data ConfigError` then `= Missing String "missing key: {0}"`, `\| …` | `migrate4/newtype` |
| `from std::num::ParseIntError as Parse "not a number: {0}"` | `\| Parse from std.num.ParseIntError "not a number: {0}"` | `migrate4/newtype`, after `migrate4/dotted` |
| `newtype Reading = Celsius f64` | `data Reading = Celsius f64` is an enum; rename the constructor `Reading` first | **manual** |

`from` on a variant without exactly one field is `VLT0147`. A `--` comment between an
`errors` block's rows did not reach the Rust and does inside a `data`, so the gate refuses
such a block; move the comment above the declaration or accept the new `//` line by hand.

`newtype` and `errors` are `VLT0118` after batch 10 (`retired/retired_newtype.vlt.md`,
`retired/retired_errors.vlt.md`).

Fixtures: `crates/voltaic-cli/tests/migrate4/newtype/declarations.vlt.md` and its
`.migrated.vlt.md`; `renamed.vlt.md` is the manual case.

#### `instance` and `given` retired (#523), and where an instance goes (#530)

An instance for a type this file declares goes under the type, or at the top level anywhere
in the file, by the owner's ruling of 2027-01-01 (doc 141 §4.6). One for a type declared in
another file or crate, a foreign type or a type constructor goes at the top level, with no
keyword (#530), as the table below shows. A top-level block is the 3.x header with
`instance` deleted, and that is what `migrate4/headers` writes.

An instance is a class block under its type, headed by the class and its arguments without
a keyword: what the 3.x header said, less `instance` and less the type. A foreign class
keeps its path; a constrained instance keeps the `=>` clause on the header; an attribute on
an inherent impl goes on a `Self` block. Members of a foreign class carry their signatures,
and a member whose signature takes `&Self` reads the fields by name and the receiver as
`it`.

`given <…>` is gone from signatures. A bound is a clause entry with the variable last; a
lifetime bound and a bound on a path go in the signature's `where`, whose arrow bound is the
`Fn` trait; a `const N: usize` whose `N` is an array length, a bare lifetime and a bare
parameter are synthesized. The clause emits a `where`, so the Rust moves the bounds out of
the parameter list and is otherwise the same.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `instance std::fmt::Display Square` (below `data Square`, or anywhere in its file) | `std.fmt.Display Square` where the header stood | `migrate4/headers`, after `migrate4/dotted` |
| `instance Scale f64 Meters` | `Scale f64 Meters` where the header stood | `migrate4/headers` |
| `@cfg test instance Drop Dir`, an attribute on an instance | `@cfg test` then `Drop Dir` where the header stood | `migrate4/headers` |
| an instance with no members, `instance Error Diagnostic` | `Error Diagnostic` alone, an empty `impl` | `migrate4/headers` |
| `instance given <A: Display> Display (Shouted A)` | `Display a => Display` under `data Shouted a` | `migrate4/headers` |
| `@cfg test instance Dir` | `@cfg test` then a `Self` block under `data Dir` | `migrate4/headers` |
| `given <T: Into<String>> T -> String` | `Into String t => t -> String` | `migrate4/given` |
| `given <T: ?Sized> &T -> usize` | `?Sized t => &t -> usize` | `migrate4/given` |
| `given <'a, 'b: 'a> &'a str -> &'b str -> usize` | `&'a str -> &'b str -> usize where 'b: 'a` | `migrate4/given` |
| `given <const N: usize> [u8; N] -> u8` | `[u8; N] -> u8` | `migrate4/given` |
| `given <I: IntoIterator<Item = u64>> I -> u64 where I::IntoIter: Clone` | `IntoIterator (Item = u64) i => i -> u64 where i.IntoIter: Clone` | `migrate4/given`, after `migrate4/dotted` |
| an instance for a type declared in another file, a foreign type or a type constructor (`Monad Option`) | a top-level class block: the header with `instance` deleted (#530, #779) | `migrate4/headers` (#789, #793) |
| a blanket instance over a type variable, a `given` header on a type this file does not declare, a top-level block with no class | `Display t => Describe t` at the top level (#782); a clause in place of `given` | **manual**, refused by name |
| a `given` header that would move under its type, for a class this file declares below the type or carrying an attribute | write the bounds as a `=>` clause on the top-level header by hand | **manual**, refused by name |
| a `given` header or attributed inherent block in a later code block than its type, with prose between | keep the header, or move the block and its prose by hand | **manual**, refused by the page layer |
| a body that names a type parameter, `U::from t` | rename it in the body by hand, then rerun | **manual** |

Deleting the word leaves the Rust byte for byte as it was, because the parser reads a
top-level block as the `instance` it was. A `given` header or an attributed inherent block
moves under its type, which writes its `impl` after the type; a move that would reorder the
Rust's items is refused as manual, `keeps the impl order` (#698).

A written `instance` header is `VLT0118` (`ui/retired_instance_header`,
`ui/retired_instance_foreign`, `ui/retired_instance_given`), refused at its first word
with the `given` list it carries. The crossing of 2027-01-01 deleted 31 headers
in the compiler's crates (27 in lattice, emit, diag and fmt; 4 in driver and mcp), moved
`watch_command`'s `@cfg test` inherent block under `data Dir` by hand, wrote
`examples/binder.vlt.md`'s blanket instance as `Display t => Describe t` (#782), and deleted
70 headers from 60 test fixtures; PR #845 deleted the last three, `instance Drop` in
`cli/session`, `lsp/checks` and `lsp/evaluations`. A shape the table marks manual that has
no 4.0 spelling, a bounded inherent block or one for a type with a lifetime, is written in
a `rust` block, and that is what `voltaic lift` writes for one. What the corpora keep is a
migrator input, a record of a removed construct under `tests/unreachable/`, or one of the
`attach` fixtures that compare a 3.x inherent block with its receiver equations.

Until the owner's ruling of 2027-01-01 a
top-level class block for a type this file declares was `VLT0148`; the code now names an
attributed block of a class this file declares written under its type, whose attribute the
`impl` would not carry.

Fixtures: `crates/voltaic-cli/tests/migrate4/headers/instances.vlt.md` and
`crates/voltaic-cli/tests/migrate4/given/signatures.vlt.md`, each with its
`.migrated.vlt.md`, as are `headers/elsewhere.vlt.md`, `headers/constructors.vlt.md`,
`headers/reordered.vlt.md`, `headers/nested.vlt.md`, `headers/class_below.vlt.md`,
`headers/attributed_foreign.vlt.md` and `headers/applied.vlt.md`;
`headers/attributed.vlt.md` and `given/body_named.vlt.md` are the manual cases.

#### Function types are arrows (#525)

A function type is a parenthesised arrow, and its position decides the Rust type: a
parameter's or a result's arrow is `impl Fn`, and anything else's (a field, a variant, a
type argument, an arrow inside an arrow) is a `fn` pointer. A contextual prefix overrides
the default: `fn (…)` is a pointer anywhere, `dyn (…)` is `dyn Fn`, and
`impl FnMut (…)`, `dyn FnOnce (…)` name their trait. A multi-argument function is curried
in the arrow and uncurried in the Rust. `impl`, `dyn` and `fn` become contextual.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `apply : impl Fn(i32) -> i32 -> i32 -> i32` | `apply : (i32 -> i32) -> i32 -> i32` | `migrate4/arrow_type` |
| `lifted : i32 -> (fn(i32) -> i32) -> i32` | `lifted : i32 -> fn (i32 -> i32) -> i32` | `migrate4/arrow_type` |
| `f fn(t) -> t` (a field) | `f (t -> t)` | `migrate4/arrow_type` |
| `Fold fn(i32, i32) -> i32` (a variant) | `Fold (i32 -> i32 -> i32)` | `migrate4/arrow_type` |
| `Box (dyn Fn(u8) -> u8)` | `Box (dyn (u8 -> u8))` | `migrate4/arrow_type` |
| `impl FnOnce(u8) -> u8` | `impl FnOnce (u8 -> u8)` | `migrate4/arrow_type` |

`VLT0136` narrows: an arrow is lowered in a parameter, a result, a field and inside another
type, and, since #525 finished, in a local binding's ascription, a module-scope value's type
and a type alias, where it is the `fn` pointer as in a field: `f : (u8 -> u8) = bump` is
`let f: fn(u8) -> u8 = bump;` (`crates/voltaic-cli/tests/run/arrow_ascription.vlt.md`). A
3.x program that wrote `fn(u8) -> u8` there gets the same Rust from the arrow. The 3.x
`fn(a) -> b`, `impl Fn(a) -> b` and `dyn Fn(a) -> b` are `VLT0118`
(`retired/retired_fn_type.vlt.md`), except inside a `given` bound, `F: FnOnce(A) -> B`,
which `migrate4/given` cannot yet respell (#523).

`impl` and `dyn` are keywords only where a type begins: after a spaced `:`, `->`, `&`, `mut`,
a lifetime, `(`, `<`, `,`, `[`, `+` or `=>`, or before a capitalised name, `Self`, a lifetime
or `for`. Anywhere else each is a name, so `scaled dyn impl` is a call with two arguments
(`crates/voltaic-cli/tests/run/keyword_freed.vlt.md`); `fn` is the pointer marker only
before `(`. Nothing to rewrite: a 3.x program never used the words as names.

Fixtures: `crates/voltaic-cli/tests/migrate4/arrow_type/types.vlt.md` and its
`.migrated.vlt.md`.

#### `union`, `extern`, `static` and `unsafe` move to `rust` blocks (#524)

`unsafe` is written only in a `rust` block in Voltaic 4 (ruling Q18), and so are `union`,
`extern` blocks and `static`. The exported function's `extern "C"` marker stays, since
nothing in it is unsafe (Q8), and `@unsafe no_mangle` is an attribute and stays. The 3.x
spellings are `VLT0118` (`retired/retired_hatch_words.vlt.md`). Since #524 finished, the four
words are names wherever their construct cannot stand, as the paragraph after the table says.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `union Word` with its fields | `rust """` holding `union Word {{ … }}` | `migrate4/hatch` |
| `extern "C"` block of signatures | `rust """` holding `unsafe extern "C" {{ … }}` | `migrate4/hatch` |
| `static NEXT : T = v` | `rust """` holding `static NEXT: T = v;` | `migrate4/hatch` |
| `f : unsafe u32 -> u32` and its equations | the function in a `rust """` item | `migrate4/hatch` (its body becomes Rust) |
| `unsafe class` / `unsafe instance` | `unsafe trait` / `unsafe impl` in a `rust """` item; the `data` stays Voltaic | `migrate4/hatch` |
| `v = unsafe` + block | `v = rust` + `unsafe { *p }` indented | `migrate4/hatch` |
| `pub f : extern "C" i32 -> i32` | unchanged | nothing to rewrite |

The examples are `crates/voltaic-cli/tests/migrate4/hatch/unsafe.vlt.md` and
`unsafe.migrated.vlt.md`. A local whose method the moved `unsafe` block calls is declared
`mut` afterwards, since Lattice cannot see into a `rust` block; that is the rewrite's one
named difference in the Rust.

Each 3.x spelling above is `VLT0118` on its word, the help showing the `rust` block
(`crates/voltaic-cli/tests/ui/retired_hatch_words.vlt.md`,
`crates/voltaic-cli/tests/ui/retired_hatch_items.vlt.md`). Outside those positions the four
words are names: `extern` is the export marker only before its ABI string; `unsafe` is read
as the 3.x construct only before an indented block, before `class`, `instance` or `extern`,
and after a signature's `:`, `=>`, `const` or `async`; and `union` and `static` only at the
left margin, so a field may be called either. `scaled extern unsafe` is a call.

#### `with` becomes `do h` or a lambda, and `continue` goes (#526)

`with` had two meanings and each has its replacement; `continue` is culled (Q19), so the
rest of a loop body is written under the condition that lets it run. `return` is culled
too, by the owner's ruling of 2026-12-28: an early exit becomes the function's result.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `with Console` + block | `do Console` + block | `migrate4/with` |
| `with v = o.map` + rest | `o.map $ v ->` + rest indented | `migrate4/with`, then `migrate4/lambda` drops the backslash it writes |
| `Some s = e else continue` + rest | `\| e is Some s =` + rest indented | `migrate4/continue` |
| a ladder whose rows exit, one with `continue` + rest | each `continue` is `()`; rest under `\| _ =` | `migrate4/continue` |
| `\| c = continue` + rest | `\| c = ()`, rest under `\| _ =` | `migrate4/continue` |
| `continue` nested in an arm, `continue 'outer` | restructured, or a labelled block with `break 'label` | **manual** |
| `P = e else return v` + rest | `\| e is P =` + rest indented, then `\| _ = v` | `migrate4/return` |
| a ladder whose rows all exit with `return v` | each `return v` is `v`; rest under `\| _ =` | `migrate4/return` |
| `return v` as the last statement | `v` | `migrate4/return` |
| a value `return` out of a loop, inside a binding or a lambda, or nested | a ladder row with the rest under `\| _ =`, a search (`find`, `find_map`, `position`, `any`), a fold (`try_fold`, `try_for_each`), or a recursive helper over the rest of a slice | **manual** |

The examples are `crates/voltaic-cli/tests/migrate4/with/both.vlt.md` and
`crates/voltaic-cli/tests/migrate4/continue/shapes.vlt.md`, each beside its
`.migrated.vlt.md`. The `continue` rewrite changes the Rust (`let … else { continue }`
becomes `if let`), so it is held to the crate's tests rather than to identity, and it runs
after the shadow rename (#511).
The `return` rewrite (`crates/voltaic-cli/tests/migrate4/return/shapes.vlt.md`, beside its
`.migrated.vlt.md`) is held to the tests the same way and runs after `continue`, with
`voltaic migrate --only return`; it writes the sites it has a shape for and reports each
one it cannot rewrite as `manual:`, with its line and its class, as `continue` does.

`with`, `continue` and `return` are `VLT0118` (`retired/retired_with.vlt.md`,
`retired/retired_continue.vlt.md`, `retired/retired_return.vlt.md`). A labelled `break 'done v`
out of the body labelled `f x = 'done` still compiles (`crates/voltaic-cli/tests/run/early_exit.vlt.md`),
and like the `return` it replaces it drops nothing linear silently: the linear check refuses
it (`ui/linear_return`, `ui/linear_labelled`).

**Owner's ruling of 2027-01-01 (#526 Q1).** A labelled break is not how a migrated early exit
should read, and the compiler's crates write none. An exit is one of these:

- a ladder row, with the rest of the body under `| _ =`;
- a search over the iterator;
- a fold into a `Result` or `Option`;
- for an argument parser, a recursive helper over `[arg, rest @ ..]`.

A mutable flag set before a plain `break` is the same early return spelled differently. Keep
a plain `break` only in a loop whose every turn does I/O or carries state that a fold would
reorder. [Doc 141 §7.2](<141 - Names, Records and Declarations.md#72-return-culled-by-the-owners-ruling-of-2026-12-28>)
has the census and the five loops the crates keep.

**Owner's ruling of 2027-01-01 (#526 Q2).** A test fixture moves to 4.0 unless it is a
migrator's input, which stays 3.x because being 3.x is what it tests.

#### Operator declarations, pattern synonyms, `over` and broadcasting are removed (#536)

The construct census removed four constructs no file of the compiler or of the dotfiles
tools used ([`DECLINED.md`](DECLINED.md)). Each still parses so the migrator can read it,
and is `VLT0118` everywhere else.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `infixl 6 <+> = merge` and `a <+> b` | the call, `merge a b`; the declaration deleted | `migrate4/operator` |
| `pattern Centre = (0, 0)` and its uses | the pattern written out at each use; the declaration deleted | `migrate4/synonym` |
| `over (.a.b) f x` | `x.a.b = f x.a.b` | `migrate4/over` |
| `xs .+ ys` | an iterator chain written by hand | **manual** |

The examples are `crates/voltaic-cli/tests/migrate4/culled/operator.vlt.md`,
`crates/voltaic-cli/tests/migrate4/culled/synonym.vlt.md` and
`crates/voltaic-cli/tests/migrate4/culled/over.vlt.md`, each beside its `.migrated.vlt.md`.

#### The `par` hint (#528)

Nothing to migrate. The language server now offers `par` on a list comprehension it can
prove safe to run in parallel, as the hint `VLT1007` with a code action; the lint is
`allow` by default, so a build prints nothing.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| none | the `par` hint and its action | nothing to rewrite |

#### The surface freeze, and editions (#532)

Nothing to migrate. 4.0.0 freezes the surface for all of 4.x
([`STABILITY.md`](STABILITY.md)), and a file may state its edition. An unmarked file is
`4.0`, so no 4.0 file needs a marker until a later edition exists. Voltaic 3 is not an
edition; it reaches 4.0 through this guide. An attribute path may now be dotted, so the
marker is written `@!voltaic.edition "4.0"` or `@!voltaic::edition "4.0"`, and
`voltaic fmt` prints the `::` spelling it keeps for every attribute today.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| none | `@!voltaic.edition "…"` before the first item, or `[package.metadata.voltaic] edition = "…"` in `Cargo.toml`, when a later edition exists | nothing to rewrite |
#### A binder in a member may not reuse a field's name, nor `it` (#516)

Inside a member with a receiver, a bare name means exactly one thing: a field, a local or
the receiver. A parameter, local, pattern binder, lambda parameter or draw named like a field
of the receiver, or `it`, is `VLT0302` *FieldShadow*, labelled at the binder and at the field.
A member without a receiver (`Counter.new count = …`) is unaffected.

| Voltaic 3.x | Voltaic 4.0 | Rewritten by |
|---|---|---|
| `count = count + 1` in a member of a type with a `count` field | the local renamed, every use with it | `migrate4/shadow_rename`, alpha-identity gated, the first rewrite of the pass |
| a lambda parameter `it` inside a member | renamed | `migrate4/shadow_rename` |

Fixtures: `crates/voltaic-cli/tests/migrate4/shadow_comment.vlt.md` and
`crates/voltaic-cli/tests/migrate4/shadow_shorthand.vlt.md`, each beside its
`.migrated.vlt.md`.

#### The keyword list (#527)

The 4.0 keyword list is the one doc 141 §9 proposes and #527 asserts at the release. #527
is still open: the lexer's keyword table has not been cut yet, because the words leaving it
need contextual handling in the parser, tree-sitter and the editors first. So this table is
the target, and the last row says which of the retired words batch 10 already refuses.

| | |
|---|---|
| keywords | `data` `class` `type` `where` `pub` `import` `module` `test` `rust` `do` `loop` `break` `else` `is` `or` `and` `not` `Self` `true` `false` |
| contextual words, never reserved | `as` `dyn` `fn` `impl` `mut` (in a type) `from` `raw` `in` `ref` `par` `via` `unit` `pattern` `over` `infix` `infixl` `infixr` `extern` (the export marker) `async` (the block modifier) `const` (a local or associated constant) |
| retired, and `VLT0118` after batch 10 | `newtype` `errors` `union` `extern` (the block) `static` `unsafe` `continue` `with` `move`, the operator `:=`, since 2027-01-01 a written `async` or `const` after a signature's `:` (#520, #521), since 2027-01-02 a written `const` on a module-scope value (#521), `return` (#526) and the `instance` header (#523) |
| retired, still accepted after batch 10 | `given` in a signature (#523, #527), `mut` on a binding (#518) |

`and` and `not` are contextual words in the tree as batch 10 leaves it, not lexer keywords,
so a binding named `not` is refused by the migrator (#506's entry) rather than by the lexer.
The words #524, #525 and #526 retired are names wherever their construct cannot stand:
`union`, `static`, `extern`, `unsafe`, `impl` and `dyn` (the entries for #524 and #525 say
where), and `continue`, `with`, `return` and `deriving`, which the lexer hands over as names
and the parser reads as the 3.x construct only where one begins
(`crates/voltaic-cli/tests/run/keyword_freed.vlt.md`).

#### What 4.0 does not change

| Kept | |
|---|---|
| the off-side rule, pattern rows, `is`, `else`, `~` | the control surface of 3.0 |
| `@` attributes, `{x}` interpolation, brace-free `data` | 3.0's spellings; an attribute's path keeps `::` (`@voltaic::allow unwrap`), and `@!voltaic.edition` may also be dotted |
| an explicit `&x`, `x@unique`, `x@owned`, a written type | legal everywhere; the inference only stops requiring them |
| `?` where the compiler does not propagate | legal: a statement, an `is` scrutinee, an argument, a bare name. A `?` the compiler would supply itself is the error `VLT0118` (#513) |
| no clone is ever inserted | a value a by-value call moved is rustc's `E0382`, mapped back with a help |
| no standard library, no implied dependency | a generated file names nothing outside `core`, `alloc` and `std` unless you name the crate |

---

## 4. What you gain

What 2.0.0 gives you that Voltaic 1 could not express, and one thing Rust cannot:

| | |
|---|---|
| **pattern rows folded into `match`** | `case` is gone, and two rows on one scrutinee are checked for exhaustiveness by rustc (§3.2) |
| **receiver patterns** | `area (self Square) = …` attaches a method to a class or a type with no `instance` header, and a class's equations may sit in another file (§3.7) |
| **refinements** (experimental in 3.0.0, §7) | `head (xs [a] where xs.len > 0) = xs.0` — checked at compile time, erased at runtime, and `head []` does not compile. Rust cannot say this |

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
  A change to a `pub` definition's inferred type is a one-line diff in your pull
  request. It is also what downstream crates compile against — there is no cross-crate
  inference.
- **The LSP** shows every inferred judgement as an inlay hint, `--why` on hover, and a
  code action that writes an inferred signature into the source as an ascription.
- **`voltaic check --require-signatures`** demands a written ascription on every `pub`
  definition, checked against inference. Off by default. Voltaic's own crates turn it
  on, and that is the recommendation for a published library: infer internally, state
  your API.

---

## 6. The constructs with no mechanical answer

These are the `manual` class. §6.1 is a construct the migrator used to refuse and no
longer does, §6.2 is a note rather than a refusal, and §6.3 is a loss recorded in
the specification rather than discovered by the tool. Composition (§6.4) and the one-arm
`case` (§6.6) were found by the gate, and §6.5's two `if` shapes have no ladder spelling
where they stand. The 2 → 3 constructs with no transform are marked **manual** under
their own headings in §3.11: a `try` bound to a name, an `else` after a method call
Lattice cannot type, type arguments on a lower-case head outside a signature, and a body
that already binds
`it`.

### 6.1 A file with a `do` block

`do` is **kept** in Voltaic 3.0.0, with `<-` as its bind (§3.11, *Kept by decision*).
Doc 86 §5.6 planned to replace it with effect rows, whose closed alphabet cannot reach
a user type; what shipped instead keeps both forms. `do .method` names the bind at the
block (`examples/bind.vlt.md`), and a plain `do` binds through the author's own instance of
a higher-kinded class (`crates/voltaic-cli/tests/run/specialised_option.vlt.md`).

The migrator follows (Industrial/voltaic#632). A line ending in `do` used to make the
whole file `manual`; it is now no finding at all, the block is kept as written, and the
retired spellings beside it are respelled and proved by the gate like any others:

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/do_block.vlt}}
```

```voltaic
{{#include ../crates/voltaic-cli/tests/migrate/do_block.migrated.vlt}}
```

A plain `do` with no instance to bind through is `VLT0130` in 3.0, which is the
compiler's finding and not the migrator's: the gate reports it when it builds the
migrated file.

### 6.2 Nested optionals

Voltaic 3.0.0 does **not** flatten `Option (Option T)`. It is emitted as written, and
`~` does not recover a flattened shape: under `@!voltaic::propagate` it keeps a `Result`
or `Option` as a value where the compiler would otherwise propagate it (§3.11, wave 7).
The flattening doc 86 §5.6 describes did not ship.

The migrator keeps a note from that plan. A nested optional written as an explicit type
is classified `review`, *"a nested optional, kept as written"*, the file is migrated
like any other, and `--simplify` never tries a signature line that holds one, so the
written type stays where inference might have printed something else.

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

### 6.7 `??`, `catch` and `try` against a 2.0 build

3.0 respells all three, and lowers the result differently from 2.0:

| 2.0 source | 2.0 Rust | 3.0 source | 3.0 Rust |
|---|---|---|---|
| `x ?? v`, `r catch v` | a `match` on `Some`/`None` or `Ok`/`Err` | `x else v` | `x.unwrap_or(v)` where `v` is a literal, a path or a plain name, `x.unwrap_or_else(\|\| v)` for any other |
| `r catch (\e -> f e)` | a `match` whose `Err(e)` arm is `f e` | `r else e -> f e` | `r.unwrap_or_else(\|e\| f(e))` |
| `f x = try` over a body | the body in a closure, called at once | the body | the body |
| `held = try` over a body | the same closure, bound | a helper function | a call |

The gate compares the migrated file's Rust with what the 2.0 compiler generated, so it
refuses every one of these, and reports the file as `manual`:

```text
refused: manual: the file holds `??`: 3.0 lowers it differently from 2.0, so the migrated
file cannot generate the Rust the original did: make the change under 2.0 first, then
migrate (docs/MIGRATION.md §6.7)
```

Make the change yourself, under 2.0, where your tests still run:

- `x ?? v` and `r catch v` become `x.unwrap_or v` and `r.unwrap_or v`. Where `v` is
  costly or has an effect, write `x.unwrap_or_else` over a lambda instead.
- `r catch (\e -> f e)` becomes `r.unwrap_or_else (\e -> f e)`.
- `f x = try` over a body loses the `try`. Its `?` then returns from the function, which
  is the same return.
- `held = try` over a body becomes a function of its own that returns the `Option` or
  `Result`, and `held` calls it.

Build with 2.0, run your tests, commit, and run the migrator again. Nothing is left for
it to respell in those places, so the gate compares like with like. `else` is then yours
to write at leisure, in 3.0.

`crates/voltaic-cli/tests/migrate/v2/` holds the three 2.0 examples this applies to,
`ascription`, `coalesce` and `fallible`, each beside a `.prepared.vlt` with exactly
these changes made, and `crates/voltaic-cli/tests/migrate_v2.rs` migrates both: the
first is refused as above, the second migrates and prints what the original printed.

## 7. Compile times, and what to expect

Voltaic 2 solves where Voltaic 1 only transcribed. Three of the four stages are bounded
by construction — effect rows in at most 7 iterations per binding, modes in at most 2,
types linear in program size. The fourth, refinements, is the one with a policy.

**Refinements are experimental in 3.0.0** (Industrial/voltaic#500,
`docs/134 - The Invisible Solver.md`). Everything below works as described, and one
thing is stricter than it was in 2.0.0: a proof now accounts for integer overflow
(#612), so a call that relied on `i + 1 < xs.len` to establish `i < xs.len` is refused
with `VLT0803` until a guard rules the wrap out (§3.11, *What else 3.0.0 changes*).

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
   the generated Rust, and only then moves it into place.
4. **The gate is the proof.** If `voltaic migrate` accepted a file, the Rust it now
   generates is what the previous generation generated: byte for byte under `--strict`,
   and otherwise equal in everything but whitespace, parentheses, braces, commas and
   import order, with a note where they differ. A behaviour change
   after an accepted migration is a migrator bug — file it, with the file.
5. **It cannot see a deleted test.** A comparison between generated output and its
   source cannot detect something absent from both. **Count your tests before and
   after**, per crate. Voltaic's own plan 74 lost seven inline tests this way with every
   gate green, and `docs/101 - 103 - The Generation Migrator.md` §5.9 makes it a
   release criterion for exactly that reason.
