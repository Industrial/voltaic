# 136 — What `voltaic sig` Claims

Industrial/voltaic#619, #620 and #628, 2026-12-21. Three places where
`voltaic sig` said more than Lattice knew, and what each says now. All three
were found by #46 (doc 92 §12), which is where the first is argued from.

## 1. A generic record's field (#619)

`op.f` on an `Op i32` was `fn(T) -> T`, and `op.seed` was `T`. The field's
declared type came back as written. `Declarations::field_at` instantiated
only a record with an applied parameter (`f a`), because that was the only
kind `collect` listed. Every `data` with a parameter is listed now
(`Declarations.generics`), so a field is read at the record's arguments.

A function pointer is not an arrow in Lattice's model: `fn(t) -> t` reads as
an arrow from the opaque name `fn(T)`. So `instantiated` also respells a
parameter that occurs as a word inside such a name, once its argument is
fully known. A lifetime is left alone.

Calling a value of a function-pointer type is still an undischarged
obligation: `fn(i32)` is a name, not a parameter list.
`examples/function_pointer.vlt.md` reports three.

## 2. Whose conflict it is (#620)

`voltaic sig` separates a **contradiction**, which is an error and the
program's, from an obligation it **could not discharge**, which it used to
call "a gap in Lattice rather than in the file". The second claim was false
for a plain mistake: `double flag`, with `double : i32 -> i32` and
`flag : bool`, was counted as Lattice's gap.

A contradiction was a mismatch between two distinct nullary types **at a
written obligation** (an ascription, an equation, arithmetic). Both
conditions are there to keep Lattice's own modelling out of the count: a
wrapper can be an unmodelled coercion, and a failed call can be a callee
whose type Lattice reads loosely (`impl Fn(u64)`, `fn(T)`).

One class of mismatch needs neither guard. A number, a `bool`, a `char` and a
`str` are never one another, and no reference, deref or coercion makes them
so. `Mismatch::is_scalar_conflict` peels `&` and `&mut` from both sides and
asks whether two different scalars are left. Such a mismatch is a
contradiction at **any** obligation: a call, a field read, an ascription
whose other side is `&str`.

What it deliberately leaves out:

| mismatch | why it is not claimed |
|---|---|
| `&u64` against `u64` | the same scalar once peeled; Lattice does not track auto-ref |
| `String` against `str` | deref coercion |
| `T` against `i32` | an uninstantiated parameter is Lattice's own bug, as #619 was |
| `Vec<i32>` against `Option<i32>` | probably the program's, but an applied head can be a coercion or a wrapper Lattice does not model |

The measure of safety is the corpus: every file under `crates/*/vlt`,
`examples/`, `tests/golden/` and the run fixtures compiles under rustc, so a
new contradiction there would be a false one. The count is two files before
and two after.

The same predicate decides `VLT1004` at build, since `judge` reads
`Outcome::contradictions`. A contradiction at an obligation that does not
state both sides names them: *"… must be callable with 1 argument(s),
returning ?6, which needs i32 and bool to be one type"*.

The residual note no longer assigns blame: *"N obligation(s) Lattice could
not discharge; none is a conflict it can show to be the file's own, so each
is a gap in Lattice or a question for rustc"*.

## 3. A position Lattice did not settle (#628)

`voltaic sig` printed whatever the substitution held at each position, and
two different things read like results there:

- a hole an undischarged obligation still constrains printed as `?N`, the
  same way a free type variable does. `shout text = text.to_uppercase ()` was
  `?0 -> ?2`;
- a position whose written ascription **lost** printed the binding that got
  there first. `picked : bool -> i32` with an arm returning `"no"` was
  `bool -> &str`, which no one wrote and Lattice did not conclude.

Both are `_` now, in the plain listing and in `--json`'s `type`, with one
note on stderr saying what `_` means and how many there are. `--json` adds
`"undecided": <count>` to each definition that has any (doc 98 §10.10).

`Undecided::of` in `crates/voltaic-lattice/vlt/undecided.vlt.md` finds the
positions, from four sources:

| source | marks |
|---|---|
| a deferred obligation | every hole left in it |
| a failed obligation | every hole left in it |
| an element drawn from a type that has none | every hole left in it; the solver drops this case silently on its last round |
| a failed `must equal`, or the result of failed arithmetic | the holes it names, bound or not |

The last row is the "guess". It is split by where the obligation came from.
A failed **ascription** marks its holes everywhere. Any other failed equation
marks them only in a definition **with no written signature**: where the
signature's ascription held, the position is the author's, and replacing it
with `_` would hide a type nobody disputes. Marking those was built first and
measured on the corpus: `twin_clash : &Path -> &Path -> …` came out as
`&Path -> _ -> …`, because a comparison in its body is one of Lattice's gaps.

`Undecided::judgement` walks the definition's own type rather than the
resolved one, so a marked hole is seen at any depth of a binding chain.

Three things are deliberately unchanged:

- **A free hole keeps its `?N`.** `pair left right = (left, right)` is
  `?3 -> ?4 -> (?3, ?4)`. Nothing failed, the two uses of each hole are worth
  seeing, and `_` would say a failure happened.
- **The sidecar.** `.vlt.sig` is read back by the next compile and by
  `--semver`; `judgement_of` still writes what it wrote.
- **`VLT1004`'s *"inferred signature is …"* note** at build prints the
  resolved type.

Over `crates/*/vlt` one definition is marked: `run` in
`voltaic-driver/vlt/remap.vlt`, one of the two files with a standing false
contradiction, where the mark is on the position the contradiction is about.
