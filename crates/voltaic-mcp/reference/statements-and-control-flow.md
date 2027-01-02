# Voltaic reference: 1.6 Statements and control flow

Section `statements-and-control-flow` of the Voltaic language reference, `docs/GRAMMAR.md` §1.6 Statements and control flow. `voltaic_reference` with no `section` lists every section. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

A grade of `PASSTHROUGH` means the Rust construct is written unchanged; `SUGARED` means it is reached through a different spelling, given in the note.

## Constructs that work

| Construct | Grade | Evidence and note |
|---|---|---|
| `let` bindings, `let mut` | `SUGARED` | `examples/expressions.vlt.md` — `x = e`; `let mut` is inferred from use (#518, the row *Borrows and `mut` inferred*), and a written `mut x = e` still builds until #518 retires it |
| Assignment | `SUGARED` | `examples/scope.vlt.md`, `examples/control.vlt.md` — in 4.0, `x = e` from an inner scope over a name bound outside it, and any `place = e` at any depth (#511, doc 140 §5.1); the binding is made `let mut`. A pattern that would assign some names and bind others is `VLT0303`, and the 3.x `:=` is retired (`VLT0118`, `crates/voltaic-cli/tests/ui/retired_colon_equals.vlt.md`). Covers a name, a field, an index, a deref target and Rust's destructuring assignment, the target being a general expression |
| Compound assignment | `SUGARED` | `examples/control.vlt.md` — all ten of `+=`, `-=`, `*=`, `/=`, `%=`, `^=`, `&=`, `\|=`, `<<=`, `>>=`. Shipped in plan 20 and graded here for the first time; the five bitwise forms by issue #20, whose `b ^= 1` was `VLT0102`. `\|=` cannot be read as a guard bar, because a guard's `\|` is followed by its condition and never by `=` |
| Shadowing | `PASSTHROUGH` | `examples/scope.vlt.md` — a same-depth `x = e` over `x`, `rebound`'s `word = word.trim!`, a parameter being at the depth of the body's top level; an inner-scope one is assignment (#511, doc 140 §5.1). Until #511, `examples/control.vlt.md`'s inner `n = 1` inside a nested block over an outer `n` was a shadow. Cited `examples/expressions.vlt.md` until plan 54; that file holds exactly one binding, and nothing in the corpus shadowed anything |
| `if` / `else` | `SUGARED` | `examples/ladder.vlt.md`, `examples/control.vlt.md` — a **ladder**: `\| c = …` rows, each `else if` a further row, and `\| _ = …` the `else` (doc 87 §5.7). It is an expression wherever a value is, and a statement too, where a blank line ends a ladder with no `\| _` row. **Consecutive rows are one ladder; a blank line or another statement separates two** (#621, intended and not diagnosed: `crates/voltaic-cli/tests/run/ladder_adjacency.vlt.md`). Row 99 wave 2 deleted `if` (#32, doc 97 §10.53), regraded 2026-12-07: `if c` is `VLT0118`, whose help spells the ladder. The rows fold into the same node `if` built, so the Rust is an `if`/`else if`/`else` chain. A conditional in argument position is written indented inside the brackets (plan 65); inside a `#{…}` interpolation it cannot be written at all, and `bracketed` calls one instead |
| `if let` | `SUGARED` | `examples/draw_condition.vlt.md` — a ladder row whose condition is a pattern test, `\| e is P = …`. Plan 60 spelled it `if e is P`, moving the test onto `is` with the scrutinee first, and row 99 wave 2 moved `is` into a row when it deleted `if` (#32, regraded 2026-12-07). A single row on a scrutinee is `if let`; two or more on one scrutinee are a `match` (the row below) |
| `let` chains | `SUGARED` | `examples/draw_condition.vlt.md` — the draw arrow in a condition (doc 30) |
| `while`, `while let` | `SUGARED` | `examples/control.vlt.md` (`countdown`) and `examples/draw_condition.vlt.md` (`total`). Written as a `loop` whose first statement leaves, either a row `\| not (c) =` then `break`, or `p = e else break`, which the emitter folds back into `while c` and `while let p = e`. Row 99 wave 2 deleted the keyword (#191), and the old spelling is `VLT0118` |
| `loop` | `SUGARED` | `examples/control.vlt.md` |
| `for` | `SUGARED` | `examples/control.vlt.md` (`count_up`, `nested`) — a cursor, then a `loop` whose first statement is `Some x = it.next! else break`, which the parser folds into `for x in xs`, dropping a trailing `.into_iter!`. `for x in xs` spelled it until row 99 wave 2 deleted the keyword (#32); it is `VLT0118`, and `in` is contextual |
| `break`, `continue`, with value | `PASSTHROUGH` | `examples/control.vlt.md` — `break` and `break v` pass through. Voltaic 4 has no `continue` (#526; the word is retired, `VLT0118`, `crates/voltaic-cli/tests/ui/retired_continue.vlt.md`): the rest of an iteration is written under the row that lets it run |
| Labelled loops and blocks | `SUGARED` | `examples/control.vlt.md` — `'outer loop`, `'label` on a bare block, `break 'label v`. The label is the one capability `do` carried that nothing else provides (plan 55 §1.7), so it outlived the keyword |
| `match` | `SUGARED` | `examples/case.vlt.md` — two or more pattern rows on one scrutinee, `\| e is P = …` then `\| _ = …`, with guards (`\| e is P and g =`). `case … of` spelled it until row 99 wave 2 deleted the keywords (#32); the parser folds the rows into the same node, so rustc still checks exhaustiveness. `case … of` is `VLT0118` |
| Guards | `SUGARED` | `examples/guards.vlt.md`, `examples/case.vlt.md` — a clause's ladder, `tier spend \| spend > 10_000 = …`, and `and g` after a row's pattern test, `\| age is n and n > 65 =`, which is a `match` arm's `if` guard. The `\|` that opens each row is what keeps Rust's or-pattern punctuation unspellable (the row *`\|` or-patterns*). A ladder row's condition splits on `and` (#506) |
| `let … else` | `SUGARED` | `examples/else_tail.vlt.md` — **added 2026-11-14**, row 104 leaf 1; no row existed, though doc 87 §5.6's `else` tail shipped with row 99 wave 2. `Some n = held else` followed by an indented diverging body is `let Some(n) = held else { … };`. The pattern must be **refutable** for the `else` to be reachable at all, which is why §5.6's own example was corrected from a plain binder: `x = held else` compiles with an unreachable tail, and that is a worse document than no example. **#648:** a plain binder followed by `else` and a value on the same line, `n = first word else 1`, is therefore the **value** `else` (`.unwrap_or`) and not a let-else, where it used to be `let n = … else { 1 };` and E0308; `else` followed by a line break, `break`, `return` or a label is still the tail; `else continue` and `else return v` are retired (`VLT0118`, #526; `crates/voltaic-cli/tests/run/else_value_binding.vlt.md`) |
| `return` | `PASSTHROUGH` | `examples/control.vlt.md` — `first_divisor`, which leaves a cursor loop with a value through a labelled block, `break 'found v`: the 4.0 spelling of an early exit (#526, owner ruling of 2026-12-28). The 3.x `return` is retired since 2027-01-01 (`VLT0118`, `crates/voltaic-cli/tests/ui/retired_return.vlt.md`), once the compiler's crates stopped writing it; a value leaving the loop that ends a body is `break v` (`crates/voltaic-cli/tests/run/early_exit.vlt.md`). Regraded at plan 55 leaf 8: `return` is an **early exit** and nothing else. It used to be the only way a branch could produce a value, which plan 55 §1.2 measured at fourteen non-tail uses against two conditional expressions in the same corpus; every body position is an expression now, so `examples/draw_condition.vlt.md`'s `describe` dropped its three |
| A block's value | `SUGARED` | `crates/voltaic-cli/tests/run/statement_tail.vlt.md` — #508, doc 139 §5. A block whose last line is a statement (a binding, an assignment, a nested item, a `loop` left by a plain `break`, a printing macro) is `()`, so a unit body needs no closing `()` line and `main` no `: ()` signature. Lattice types the block; rustc still judges a value returned where `()` is wanted (`crates/voltaic-cli/tests/check/main_returns_value.vlt.md`). `VLT0113` *UnitTail* is retired. A redundant closing `()` line still builds; `migrate4/unit_tail` deletes it, and a `: ()` signature, wherever the Rust stays the same |

## Examples

One program per construct, as cited by the rows above first.

### `examples/scope.vlt.md`

```voltaic
rebound : &str -> usize
rebound word =
  word = word.trim!
  word.len!

summed : &[i64] -> i64
summed xs =
  total = 0
  i     = 0
  loop
    | i >= xs.len! =
      break
    total = total + xs[i]
    i     = i + 1
  seen = 0
  xs.iter!.for_each (x ->
    seen = seen + x)
  counts = vec![0]
  counts[0] = seen
  total + counts[0]

kept : i32
kept =
  n = 1
  inner =
    inner_n = 2
    inner_n * 10
  n + inner

main =
  print "{(rebound "  four ")} {(summed (&[1, 2, 3]))} {kept}"
```

### `examples/ladder.vlt.md`

```voltaic
tier : u64 -> &'static str
tier spend
  | spend > 10_000 = "gold"
  | spend > 1_000  = "silver"
  | _              = "basic"

settled : u64 -> u64
settled n =
  adjusted =
    | n > 5 = n - 5
    | _     = n
  adjusted * 2

named : Option u64 -> &'static str
named held =
  shown =
    | held is Some _n = "some"
    | _               = "none"
  shown

graded : u64 -> u64 -> &'static str
graded spend floor =
  inner =
    | floor > 100 = "high"
    | _           = "low"
  outer =
    | spend > 1_000 = inner
    | _             = "small"
  outer

doubled : u64 -> u64
doubled n = n * 2

reported : u64 -> u64
reported n =
  chosen =
    | n > 100 = 100
    | _       = n
  doubled chosen

main =
  print "{(tier 20_000)} {(tier 5_000)} {(tier 10)}"
  print "{(settled 9)} {(settled 2)}"
  print "{(named (Some 1))} {(named None)}"
  print "{(graded 2_000 500)} {(graded 2_000 1)} {(graded 1 1)}"
  print "{(reported 7)} {(reported 900)}"
```

### `examples/draw_condition.vlt.md`

```voltaic
first_or : Option i32 -> i32 -> i32
first_or (Some v) _ = v
first_or _ fallback = fallback

describe : Option i32 -> &'static str
describe o =
  | o is Some v and v > 2 = "big"
  | o is Some _           = "small"
  | _                     = "nothing"

total : Vec i32 -> i32
total xs =
  stack = xs
  sum   = 0
  loop
    Some v = stack.pop! else break
    sum += v
  sum

halve : Option i32 -> i32
halve o = 'out
  Some v = o else break 'out 0
  v / 2

unwrap_nested : Option (Option i32) -> i32
unwrap_nested o =
  | o is y and y is Some (Some v) = v
  | o is y and y is Some _        = -1
  | _                             = -2

label : Option i32 -> &'static str
label (Some _) = "present"
label _        = "absent"

doubled : Option i32 -> i32
doubled (Some n) = n * 2
doubled _        = 0

main =
  print "{(first_or (Some 7) 0)}"
  print "{(first_or None 5)}"
  print "{(describe (Some 9))}"
  print "{(describe (Some 1))}"
  print "{(describe None)}"
  print "{(total (.to_vec ([1, 2, 3])))}"
  print "{(halve (Some 10))}"
  print "{(halve None)}"
  print "{(unwrap_nested (Some (Some 4)))}"
  print "{(unwrap_nested (Some None))}"
  print "{(unwrap_nested None)}"
  print "{(label (Some 1))}"
  print "{(label None)}"
  print "{(doubled (Some 6))}"
  print "{(doubled None)}"
```

### `examples/else_tail.vlt.md`

```voltaic
summed : Vec u64 -> u64
summed xs =
  rest  = xs
  total = 0
  loop
    Some v = (&mut rest).pop! else break
    total += v
  total

head_if_even : &[u64] -> Option u64
head_if_even xs = 'found
  Some head = xs.first! else break 'found None
  | *head % 2 == 0 = Some $ *head
  | _              = None

labelled : Option u64 -> &'static str
labelled held = 'out
  Some n = held else
    print "nothing to label"
    break 'out "none"
  | n > 10 = "big"
  | _      = "small"

parsed : &str -> u64
parsed text = 'out
  Ok n = (text.parse! : Result u64 _) else break 'out 0
  n

main =
  print "{(summed ([1, 2, 3] : Vec u64))}"
  print "{(.unwrap_or 0 (head_if_even (&[1, 4, 5])))} {(.unwrap_or 0 (head_if_even (&[])))}"
  print "{(labelled (Some 20))} {(labelled (Some 2))} {(labelled None)}"
  print "{(parsed "41")} {(parsed "nope")}"
```

Also cited above, and shown in the section that cites it first: `examples/expressions.vlt.md` (section `lexical-structure`), `examples/control.vlt.md` (section `expressions`), `examples/case.vlt.md` (section `patterns`), `examples/guards.vlt.md` (section `patterns`).
