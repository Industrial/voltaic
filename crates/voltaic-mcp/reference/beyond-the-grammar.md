# Voltaic reference: 1.7 Beyond the grammar

Section `beyond-the-grammar` of the Voltaic language reference, `docs/GRAMMAR.md` §1.7 Beyond the grammar. `voltaic_reference` with no `section` lists every section. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

A grade of `PASSTHROUGH` means the Rust construct is written unchanged; `SUGARED` means it is reached through a different spelling, given in the note.

## Constructs that work

| Construct | Grade | Evidence and note |
|---|---|---|
| `std` and crate paths | `PASSTHROUGH` | `examples/fallible.vlt.md` — any path works, which is what makes the macro gap survivable |
| Error types and conversions | `SUGARED` | **Batch 10 retires** `errors` (#522), as `VLT0118`. `examples/errors.vlt.md`, `examples/error_data.vlt.md`, `crates/voltaic-cli/tests/run/error_from.vlt.md` — 4.0 (#522, doc 141 §3): `errors` merges into `data`, a message-carrying variant taking the contextual `from` before its one field to emit `impl From<T>` (`from` without exactly one field is `VLT0147`); `errors` still builds in the window. In 3.x: a `data` whose variants carry a trailing string literal is an error type (row 99 wave 5, doc 86 §4.4); the `errors` keyword, the one declaration that emits more than one Rust item, still parses in 3.0 and stays a keyword: wave 4 (#289, shipped) settled on 39 keywords, not eleven, and #320 took it to 38 (`docs/DECLINED.md`) |
| Tests | `SUGARED` | `examples/testing.vlt.md` — `test "name"`, gathered into one `#[cfg(test)]` module per file |
| User-declared effects | `SUGARED` | `examples/effects.vlt.md` — **added 2026-12-15** (#135, doc 114). **Rust has no effect handlers**, and a tail-resumptive one needs none: an effect is a parameterless `class` whose receiver members are its operations, called by their bare names (`log message`); a handler is any value of a type with an instance of it, and `with h` runs the code indented below it under that handler. No keyword is added, and a `with` followed by a name and `=` is still the callback bind. Lattice infers the effects each top-level function needs, a capability set beside the row and never a member of it (`voltaic sig` prints `! io needs Log`), and the driver threads each one as a generic parameter, `&impl Log`, or `&mut impl Tally` when an operation takes `&mut Self`. A constructor or record handler is bound once, a local is lent in place, and the innermost handler wins. Each lowering compiles to the same optimised IR as the capability passed by hand (`benchmarks/pairs/effect_handler.vlt.md`, `benchmarks/pairs/effect_state.vlt.md`). A call with nothing to handle it in `main`, a member, a test or a constant, or a needing function used as a value, is `VLT0709` (`crates/voltaic-cli/tests/ui/effect_unhandled.vlt.md`); a handler whose type has no effect instance is `VLT0710` (`crates/voltaic-cli/tests/ui/effect_handler_shape.vlt.md`). One-shot handlers wait for #54 (#549); multi-shot stays declined (`docs/DECLINED.md`) |
| One-shot effects and `resume` | `SUGARED` | `crates/voltaic-cli/tests/run/one_shot_effect.vlt.md` — #549, doc 125 §9, the one-shot half of user-declared effects. In a row of a resumable `do` (#54), `x <- op request` on an effect's operation **suspends**: the frame is a variant of the state `enum` holding the live values and the request, and the operation's signature gives the request's type and the answer's. `resume frame answer` is `frame.resume(answer)`, which consumes the frame, binds `x` and runs to the next bind; `frame.pending ()` is the request while it waits. `resume` is contextual: a keyword only heading two arguments, in a file with a resumable instance and no top-level `resume`. Resuming one name twice with no rebinding between is `VLT0189` (`crates/voltaic-cli/tests/ui/resume_twice.vlt.md`), which rustc cannot report when the enum derives `Copy`; a borrow live across a suspension, or a borrowed request, is `VLT0134` (`crates/voltaic-cli/tests/ui/suspend_borrow.vlt.md`); operations of two shapes in one `do` are `VLT0186`. Multi-shot stays declined |
| Refined parameters | `SUGARED` | `tests/refine/refined_caller.vlt.md` — **added 2026-12-07** (#36), row 97 having shipped the surface with no row here. **Rust has no refinement types**: `head (xs where len > 0) = xs[0]` emits `fn head(xs: &[i64]) -> i64` with the predicate gone. **The subject is implied** (#554, on #321 row 11c; `tests/refine/implied_subject.vlt.md`): inside a parameter's `where`, a bare lower-case name that is not a parameter of the equation and is not applied as a function is a member of the refined parameter, so `len` is `xs.len`; the parser rewrites it as it reads the head (`voltaic_ast::imply_subject`), so no later stage sees the difference. The older spelling that names the parameter, `(xs where xs.len > 0)`, still parses to the same tree; `voltaic fmt` prints the implied form and `voltaic migrate` therefore rewrites old to new. A `data`'s refinement keeps `it.0` (its one field is unnamed, and a bare `0` is a literal) and a postcondition keeps `result`, which opens its clause. The erasure identity: `crates/voltaic-cli/tests/refine.rs` builds each program with and without its refinements and asserts the two `.vrs` are byte-identical. The predicate is a proof obligation on every caller, discharged by Z3 over QF_LIA plus `.len` (doc 95), widened by #134 to uninterpreted functions (§10.15), measures (§10.16) and, for a predicate with a bit operation or a `wrapping_` method, QF_BV at the parameters' width (`tests/refine/bitwise.vlt.md`, §10.17); a caller's own refinement is a hypothesis, so the obligation moves to its callers. A predicate outside the fragment is `VLT0801`, a solver `unknown` (or no solver) `VLT0802`, and a call that does not establish the predicate, or a refined function used other than as a direct call, `VLT0803` (the `refinement_*` cases under `crates/voltaic-cli/tests/ui/`). Staged in `tests/refine/` rather than `examples/`, because building it needs Z3. **Experimental since 2026-12-21** (#500, doc 134 §6): the proof is over unbounded integers, so it does not account for overflow |
| Refined types at the boundary | `SUGARED` | `tests/refine/checked_port.vlt.md` — **added 2026-12-12** (#52). A `data` with one unnamed field states its predicate after `where`, about the field as `it.0`, and names the function that checks a value at run time: `@voltaic::refine check = Port::parse` above `data Port u16 where it.0 >= 1 && it.0 <= 49151`. The attribute and the `where` emit nothing (`struct Port(u16);`); the check is the author's own function, which must return `Option Port` or `Result Port _`. Every construction `Port e` is proved like a call to a refined function, and the predicate holds of `p` on the `Some` / `Ok` branch of a call to the check, as `\| Port::parse s is Some p =` or `(Some p) = Port::parse s else …`. A refined type with no check, a check with no predicate, a check returning anything else or a type with more than one field is `VLT0804`; a construction not proved is `VLT0803`. The sidecar publishes `Port refines it.0 >= 1 and it.0 <= 49151 by Port::parse`. The one exception to erasure (doc 95 §10.13, `docs/DECLINED.md`) |
| Refinement measures | `SUGARED` | `tests/refine/measured.vlt.md` — **added 2026-12-15** (#134). `@voltaic::measure` above a function of one `data` parameter, with one equation per constructor, recursion only on a field the equation binds, and an integer or `bool` result, lets a refinement name it: `top (s where depth s > 0)`. The attribute emits `#[allow(dead_code)]`, because a measure is often named only in erased predicates; the function is otherwise ordinary Rust. The solver sees the measure as an uninterpreted function plus its equation at each constructor term of the query, so a value built as `Push 1 (Box::new Empty)` or matched as `Push _ rest` is understood and no quantifier is sent. A measure failing the check is `VLT0801` (`crates/voltaic-cli/tests/ui/refinement_measure_not_structural.vlt.md`). Doc 95 §10.16 |
| Postconditions | `SUGARED` | `tests/refine/withdraw.vlt.md` — **added 2026-12-15** (#155), on the owner's rulings of 2026-12-09 and 2026-12-12. A refinement on the result type names the result with a contextual `result`: `withdraw : u64 -> u64 -> u64 where result <= balance` emits `fn withdraw(balance: u64, amount: u64) -> u64` with the predicate gone. The solver proves it at every result of the function (each tail, through branches, rows and arms, and each `return`) from the hypotheses there; a parameter with an unsigned written type is at least `0`. A precondition is a refined parameter; there is no `requires`. A postcondition may mention `result` and the parameters, and naming a `&mut` parameter is `VLT0801`, since there is no `old`. A result not proved is `VLT0803` (`contract_unproved.vlt`), or `VLT0802` if the solver does not answer. `@checked` above the function turns what cannot be proved into an `assert!` instead, at entry for a precondition some call does not establish and at the exit for a result, and adds `panic` to the row (`tests/refine/checked_contract.vlt.md`); `@checked` with no contract is `VLT0804`. The sidecar publishes `withdraw requires …` and `withdraw ensures …` per conjunct, and `sig --semver` calls a stronger precondition or a weaker postcondition breaking. A caller learns the postcondition (#555, `tests/refine/caller_learns.vlt.md`): after `left = withdraw total cost` the solver holds `left <= total`, when every argument the postcondition names is a name or a literal, and from another file through the callee's `ensures` lines (doc 95 §10.19). The second exception to erasure (doc 95 §10.14, `docs/DECLINED.md`) |

## Examples

One program per construct, as cited by the rows above first.

### `examples/errors.vlt.md`

```voltaic
errors ConfigError
  Missing String                         "missing key: {0}"
  Invalid String u32                     "invalid value {0} at line {1}"
  Closed                                 "closed"
  from std::num::ParseIntError as Parse  "not a number: {0}"

retries : &str -> Result u32 ConfigError
retries raw = Ok n
  where
    n = raw.parse ()

describe : &ConfigError -> String
describe e = e.to_string ()

main : ()
main =
  println! \-> "{(describe (&Missing (String::from "retries")))}"
  println! \-> "{(describe (&ConfigError::Invalid (String::from "x") 7))}"
  println! \-> "{(describe (&ConfigError::Closed))}"
  println! \-> "{(.is_ok (retries "12"))}"
  println! \-> "{(.is_err (retries "nope"))}"
  ()
```

### `examples/testing.vlt.md`

```voltaic
add : i32 -> i32 -> i32
add a b = a + b

halve : i32 -> Option i32
halve n
  | n % 2 == 0 = Some $ n / 2
  | _          = None

main : ()
main =
  println! \-> "{(add 1 2)}"
  println! \-> "{(.is_some (halve 4))}"
  ()

test "adds two numbers"
  assert! \-> add 1 2 == 3

test "rejects an odd input"
  assert! \-> (halve 3).is_none ()

test "halves, evenly"
  assert! \-> halve 4 == Some 2

test "halves evenly"
  assert! \-> halve 8 == Some 4
```

### `examples/effects.vlt.md`

```voltaic
class Log
  log : &Self -> String -> ()

class Tally
  bump : &mut Self -> u32 -> ()

data Console = Console

data Prefixed
  prefix String

data Counter
  total u32

log (c Console) message = println! \-> "{message}"

log (p Prefixed) message = println! \-> "{p.prefix}{message}"

bump (c Counter) n =
  c.total += n
  ()

greet : String -> ()
greet name = log $ format! \-> "hello {name}"

visit : String -> ()
visit name =
  greet $ name.clone ()
  bump 1
  log $ format! \-> "bye {name}"
  ()

visits : &[String] -> ()
visits names =
  mut it = names.iter ()
  loop
    Some name = it.next () else break
    visit $ name.clone ()
  ()

shout : String -> ()
shout name =
  with Prefixed {
    prefix = "!! ".to_string (),
  }
    greet name
    ()

main : ()
main =
  mut counter = Counter {
    total = 0,
  }
  names = ["ada".to_string (), "alan".to_string ()]
  with Console
    with counter
      visits $ &names
      shout $ "grace".to_string ()
  println! \-> "{counter.total} visits"
  ()
```

Also cited above, and shown in the section that cites it first: `examples/fallible.vlt.md` (section `expressions`).
