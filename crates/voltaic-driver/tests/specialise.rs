//! Specialisation: a template is copied once per constructor it is called at,
//! and no class, trait, GAT or `dyn` reaches the Rust.
//!
//! Plan 105 leaf-specialise (`docs/103 - 105 - Specialised Classes.md` §3-§5).
//! `analyse_at` runs `specialise` after Lattice has solved the program: each
//! `(template, constructor)` pair the instantiation table records in ordinary
//! code is copied to `__vlt_<fn>_<constructor>`, the copy is solved again so
//! the templates and `do`s inside it resolve at the same constructor, and the
//! template itself is erased with the class and its instances.
//!
//! Every fixture is a file under `tests/specialise/` with its expected `.vrs`
//! beside it. `VOLTAIC_UPDATE=1` rewrites the expectations and then fails, so
//! a changed expectation is always reviewed. Each is also handed to rustc
//! through `voltaic check`, which is the check that the copies are well typed.

use std::path::{Path, PathBuf};

use voltaic_driver::{analyse, check, emit_file, oracles, specialise};
use voltaic_parser::parse_source;

const FIXTURES: &[&str] = &[
  "one_copy_per_constructor",
  "two_result_errors",
  "transitive_template",
  "closure_form",
  "statement_tail_and_nontail",
  "no_template_no_change",
  "binding_value",
  "macro_argument",
  "lambda_body",
  "case_arm",
  "bare_row",
  "shadowed_member",
  "scoped_member",
  "statement_multi_clause",
  "two_constructors",
  "comprehension_element",
  "section_operand",
  "local_function",
  "over_field",
  "explicit_bind",
  "named_function_argument",
  "comprehension_draw",
  "parameter_form",
  "iterator_form",
  "future_form",
  "effect_form",
  "bifunctor",
];

/// Plan 105 leaf-sites: the positions Lattice did not walk before, where a
/// template call or a `do` used to be `VLT0130`.
const DEEPER: &[&str] = &[
  "binding_value",
  "macro_argument",
  "lambda_body",
  "case_arm",
  "comprehension_element",
  "section_operand",
  "local_function",
];

fn fixture(name: &str) -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/specialise")
    .join(format!("{name}.vlt.md"))
}

fn emitted(name: &str) -> (String, String) {
  let path = fixture(name);
  match emit_file(&path, &format!("{name}.vlt.md")) {
    Ok(out) => (out.rust, out.map),
    Err(diagnostics) => panic!("{} should build: {diagnostics:#?}", path.display()),
  }
}

fn rust(name: &str) -> String {
  emitted(name).0
}

/// The generated Rust without its comment lines. A fixture's comments are user
/// trivia and reach the `.vrs` by design (doc 02 §10.1), so they may name
/// anything; what is checked here is the code.
fn code(name: &str) -> String {
  rust(name)
    .lines()
    .filter(|l| !l.trim_start().starts_with("//"))
    .collect::<Vec<_>>()
    .join("\n")
}

#[test]
fn each_fixture_emits_its_expectation() {
  let updating = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let mut changed = Vec::new();
  for name in FIXTURES {
    let expected_path = voltaic_lexer::replace_suffix(&fixture(name), "vrs");
    let actual = rust(name);
    if updating {
      std::fs::write(&expected_path, &actual).expect("should write the expectation");
      changed.push(expected_path.display().to_string());
      continue;
    }
    let expected = read_page(&expected_path)
      .unwrap_or_else(|e| panic!("should read {}: {e}", expected_path.display()));
    assert_eq!(actual, expected, "{name}: the specialised Rust changed");
  }
  assert!(
    !updating,
    "rewrote {changed:?} — review the diff rather than absorbing it"
  );
}

/// The ticket's criterion: no output names the class, its parameter, a trait,
/// an associated type standing in for a GAT, or a trait object.
#[test]
fn no_class_trait_gat_or_dyn_reaches_the_rust() {
  for name in FIXTURES {
    let text = code(name);
    for absent in [
      "Monad",
      "Bifunctor",
      "P<",
      "trait ",
      "type ",
      "dyn ",
      "M<",
      "voltaic::lowering",
    ] {
      assert!(
        !text.contains(absent),
        "{name}: `{absent}` reached the generated Rust:\n{text}"
      );
    }
  }
}

#[test]
fn rustc_accepts_every_specialised_program() {
  for name in FIXTURES {
    let path = fixture(name);
    let source = read_page(&path).expect("should read the fixture");
    let outcome = check(&path, &source).expect("voltaic check should run");
    assert!(
      !outcome.failed,
      "{name}: rustc rejected the specialised program: {:#?}",
      outcome.diagnostics
    );
  }
}

/// Doc 115 §3: an instance of a `* -> * -> *` class is copied, not read.
/// Each member is copied once per constructor it is called at, after its
/// instance, and a template over the class calls the member's copy.
#[test]
fn a_two_argument_class_copies_each_instance_member_per_constructor() {
  let text = code("bifunctor");
  for wanted in [
    "fn __vlt_bimap_result<A, B, C, D>(",
    "fn __vlt_bimap_keyed<A, B, C, D, K>(",
    "fn __vlt_swapped_result(x: Result<u8, char>) -> Result<char, u8>",
    "fn __vlt_swapped_keyed<K>(x: Keyed<u8, char, K>) -> Keyed<char, u8, K>",
  ] {
    assert_eq!(text.matches(wanted).count(), 1, "{wanted}:\n{text}");
  }
  let swapped = &text[text
    .find("fn __vlt_swapped_keyed")
    .expect("the copy is emitted")..];
  assert!(
    swapped.contains("__vlt_bimap_keyed("),
    "the copy calls the member's copy at its constructor:\n{text}"
  );
  assert!(
    !text.contains("fn bimap") && !text.contains("fn swapped"),
    "the member and the template are erased:\n{text}"
  );
}

#[test]
fn two_calls_at_one_constructor_share_one_copy() {
  let text = rust("one_copy_per_constructor");
  assert_eq!(text.matches("fn __vlt_both_option<").count(), 1, "{text}");
  assert_eq!(text.matches("__vlt_both_option(").count(), 2, "{text}");
  assert!(
    !text.contains("fn both"),
    "the template was emitted:\n{text}"
  );
}

/// `Result<_, String>` and `Result<_, ParseIntError>` are one constructor,
/// `Result e`, so they share a copy that is generic over the error type.
#[test]
fn two_error_types_share_one_copy_generic_over_the_error() {
  let text = rust("two_result_errors");
  assert_eq!(
    text.matches("fn __vlt_both_result<A, B, E>(").count(),
    1,
    "{text}"
  );
  assert_eq!(text.matches("__vlt_both_result(").count(), 2, "{text}");
}

#[test]
fn a_copy_calls_the_copies_of_the_templates_it_calls() {
  let text = rust("transitive_template");
  assert_eq!(text.matches("fn __vlt_triple_option<").count(), 1, "{text}");
  assert_eq!(text.matches("fn __vlt_both_option<").count(), 1, "{text}");
  assert!(text.contains("= __vlt_both_option(ma, mb)?;"), "{text}");
}

/// #91: a template with two constructor variables is copied once per pair of
/// constructors, named for both in the order its bounds name them, and the
/// templates it calls are copied at each constructor it reaches them at.
#[test]
fn a_template_with_two_constructor_variables_is_copied_per_pair() {
  let text = code("two_constructors");
  for copy in [
    "fn __vlt_paired_option_result<A, B, C, D, E>(",
    "fn __vlt_paired_result_option<A, B, C, D, E>(",
    "fn __vlt_lifted_option_option<A, B>(",
    "fn __vlt_both_option<",
    "fn __vlt_both_result<",
  ] {
    assert_eq!(text.matches(copy).count(), 1, "{copy}:\n{text}");
  }
  assert!(
    text.contains("(__vlt_both_option(ma, mb), __vlt_both_result(nc, nd))"),
    "{text}"
  );
  assert!(
    !text.contains("fn paired") && !text.contains("fn lifted"),
    "{text}"
  );
}

/// The emitted text is `do .and_then`'s by construction, which is the shape
/// `tests/golden/bind.vrs` already pins for `doubled`.
#[test]
fn a_closure_instance_binds_through_its_named_method() {
  let text = code("closure_form");
  assert!(
    text.contains("ma.and_then(move |a| mb.and_then(move |b| "),
    "{text}"
  );
  let copy = &text[text
    .find("fn __vlt_both_parser")
    .expect("the copy is emitted")..];
  let copy = &copy[..copy.find("\n}").expect("the copy closes")];
  assert!(
    !copy.contains('?'),
    "a closure instance binds with no `?`:\n{copy}"
  );
}

/// Every call of the template in a binding value, a macro argument, a lambda
/// body, a `case` arm, a comprehension, a section or a `where` function is
/// rewritten to the copy, so the erased `both` is called nowhere.
#[test]
fn a_template_call_off_the_old_walk_calls_the_copy() {
  for name in DEEPER {
    let text = code(name);
    assert!(text.contains("fn __vlt_both_option<"), "{name}:\n{text}");
    let rest = text.replace("__vlt_both_option(", "");
    assert!(
      !rest.contains("both("),
      "{name}: the template is still called:\n{text}"
    );
  }
}

/// Issue #87: in `over (.held) (\x -> kept x x) s`, nothing but the selected
/// field says what `x` is, so the copy exists only if Lattice typed the
/// lambda's parameter as that field.
#[test]
fn an_over_lambda_takes_the_selected_fields_type() {
  let text = code("over_field");
  assert!(text.contains("fn __vlt_kept_option<"), "{text}");
  let rest = text.replace("__vlt_kept_option(", "");
  assert!(
    !rest.contains("kept("),
    "the template is still called:\n{text}"
  );
}

/// A `do` in a `case` arm takes the declared return's constructor through the
/// arms, and is a `try` block because it is not the body's tail.
#[test]
fn a_do_in_a_case_arm_is_a_try_block() {
  let text = rust("case_arm");
  let picked = &text[text.find("fn picked").expect("picked is emitted")..];
  let picked = &picked[..picked.find("\n}").expect("picked closes")];
  assert!(picked.contains("(|| {"), "{picked}");
  assert!(picked.contains("?;"), "{picked}");
}

#[test]
fn a_statement_do_is_spliced_at_a_tail_and_is_a_try_block_elsewhere() {
  let text = rust("statement_tail_and_nontail");
  let summed = &text[text.find("fn summed").expect("summed is emitted")..];
  let summed = &summed[..summed.find("\n}").expect("summed closes")];
  assert!(summed.contains("let a = ma?;"), "{summed}");
  assert!(!summed.contains("(|| {"), "{summed}");
  let present = &text[text.find("fn present").expect("present is emitted")..];
  assert!(present.contains("(|| {"), "{present}");
}

/// #80: an explicit `bind m f` under a `statement` instance is `f(m?)`,
/// written bare at a tail whose return is the constructor and inside a `try`
/// block anywhere else. A lambda `f` binds its parameter to `m?` instead.
#[test]
fn an_explicit_statement_bind_is_f_of_m_question() {
  let text = code("explicit_bind");
  let body = |name: &str| {
    let from = &text[text.find(name).expect("the function is emitted")..];
    from[..from.find("\n}").expect("the function closes")].to_string()
  };
  let twice = body("fn twice");
  assert!(twice.contains("lowered(m?)"), "{twice}");
  assert!(!twice.contains("(|| {"), "{twice}");
  let stepped = body("fn stepped");
  assert!(stepped.contains("let n = m?;"), "{stepped}");
  assert!(!stepped.contains("(|| {"), "{stepped}");
  let present = body("fn present");
  assert!(present.contains("(|| {"), "{present}");
  assert!(present.contains("lowered(m?)"), "{present}");
  let larger = body("fn larger");
  assert!(larger.contains("(|| {"), "{larger}");
  assert!(larger.contains("let n = m?;"), "{larger}");
  let copy = body("fn __vlt_again_option");
  assert!(copy.contains("f(m?)"), "{copy}");
  assert!(!text.contains("bind("), "{text}");
}

/// #92: each clause of a multi-clause function is a tail, so each clause's
/// `do` is spliced into its `match` arm, in an ordinary function and in a
/// template's copy alike.
#[test]
fn a_statement_do_is_spliced_into_every_clause_of_a_multi_clause_body() {
  let text = code("statement_multi_clause");
  for name in ["fn added", "fn __vlt_paired_option"] {
    let body = &text[text.find(name).expect("the function is emitted")..];
    let body = &body[..body.find("\n}").expect("the function closes")];
    assert!(body.contains("match (n, ma, mb) {"), "{body}");
    assert_eq!(body.matches("let a = ma?;").count(), 2, "{body}");
    assert!(body.contains("let b = mb?;"), "{body}");
    assert!(!body.contains("(|| {"), "{body}");
  }
}

/// Doc 80-86 §1.5: a bare non-final row is `>>`, so under a `statement`
/// instance it is `g?;` at a copy's tail and inside a `try` block, never a
/// `g;` that discards a `None`.
#[test]
fn a_bare_row_binds_in_both_statement_positions() {
  let text = code("bare_row");
  let copy = &text[text
    .find("fn __vlt_gate_option")
    .expect("the copy is emitted")..];
  let copy = &copy[..copy.find("\n}").expect("the copy closes")];
  assert!(copy.contains("    g?;\n"), "{copy}");
  let present = &text[text.find("fn present").expect("present is emitted")..];
  let present = &present[..present.find("\n}").expect("present closes")];
  assert!(present.contains("(|| {"), "{present}");
  assert!(present.contains("g?;"), "{present}");
  assert!(!text.contains(" g;"), "{text}");
}

/// A local bound with a member's name is the local: `pure x` calls it, and is
/// neither rewritten nor refused.
#[test]
fn a_local_named_like_a_member_is_left_alone() {
  let text = code("shadowed_member");
  let apply = &text[text.find("fn apply").expect("apply is emitted")..];
  let apply = &apply[..apply.find("\n}").expect("apply closes")];
  assert!(apply.contains("pure(x)"), "{apply}");
  assert!(text.contains("fn __vlt_both_option<"), "{text}");
}

/// A local is the local only where it is in scope (#90): a member call written
/// before the binding of the same name, or outside the lambda whose parameter
/// it is, is still the class's member and is lowered. Before #90 every such use
/// was left as a call to a name Rust has not bound yet, which is `E0425`.
#[test]
fn a_member_call_outside_the_locals_scope_is_lowered() {
  let text = code("scoped_member");
  let before = &text[text.find("fn before").expect("before is emitted")..];
  let before = &before[..before.find("\n}").expect("before closes")];
  assert!(
    before.contains("let lifted: Option<u8> = Some(x);"),
    "{before}"
  );
  assert!(before.contains("lifted.map(pure)"), "{before}");
  let outside = &text[text.find("fn outside").expect("outside is emitted")..];
  let outside = &outside[..outside.find("\n}").expect("outside closes")];
  assert!(outside.contains("|pure, bind| (pure, bind)"), "{outside}");
  assert!(outside.contains("m.and_then("), "{outside}");
  assert!(outside.contains("= Some((0, 0));"), "{outside}");
  let armed = &text[text.find("fn armed").expect("armed is emitted")..];
  let armed = &armed[..armed.find("\n}").expect("armed closes")];
  assert!(armed.contains("Some(pure) => Some(pure + 1),"), "{armed}");
  assert!(armed.contains("None => Some(0),"), "{armed}");
}

/// A program with no higher-kinded class is returned untouched: `==` on the
/// `Program`, over the fixture and over every example that declares none.
/// `examples/specialised.vlt.md` declares one since #86, so it is skipped here and
/// checked by its golden instead.
#[test]
fn a_program_with_no_higher_kinded_class_is_returned_untouched() {
  let mut paths = vec![fixture("no_template_no_change")];
  let examples = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../examples");
  let mut found: Vec<PathBuf> = std::fs::read_dir(&examples)
    .expect("examples/ should exist")
    .map(|e| e.expect("an entry").path())
    .filter(|p| voltaic_lexer::is_voltaic(p))
    .collect();
  found.sort();
  paths.extend(found);
  let mut seen = 0;
  for path in paths {
    let source = read_page(&path).expect("should read");
    let Ok(program) = parse_source(&source) else {
      continue;
    };
    if path.ends_with("examples/specialised.vlt.md") {
      let kinded = program.items.iter().any(|item| {
        matches!(item, voltaic_ast::Item::Class(declared) if voltaic_lattice::is_higher_kinded(declared))
      });
      assert!(
        kinded,
        "{} no longer declares a higher-kinded class",
        path.display()
      );
      continue;
    }
    let report = voltaic_lattice::walk(&program);
    let outcome = voltaic_lattice::solve_with(&report.store, &report.known);
    let table = oracles(&program).0;
    let mut specialised = program.clone();
    let open = specialise(
      &mut specialised,
      &report.store,
      &outcome,
      &voltaic_lattice::Declarations::default(),
      &table,
    );
    assert!(open.is_empty(), "{}: {open:#?}", path.display());
    assert!(specialised == program, "{} changed", path.display());
    seen += 1;
  }
  assert!(seen > 1, "no example was checked");
}

fn refused(name: &str) -> Vec<voltaic_driver::Unresolved> {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/specialise/refused")
    .join(format!("{name}.vlt.md"));
  let source = read_page(&path).expect("should read the fixture");
  let mut program = parse_source(&source).expect("the fixture should parse");
  analyse(&mut program).open
}

/// Doc 103 §2.4 and §3.3: an instance argument named like a template's type
/// variable is `VLT0129`, raised only because a call makes that copy.
#[test]
fn an_instance_argument_named_like_a_type_variable_is_refused() {
  let open = refused("instance_argument_clash");
  assert_eq!(open.len(), 1, "{open:#?}");
  assert_eq!(open[0].code, voltaic_diag::Code::KindShape);
}

/// Doc 103 §4.3: a copy that needs `pure` at an instance that writes none.
#[test]
fn a_template_needing_pure_at_an_instance_without_one_is_refused() {
  let open = refused("missing_pure");
  assert_eq!(open.len(), 1, "{open:#?}");
  assert_eq!(open[0].code, voltaic_diag::Code::LoweringShape);
}

/// The analysis of a specialised program refuses nothing.
#[test]
fn no_fixture_is_refused() {
  for name in FIXTURES {
    let source = read_page(fixture(name)).expect("should read");
    let mut program = parse_source(&source).expect("the fixture should parse");
    let analysis = analyse(&mut program);
    assert!(analysis.open.is_empty(), "{name}: {:#?}", analysis.open);
  }
}

/// The `VLT1004` warnings `voltaic build` prints for a program: Lattice's
/// judgement of the specialised tree, as `build_command` lints it.
fn lattice_warnings(path: &Path) -> Vec<voltaic_diag::Diagnostic> {
  let source = read_page(path).expect("should read");
  let mut program = parse_source(&source).expect("the fixture should parse");
  let analysis = analyse(&mut program);
  assert!(
    analysis.open.is_empty(),
    "{}: {:#?}",
    path.display(),
    analysis.open
  );
  let conflict = voltaic_diag::DiagnosticCode::from(voltaic_diag::Code::LatticeConflict);
  voltaic_driver::lint(path, &source, Some(&program))
    .into_iter()
    .filter(|d| d.code == conflict)
    .collect()
}

/// A copy is generic over the template's type variables and the instance's
/// remaining arguments, and each call instantiates them afresh, so a call whose
/// arguments Lattice cannot type — `.parse x` in `two_result_errors` — is not
/// judged against the copy's own `A`, `B` and `E`.
#[test]
fn no_fixture_raises_a_lattice_conflict() {
  for name in FIXTURES {
    let found = lattice_warnings(&fixture(name));
    assert!(found.is_empty(), "{name}: {found:#?}");
  }
}

/// The same instantiation still sees a real contradiction through a copy.
#[test]
fn a_genuine_conflict_through_a_copy_still_warns() {
  let path =
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/specialise/conflict/error_type.vlt.md");
  let found = lattice_warnings(&path);
  assert_eq!(found.len(), 1, "{found:#?}");
  assert!(
    found[0].message.starts_with("`wrong` cannot be both"),
    "{}",
    found[0].message
  );
}

/// A copy's lines map back to its template's lines, because the copy keeps the
/// template's spans: a rustc error inside `__vlt_both_option` is reported
/// against `both`.
#[test]
fn the_source_map_points_a_copy_at_its_template() {
  let name = "one_copy_per_constructor";
  let source = read_page(fixture(name)).expect("should read");
  let first = 1
    + source
      .lines()
      .position(|l| l.starts_with("both :"))
      .expect("the template's signature");
  let last = 1
    + source
      .lines()
      .position(|l| l.starts_with("  pure (a, b)"))
      .expect("the template's last row");
  let (text, map) = emitted(name);
  let map = voltaic_diag::parse_map(&map).expect("the map parses");
  let lines: Vec<&str> = text.lines().collect();
  let start = 1
    + lines
      .iter()
      .position(|l| l.starts_with("fn __vlt_both_option"))
      .expect("the copy is emitted");
  let end = start
    + lines[start - 1..]
      .iter()
      .position(|l| *l == "}")
      .expect("the copy closes");
  let mut mapped = 0;
  for gen_line in start..end {
    if let Some(origin) = map.origin(gen_line) {
      assert!(
        (first..=last).contains(&origin.src_line),
        "line {gen_line} of the copy maps to source line {}, outside `both` ({first}-{last})",
        origin.src_line
      );
      mapped += 1;
    }
  }
  assert!(mapped >= 3, "only {mapped} lines of the copy are mapped");
}

/// Doc 103 §6.7: a `Future` instance makes a tail `do` an `async fn`, a copy an
/// `async fn` over `impl Future` parameters, and any other `do` an `async move`
/// block, so no `Future` value is ever written by hand.
#[test]
fn a_future_instance_writes_async_functions_and_blocks() {
  let text = code("future_form");
  for line in [
    "async fn __vlt_both_future<A, B>(ma: impl Future<Output = A>, mb: impl Future<Output = B>) -> (A, B) {",
    "async fn summed(n: u32) -> u32 {",
    "    let a = std::future::ready(n).await;",
    "    run(async move {",
  ] {
    assert!(text.contains(line), "{line}:\n{text}");
  }
}

/// Doc 103 §6.5: a `static` closure instance lowers a `do` at a concrete type
/// exactly as `closure` does; `static` adds only the borrow check.
#[test]
fn a_static_instance_binds_through_its_named_method() {
  let text = code("effect_form");
  assert!(
    text.contains("load().flat_map(move |a| fetch(a).flat_map(move |b| Effect {"),
    "{text}"
  );
}

/// Doc 103 §6.3: a `parameter` instance's type is never a Rust value. Each
/// function returning it takes the state as its last parameter and returns the
/// element, and a `do` that is such a function's body passes the state to
/// every stateful row.
#[test]
fn a_parameter_instance_appends_the_state_and_threads_it_through_the_rows() {
  let text = code("parameter_form");
  for line in [
    "fn tick(c: &mut Counter) -> u32 {",
    "fn add(n: u32, c: &mut Counter) {",
    "fn twice(__vlt_state: &mut Counter) -> (u32, u32) {",
    "    let a = tick(__vlt_state);",
    "    add(10, __vlt_state);",
    "    let b = tick(__vlt_state);",
    "twice(&mut c)",
  ] {
    assert!(text.contains(line), "{line}:\n{text}");
  }
  assert!(
    !text.contains("State"),
    "no `State` reaches the Rust:\n{text}"
  );
}

fn read_page(path: impl AsRef<std::path::Path>) -> std::io::Result<String> {
  let path = path.as_ref();
  let text = std::fs::read_to_string(path)?;
  Ok(voltaic_lexer::voltaic_text(path, text))
}
