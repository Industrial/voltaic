//! Doc 30's await-bind — `<-` means `await` and nothing else.
//!
//! Haskell's monadic bind for the monad Voltaic has: `do` binds an effect's
//! result to a name and this binds a future's. Doc 30 §1.1 is the argument —
//! doc 18 §3.1 had given `<-` four jobs and kept Haskell's meaning in only
//! one of them, so a reader's first guess was wrong three times in four.
//!
//! This file replaces `await_postfix.rs`. Postfix `.await` is deleted: every
//! await binds, which is doc 30 §2.3's trade and §7's decision 2.

use voltaic_emit::emit;
use voltaic_parser::parse_source;

fn vrs(src: &str) -> String {
  emit(&parse_source(src).expect("should parse"))
}

/// The body of `fn main`, dedented. `main` is not `async`, so rustc would
/// reject these — which is doc 30 §2.2's division of labour and not this
/// file's business: these assert the **lowering**, and the `async` marker is
/// row 39's.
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

// --- the three forms ------------------------------------------------------

#[test]
fn an_await_bind_emits_a_let_and_a_dot_await() {
  assert_eq!(body("  user <- fetch id\n"), "let user = fetch(id).await;");
}

/// The effect-only form binds nothing, and emits a statement rather than a
/// `let` — doc 30 §7's decision 6. `let _ = f().await;` would bind a discard
/// where the author wrote nothing to bind.
#[test]
fn an_await_with_no_binder_emits_a_statement() {
  assert_eq!(body("  <- flush ()\n"), "flush().await;");
}

/// The left side is a **pattern**, because plan 33 made a binding's left side
/// one and this is a binding.
#[test]
fn the_binder_is_a_pattern() {
  assert_eq!(
    body("  (a, b) <- load id\n"),
    "let (a, b) = load(id).await;"
  );
  assert_eq!(
    body("  Point { x, y } <- fetch ()\n"),
    "let Point { x, y } = fetch().await;"
  );
}

// --- the receiver rule ----------------------------------------------------

/// `.await` is a postfix and binds tighter than every operator, so an
/// operator-valued future is parenthesised — the same rule every other
/// postfix uses, reached through `receiver` rather than answered twice.
#[test]
fn an_operator_valued_future_keeps_its_parentheses() {
  assert_eq!(
    body("  n <- count () + 0\n"),
    "let n = (count() + 0).await;"
  );
}

/// And a call needs none, which is the common case.
#[test]
fn a_call_needs_no_parentheses() {
  assert_eq!(body("  n <- f x y\n"), "let n = f(x, y).await;");
}

// --- what `<-` is not -----------------------------------------------------

/// A binding is still a binding. The two can both open with a pattern and are
/// told apart by the token that ends it, which is why `try_await`'s scan stops
/// at an `=` at depth zero.
#[test]
fn a_binding_is_not_an_await() {
  assert_eq!(body("  x = f y\n"), "let x = f(y);");
  assert_eq!(body("  (a, b) = p\n"), "let (a, b) = p;");
}

/// Postfix `.await` is **deleted**: it is no await. It reads as a field named
/// `await`, written `r#await`, which rustc refuses.
///
/// Until #508 this asserted a parse failure, and the failure was `VLT0113`'s,
/// not the deletion's: the body ended in a binding with no `()` line. With the
/// unit-tail rule retired (doc 139 §5) that body parses, so the test now says
/// what the spelling actually lowers to.
#[test]
fn postfix_await_is_not_an_await() {
  let lowered = body("  r = (fetch id).await\n");
  assert_eq!(
    lowered, "let r = fetch(id).r#await;",
    "doc 30 deletes postfix `.await`: every await binds"
  );
}

/// Plan 15's surviving test, moved here from `await_postfix.rs`.
///
/// `?.` is one token — doc 03 §12.3's optional chain — so `x?.await` was never
/// `?` then `.await`. Doc 30 §2.4 is why this matters *more* now, not less:
/// deleting `.await` puts `?` beside an awaited value far more often, and the
/// shape that avoids the collision is a second binding.
#[test]
fn question_dot_is_one_token_and_not_two_postfixes() {
  assert!(
    parse_source("main : ()\nmain =\n  r = (fetch id)?.await\n").is_err(),
    "`?.` is doc 03 §12.3's operator, not `?` then `.`"
  );
}
