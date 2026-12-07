//! Doc 18 §3's third and fourth positions for `<-` — a pattern test in a
//! condition and in a guard — plus doc 03 §7.1's `guard`. Plan 22.
//!
//! `<-` reads the same way everywhere, and in a condition it is doc 03 §5.5's
//! `is` with the operands in Haskell's order. Rust's `let` puts the pattern on
//! the left too, so the lowering reorders nothing.

use voltaic_emit::emit;
use voltaic_parser::parse_source;

fn vrs(src: &str) -> String {
  emit(&parse_source(src).expect("should parse"))
}

/// The body of `fn main`, dedented, so an assertion reads as the statements it
/// is about rather than as a whole file.
fn body(src: &str) -> String {
  // Plan 55 §1.6 requires a `()`-returning body to end in `()`, so the wrapper
  // writes one, and the emitter drops a bare unit tail — these assertions are
  // about `src`.
  let out = vrs(&format!("main : ()\nmain =\n{src}  ()\n"));
  let lines: Vec<&str> = out
    .lines()
    .skip(1)
    .take_while(|l| *l != "}")
    .map(|l| l.strip_prefix("    ").unwrap_or(l))
    .collect();
  assert_ne!(
    lines.last(),
    Some(&"();"),
    "the unit tail is not emitted: {out}"
  );
  lines.join("\n")
}

// --- §5.1: a pattern test in an `if` --------------------------------------

#[test]
fn a_pattern_test_in_an_if_emits_if_let() {
  assert_eq!(
    body("  | x is Some v =\n    println! \\-> \"#{v}\"\n"),
    "if let Some(v) = x {\n    println!(\"{v}\");\n}"
  );
}

/// The pattern is on the **left** in both languages, so nothing is reordered —
/// which is why doc 18 §3.1 could replace `is` without touching the lowering.
#[test]
fn the_pattern_stays_on_the_left() {
  let out = body("  | read p is Ok raw =\n    println! \\-> \"#{raw}\"\n");
  assert!(out.starts_with("if let Ok(raw) = read(p) {"), "{out}");
}

// --- §5.2: let-chains -----------------------------------------------------

/// **One** condition with two operands, flat, as Rust's own is. Lowered as two
/// nested `if`s it behaves identically until an `else` is attached and
/// differently from then on — doc 02 §5.2's failure mode with a delay fuse.
///
/// rustfmt breaks this chain across lines regardless of width — see
/// `condition_head` for the shape rule and the seven cases it was bisected
/// from. The chain is still **one** condition; only its layout is vertical.
#[test]
fn a_let_chain_is_one_flat_condition() {
  assert_eq!(
    body("  | x is Some v && v > 2 =\n    println! \\-> \"#{v}\"\n"),
    "if let Some(v) = x\n    && v > 2\n{\n    println!(\"{v}\");\n}"
  );
}

/// The chain's `else` belongs to the whole chain, which is the thing a nested
/// lowering gets wrong. With a `_` row the rows test one scrutinee, so they are
/// a `match` (plan 99 wave 2, Industrial/voltaic#32) and the rest of the chain
/// is the arm's guard: a failed `v > 2` still reaches the `_` arm.
#[test]
fn a_let_chain_takes_an_else() {
  assert_eq!(
    body(
      "  | x is Some v && v > 2 =\n    println! \\-> \"#{v}\"\n  | _ =\n    println! \\-> \"#{0}\"\n"
    ),
    "match x {\n    Some(v) if v > 2 => println!(\"{v}\"),\n    _ => println!(\"{}\", 0),\n};"
  );
}

/// Three operands, and a pattern test that is not the first — both legal Rust,
/// so both are read.
#[test]
fn a_chain_may_hold_a_pattern_test_anywhere() {
  assert_eq!(
    body("  | n > 0 && x is Some v && v > n =\n    println! \\-> \"#{v}\"\n"),
    "if n > 0\n    && let Some(v) = x\n    && v > n\n{\n    println!(\"{v}\");\n}"
  );
}

/// The one chain shape rustfmt keeps on a single line: exactly two operands
/// with the `let` second. Asserted because it is a shape rule and not a width
/// one, so nothing else would catch its loss.
#[test]
fn a_two_operand_chain_with_the_let_last_stays_on_one_line() {
  assert_eq!(
    body("  | n > 0 && x is Some v =\n    println! \\-> \"#{v}\"\n"),
    "if n > 0 && let Some(v) = x {\n    println!(\"{v}\");\n}"
  );
}

// --- §5.3 and §5.4: `while let`, folded from `loop` -------------------------

/// Row 99 wave 2 deleted `while` (#191). A `loop` whose first statement is a
/// binding with a bare `else break` tail is Rust's `while let`, and the emitter
/// writes it that way.
#[test]
fn a_loop_that_opens_with_an_else_break_binding_emits_while_let() {
  assert_eq!(
    body("  loop\n    Some v = .pop stack else break\n    println! \\-> \"#{v}\"\n"),
    "while let Some(v) = stack.pop() {\n    println!(\"{v}\");\n}"
  );
}

/// `while q is Some v && v > 0` was a let chain. The fold reads one binding, so
/// the chain's second operand becomes the loop's second exit. That is the same
/// program, and the Rust says so in two statements rather than one condition.
#[test]
fn a_let_chain_becomes_a_binding_and_an_exit() {
  let out = body(
    "  loop\n    Some v = q else break\n    | !(v > 0) =\n      break\n    println! \\-> \"#{v}\"\n",
  );
  assert!(
    out.starts_with("while let Some(v) = q {\n    if !(v > 0) {\n        break;\n    }"),
    "{out}"
  );
}

// --- §5.7: `until`, retired ------------------------------------------------

/// Row 99 wave 2 deleted `until`, which collapses two tests into one.
///
/// They used to assert opposite halves of a decline: `until c` lowered to
/// `while !(c)`, a pattern test cannot be negated, and the nearest Rust —
/// `while !matches!(x, Some(_))` — **binds nothing**, so plan 22 §1.3 reported
/// `VLT0107` rather than lowering to something plausible. An ordinary `until`
/// was untouched, because the decline was about the pattern and not the keyword.
///
/// That asymmetry is the construct's epitaph and the reason it is worth
/// recording here: `until` declined a pattern test while `while` accepts one, so
/// the keyword meant as sugar for `while` could do strictly less than it. Both
/// cases now get the same answer, which is that the keyword is gone — and
/// `VLT0107` went with it.
#[test]
fn until_is_retired_whether_or_not_it_holds_a_pattern() {
  for source in [
    "main : ()\nmain =\n  until x is Some v\n    println! \\-> \"#{v}\"\n",
    "main : ()\nmain =\n  mut n = 0\n  until n > 5\n    n += 1\n  ()\n",
  ] {
    let failure = parse_source(source).expect_err("`until` is retired");
    let voltaic_parser::ParseFailure::Parse(errors) = failure else {
      panic!("expected a parse failure, not a lex one");
    };
    assert!(
      errors
        .iter()
        .any(|e| e.code == voltaic_diag::Code::RetiredSpelling),
      "{errors:?}"
    );
  }
}

// --- §5.5: let-else, which `guard` spelled until row 99 wave 2 ----------------

/// Doc 03 §7.1's lowering, character for character, now spelled as a binding
/// with an `else` tail. The `;` after the closing brace is required: let-else
/// is a `let` statement.
#[test]
fn an_else_tail_emits_let_else() {
  assert_eq!(
    body("  Ok raw = read p else\n    return 0\n"),
    "let Ok(raw) = read(p) else {\n    return 0;\n};"
  );
}

/// Any diverging else branch, because the else body is a statement block like
/// any other and rustc is what insists it diverges.
#[test]
fn an_else_tail_takes_any_diverging_form() {
  for (vlt, want) in [
    ("return 0", "return 0;"),
    ("break", "break;"),
    ("continue", "continue;"),
    ("panic! \\-> \"no\"", "panic!(\"no\");"),
  ] {
    let out = body(&format!("  Some v = o else\n    {vlt}\n"));
    assert_eq!(
      out,
      format!("let Some(v) = o else {{\n    {want}\n}};"),
      "{vlt}"
    );
  }
}

// Row 99 wave 2 deleted `guard`; `tests/ui/retired_guard.vlt` pins the
// retired spelling's `VLT0118` and that `guard` is an ordinary name again.

// --- §5.6: an arm guard ----------------------------------------------------

/// `if let` inside a match guard — `if_let_guard`, stable as of rustc 1.97.1
/// and **verified** before the leaf was written (plan 22 §1.5), because a plan
/// that promises an unstable lowering cannot ship.
#[test]
fn an_arm_guard_may_be_a_pattern_test() {
  let out = vrs("f : Option<i32> -> i32\nf o =\n  | o is y && y is Some v = v\n  | _ = 0\n");
  assert!(out.contains("y if let Some(v) = y => v,"), "{out}");
}

/// An ordinary expression guard is untouched.
#[test]
fn an_expression_arm_guard_still_works() {
  let out = vrs("f : i32 -> i32\nf n =\n  | n is m && m > 0 = m\n  | _ = 0\n");
  assert!(out.contains("m if m > 0 => m,"), "{out}");
}

// --- the `if` expression ---------------------------------------------------

/// A pattern test in an `if` used as a **value**.
///
/// Written `t = if o is Some _ then "yes" else "no"` until plan 55 leaf 7
/// retired `then`, and the asserted Rust is unchanged: `holds_a_pattern_test`
/// stopped its scan at `then` and now stops at the line break, which is
/// where the condition ended either way. A pattern row and a `_` row test one
/// scrutinee, so the value is a `match` since plan 99 wave 2 deleted `case`.
#[test]
fn the_if_expression_takes_a_pattern_test() {
  assert_eq!(
    body("  t =\n    | o is Some _ =\n      \"yes\"\n    | _ =\n      \"no\"\n"),
    "let t = match o {\n    Some(_) => \"yes\",\n    _ => \"no\",\n};"
  );
}

// --- criterion 8: the old path is unchanged -------------------------------

/// A condition with no `<-` is parsed by one `parse_expr` call and emits
/// exactly what plan 20 emitted. This is not an optimisation: parsing
/// operand-wise changes what the precedence climber sees, and `a && b || c` as
/// a chain of two operands would leave `|| c` unread.
#[test]
fn a_pattern_free_condition_is_unchanged() {
  for (vlt, want) in [
    ("| n > 0 =", "if n > 0 {"),
    ("| a && b =", "if a && b {"),
    ("| a && b || c =", "if a && b || c {"),
    ("| a || b && c =", "if a || b && c {"),
    (
      "loop\n    | !(a && b || c) =\n      break",
      "while a && b || c {",
    ),
  ] {
    // A literal rather than an interpolation: this is a `format!` string, and
    // `#{1}` inside one is Rust's positional argument. What the body prints
    // is incidental — the assertion is about the condition above it.
    let out = body(&format!("  {vlt}\n    println! \\-> \"one\"\n"));
    assert!(out.starts_with(want), "{vlt} gave {out}");
  }
}

/// A `<-` inside `[ … ]` is doc 18 §3's **fourth** position — a comprehension
/// generator — so a condition holding one is an ordinary expression condition
/// and must stay one. This is why the lookahead counts brackets.
#[test]
fn a_comprehension_in_a_condition_is_not_a_pattern_test() {
  let out = body("  | .len ([ c | c in cs ]) > 0 =\n    println! \\-> \"#{1}\"\n");
  assert!(out.starts_with("if "), "{out}");
  assert!(!out.contains("if let ="), "{out}");
}

// --- the pattern form itself ----------------------------------------------

/// `Pattern::Apply` — the tuple-variant form. No row owned it; plan 22 §10
/// records why it landed here.
#[test]
fn a_constructor_pattern_applies_by_juxtaposition() {
  for (vlt, want) in [
    ("Some v", "Some(v)"),
    ("Ok raw", "Ok(raw)"),
    ("Some 0", "Some(0)"),
    ("Some _", "Some(_)"),
    ("Some (Some v)", "Some(Some(v))"),
    ("Event::Close d", "Event::Close(d)"),
  ] {
    let out = body(&format!("  | x is {vlt} =\n    println! \\-> \"one\"\n"));
    assert!(out.starts_with(&format!("if let {want} = x {{")), "{out}");
  }
}

/// A **nullary** constructor stays a `Binding`, emitting the bare path.
/// Emitting `Close()` for a unit variant would be wrong, so the two cases stay
/// distinct — and doc 18 §2.4's `use T::*;` is what makes the bare path
/// resolve.
#[test]
fn a_nullary_constructor_emits_no_parentheses() {
  let out = body("  | e is Close =\n    println! \\-> \"#{1}\"\n");
  assert!(out.starts_with("if let Close = e {"), "{out}");
}

/// Juxtaposition in an equation's **row** is ambiguous — `f Some v` could be
/// `f (Some v)` or three patterns — so parentheses are required there, as in
/// Haskell.
#[test]
fn a_row_takes_a_parenthesised_constructor_pattern() {
  let out = vrs("depth : Option<i32> -> i32\ndepth (Some n) = n\ndepth _ = 0\n");
  assert!(out.contains("Some(n) => n,"), "{out}");
}

/// Alternation composes with application, so `Some 0 or None` alternates two
/// patterns and not four.
#[test]
fn alternation_composes_with_application() {
  let out = vrs("f : Option<i32> -> i32\nf o =\n  | o is Some 0 or None = 0\n  | _ = 1\n");
  assert!(out.contains("Some(0) | None => 0,"), "{out}");
}
