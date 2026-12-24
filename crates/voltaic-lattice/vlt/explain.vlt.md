# Explaining a constraint

Every constraint in the store remembers the constraint that caused it, so a type can be
explained by walking that chain back to the source position that started it. This
module turns the chain into the steps `voltaic explain` prints, and words the
obligation a diagnostic says was contradicted. Why every solver choice must be
printable is [doc 86 §8.1](<../../../docs/86 - Voltaic 2.md#81-every-solver-choice-is-printable>);
provenance is [doc 92 §1.3](<../../../docs/92 - 94 - The Lattice Crate.md#13-provenance-is-a-correctness-requirement-not-a-debug-feature>).

```voltaic
import crate::constraint::Obligation
import crate::store::Store
```

A `Step` is one link of the chain: its depth, counting down to the root at one, the
phrasing of its reason, a summary of its obligation, and its span.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Step
  pub depth    usize
  pub phrasing String
  pub summary  String
  pub span     voltaic_ast::Span
```

`steps` walks the chain from a constraint's index, newest first.

```voltaic
pub steps : usize -> &Store -> Vec Step
steps index store =
  walked    = store.chain_indices index
  mut found = Vec::new ()
  total     = walked.len ()
  mut it = walked.iter ().copied ().enumerate ()
  loop
    Some pair = it.next () else break
    | store.at pair.1 is Some held = found.push (Step {
      depth = total - pair.0,
      phrasing = held.provenance.reason.phrasing (),
      summary = summarise $ &held.obligation,
      span = held.provenance.span,
    })
  found
```

`explain` gives one line per step with byte offsets, and `rendered` two lines per step,
numbered, with the line and column in the source.

```voltaic
pub explain : usize -> &Store -> String
explain index store =
  walked = steps index store
  | walked.is_empty () =
    return "no constraint at that index".to_string ()
  mut out = String::new ()
  mut it = walked.iter ()
  loop
    Some step = it.next () else break
    out.push_str (&format! \-> "{step.phrasing} at {step.span.0}..{step.span.1}\n")
  out

pub rendered : usize -> &Store -> &str -> String
rendered index store source =
  walked = steps index store
  | walked.is_empty () =
    return "no constraint at that index\n".to_string ()
  mut out = String::new ()
  mut it = walked.iter ()
  loop
    Some step = it.next () else break
    at = voltaic_diag::line_col source step.span.0
    out.push_str (&format! \-> "{step.depth}. {step.phrasing}\n   {at.0}:{at.1}  {step.summary}\n")
  out
```

`summarise` words each kind of obligation as a sentence about its types.
`contradicted` is the wording a diagnostic uses: a written obligation is summarised as
it stands, and an inferred one adds the two types that could not be made one. The
tests after them pin the wording and the order of the steps.

```voltaic
pub summarise : &Obligation -> String
summarise obligation =
  | obligation is Obligation::Unify { left, right, .. }                  = format! \-> "{left} must equal {right}"
  | obligation is Obligation::Member { recv, name, result, .. }          = format! \-> "{recv} must have `{name}` of type {result}"
  | obligation is Obligation::Callable { callee, args, result, .. }      = format! \-> "{callee} must be callable with {(.len args)} argument(s), returning {result}"
  | obligation is Obligation::Payload { recv, shape, field, result, .. } = format! \-> "{recv}, if it is {shape}, must hold {field} as {result}"
  | obligation is Obligation::Arithmetic { lhs, rhs, result, .. }        = format! \-> "{lhs} and {rhs} must be one type, read through a reference for a primitive number, giving {result}"
  | obligation is Obligation::Element { collection, element, .. }        = format! \-> "a draw from {collection} must be {element}"
  | obligation is Obligation::Measured { lhs, rhs, result, .. }          = format! \-> "{lhs} and {rhs} combine by their units, giving {result}"

pub contradicted : &Obligation -> &crate::unify::Mismatch -> String
contradicted obligation mismatch =
  | obligation.is_written () = summarise obligation
  | _                        = format! \-> "{(summarise obligation)}, which needs {mismatch.left} and {mismatch.right} to be one type"

test "explaining an unknown index says so rather than panicking"
  s = Store::new ()
  assert! \-> (explain 0 $ &s).contains "no constraint"

test "rendering an unknown index says so rather than panicking"
  s = Store::new ()
  assert! \-> (rendered 0 (&s) "").contains "no constraint"

test "an explanation names one line per step, newest first"
  mut s = Store::new ()
  root = s.require (Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "u64",
  }) (0, 3) crate::reason::Reason::LiteralKind
  leaf = s.require_from root (Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "u64",
  }) (9, 12) crate::reason::Reason::ReturnPosition
  shown = explain leaf $ &s
  lines = shown.lines ().collect () : Vec (&str)
  assert_eq! \-> lines.len () \-> 2
  assert! \-> lines[0].contains "returned from here" \-> "{shown}"
  assert! \-> lines[1].contains "literal" \-> "{shown}"

test "a step's depth counts down to the root, so the root is one"
  mut s = Store::new ()
  root = s.require (Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "u64",
  }) (0, 3) crate::reason::Reason::LiteralKind
  leaf = s.require_from root (Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "bool",
  }) (9, 12) crate::reason::Reason::ReturnPosition
  walked = steps leaf $ &s
  assert_eq! \-> walked.len () \-> 2
  assert_eq! \-> walked[0].depth \-> 2
  assert_eq! \-> walked[1].depth \-> 1 \-> "the root is step one however deep the chain is"

test "a rendered chain gives line and column rather than byte offsets"
  source = "a : u64\na = 1\nb = a\n"
  mut s  = Store::new ()
  root = s.require (Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "u64",
  }) (8, 9) crate::reason::Reason::LiteralKind
  leaf = s.require_from root (Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "bool",
  }) (14, 15) crate::reason::Reason::ReturnPosition
  shown = rendered leaf (&s) source
  assert! \-> shown.contains "3:1" \-> "{shown}"
  assert! \-> shown.contains "2:1" \-> "{shown}"
  assert! \-> shown.contains "u64 must equal bool" \-> "{shown}"

test "a rendered step carries its phrasing and its obligation on separate lines"
  mut s = Store::new ()
  at = s.require (Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "bool",
  }) (0, 3) crate::reason::Reason::Ascribed
  shown = rendered at (&s) "ab\n"
  lines = shown.lines ().collect () : Vec (&str)
  assert_eq! \-> lines.len () \-> 2
  assert_eq! \-> lines[0] \-> "1. pinned by an ascription"
  assert! \-> lines[1].contains "must equal" \-> "{shown}"

test "a call argument's step says which argument"
  mut s = Store::new ()
  at = s.require (Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "bool",
  }) (0, 3) (crate::reason::Reason::CallArgument 1)
  walked = steps at $ &s
  assert_eq! \-> walked[0].phrasing \-> "passed as argument 2 here"

test "a unify obligation summarises as an equality"
  o = Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "bool",
  }
  assert_eq! \-> summarise $ &o \-> "u64 must equal bool"

test "a member obligation names the member"
  o = Obligation::Member {
    recv = crate::ty::Ty::named "Cursor",
    name = "pos".to_string (),
    args = Vec::new (),
    result = crate::ty::Ty::named "usize",
  }
  assert! \-> (summarise $ &o).contains "`pos`" \-> "{(summarise (&o))}"

test "a callable obligation counts its arguments"
  o = Obligation::Callable {
    callee = crate::ty::Ty::named "fib",
    args = vec! \-> crate::ty::Ty::named "u64",
    result = crate::ty::Ty::named "u64",
  }
  assert! \-> (summarise $ &o).contains "1 argument" \-> "{(summarise (&o))}"
```
