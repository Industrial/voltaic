//! A statement-form `do` at a function's tail emits as the hand-written `?`
//! form: each `p <- e` row a `let p = e?;`, a bare `<- e` row an `e?;`, and
//! the `do`'s last row the function's tail — no closure.
//!
//! Plan 105 leaf-emit-statement (`docs/103 - 105 - Specialised Classes.md`
//! §4). The parser builds every plain `do` as `DoForm::Unresolved`, and
//! choosing the statement form is the driver's `specialise` pass, so these
//! tests stand in for it: they set `DoForm::Statement` on each clause's tail
//! `do` and hand the program to the emitter.
//!
//! Every fixture is a file under `tests/statement_do/` with its expected
//! `.vrs` beside it. `VOLTAIC_UPDATE=1` rewrites the expectations and then
//! fails, so a changed expectation is always reviewed.

use std::path::PathBuf;

use voltaic_ast::{ClauseBody, DoForm, Expr, Item, Program};
use voltaic_emit::emit;
use voltaic_parser::parse_source;

fn fixture(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/statement_do")
    .join(name)
}

fn parsed(name: &str) -> Program {
  let path = fixture(&format!("{name}.vlt.md"));
  let text = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  let source = code_of(&text);
  parse_source(&source).expect("the fixture should parse")
}

/// Marks every function clause's tail `do` as statement form, which is what
/// `specialise` does for a `do` at a function body's tail whose declared
/// return head is the instance's constructor.
fn specialised(name: &str) -> Program {
  let mut program = parsed(name);
  let mut marked = 0;
  for item in &mut program.items {
    let Item::Fn(f) = item else { continue };
    for clause in &mut f.clauses {
      let ClauseBody::Plain(block) = &mut clause.body else {
        continue;
      };
      if let Some(Expr::Do { form, .. }) = block.stmts.last_mut().map(|s| &mut s.expr) {
        *form = DoForm::Statement;
        marked += 1;
      }
    }
  }
  assert!(marked > 0, "{name}.vlt.md has no `do` at a clause's tail");
  program
}

fn matches_expectation(name: &str) -> String {
  let actual = emit(&specialised(name));
  let expected_path = fixture(&format!("{name}.vrs"));
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&expected_path, &actual).expect("should write the expectation");
    panic!(
      "rewrote {} — review the diff rather than absorbing it",
      expected_path.display()
    );
  }
  let expected = std::fs::read_to_string(&expected_path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", expected_path.display()));
  assert_eq!(
    actual, expected,
    "{name}.vlt.md's statement-form Rust changed"
  );
  actual
}

#[test]
fn both_emits_one_let_per_row_and_the_tail() {
  let rust = matches_expectation("both");
  assert!(rust.contains("let a = ma?;"), "{rust}");
  assert!(rust.contains("let b = mb?;"), "{rust}");
}

#[test]
fn a_bare_row_and_an_ordinary_binding_sit_between_the_rows() {
  let rust = matches_expectation("rows");
  assert!(rust.contains("check(a)?;"), "{rust}");
  assert!(rust.contains("let total = a + base;"), "{rust}");
  assert!(rust.contains("// every row binds through `?`"), "{rust}");
}

/// Doc 80-86 §1.5: a row that is neither the last nor a `<-` binding is `>>`,
/// which the closure form writes as `g.and_then(move |_| …)`. The statement
/// form must bind it too — `g?;`, never a bare `g;` that discards a `None` —
/// while a `name = value` row stays an ordinary `let`.
#[test]
fn a_bare_row_binds_with_a_question_mark() {
  let rust = matches_expectation("bare_row");
  assert!(rust.contains("    g?;\n"), "{rust}");
  assert!(rust.contains("    check(a)?;\n"), "{rust}");
  assert!(rust.contains("let total = a + 1;"), "{rust}");
  assert!(!rust.contains("    g;\n"), "{rust}");
}

/// A `loop` row whose `break` carries a value has that value, so it binds
/// like any other row — `(loop { … })?;`, parenthesised because a bare
/// `loop { … }?` is a statement Rust types as `()`. A `loop` that only
/// `break`s with no value, or whose valued `break` names an inner loop,
/// stays an ordinary statement.
#[test]
fn a_loop_row_with_a_valued_break_binds() {
  let rust = matches_expectation("loop_row");
  assert_eq!(rust.matches("})?;").count(), 2, "{rust}");
  assert!(rust.contains("    (loop {\n"), "{rust}");
  assert!(rust.contains("    ('outer: loop {\n"), "{rust}");
  assert!(rust.contains("    loop {\n        spins += 1;"), "{rust}");
}

#[test]
fn a_clause_whose_body_is_a_do_emits_it_in_its_arm() {
  let rust = matches_expectation("clauses");
  assert!(rust.contains("let a = m?;"), "{rust}");
}

/// The statement form is the hand-written Rust, not a closure in disguise.
#[test]
fn no_closure_and_no_await_is_emitted() {
  for name in ["both", "rows", "clauses"] {
    let rust = emit(&specialised(name));
    for absent in ["||", "and_then", ".await"] {
      assert!(!rust.contains(absent), "{name}: `{absent}` in\n{rust}");
    }
  }
}

/// `?` is scoped to the `do`'s rows: a `<-` in the next function means
/// `await` again, because `BindScope` restores the mode it replaced.
#[test]
fn the_question_mode_ends_with_the_do() {
  let rust = matches_expectation("then_await");
  assert!(rust.contains("let a = ma?;"), "{rust}");
  assert!(rust.contains("let x = ready().await;"), "{rust}");
}

/// An unresolved `do` reaching the emitter is the missing driver pass, and
/// says so rather than guessing a form.
#[test]
#[should_panic(expected = "unresolved `do`")]
fn an_unresolved_do_panics() {
  let _ = emit(&parsed("both"));
}

/// The code of a page: its `voltaic` blocks, every other line blank so line
/// numbers stay those of the page.
fn code_of(page: &str) -> String {
  let mut inside = false;
  page
    .lines()
    .map(|line| {
      if line.starts_with("```voltaic") {
        inside = true;
        ""
      } else if inside && line.starts_with("```") {
        inside = false;
        ""
      } else if inside {
        line
      } else {
        ""
      }
    })
    .collect::<Vec<_>>()
    .join("\n")
}
