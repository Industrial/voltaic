//! Kinds: the first-order fragment of higher-kinded classes.
//!
//! Plan 105 (`docs/103 - 105 - Specialised Classes.md` §2) admits exactly one
//! kind beyond `*`: a class parameter applied as `m<a>`, which is `* -> *`.
//! Lattice models an application of such a variable as `Ty::Apply`, and reads a
//! constructor value as `Con { name, rest }` meaning `λx. name<x, rest…>` — the
//! applied argument fills Rust's *first* type argument.
//!
//! Every fixture is a file under `tests/kinds/`. The last test is the one that
//! keeps the rest honest: no class anywhere in the corpus is higher-kinded, so
//! nothing here can change what an existing program means.

use std::path::{Path, PathBuf};

use voltaic_ast::{ClassDecl, FnDecl, Item, Program};
use voltaic_lattice::{
  KindFault, Substitution, Ty, Variable, check_kinds, class_arity, collect, from_text,
  is_higher_kinded, read, read_under, unify,
};
use voltaic_parser::parse_source;

fn fixture(name: &str) -> (String, Program) {
  let path = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
    .join("tests/kinds")
    .join(format!("{name}.vlt.md"));
  let source = voltaic_lexer::voltaic_text(
    &path,
    std::fs::read_to_string(&path).expect("the fixture should be readable"),
  );
  let program = parse_source(&source).expect("the fixture should parse");
  (source, program)
}

fn class<'a>(program: &'a Program, name: &str) -> &'a ClassDecl {
  program
    .items
    .iter()
    .find_map(|item| match item {
      Item::Class(c) if c.name.text == name => Some(c),
      _ => None,
    })
    .expect("the fixture declares the class")
}

fn function<'a>(program: &'a Program, name: &str) -> &'a FnDecl {
  program
    .items
    .iter()
    .find_map(|item| match item {
      Item::Fn(f) if f.name.text == name => Some(f),
      _ => None,
    })
    .expect("the fixture declares the function")
}

fn mentions_constructor_named(t: &Ty, name: &str) -> bool {
  match t {
    Ty::Con { name: held, args } => {
      held == name || args.iter().any(|a| mentions_constructor_named(a, name))
    }
    Ty::Apply { args, .. } => args.iter().any(|a| mentions_constructor_named(a, name)),
    _ => false,
  }
}

/// The acceptance criterion of leaf-kinds: `Apply{m,[x]}` against
/// `Result<u8, E>` binds `m ↦ Result<_, E>` and `x ↦ u8`, and the constructor
/// value it binds is exactly what `instance Monad (Result e)` names.
#[test]
fn an_application_unifies_with_a_partially_applied_result() {
  let (_, program) = fixture("partial_result");
  let instance = program
    .items
    .iter()
    .find_map(|item| match item {
      Item::Instance(i) => Some(i),
      _ => None,
    })
    .expect("the fixture declares an instance");
  let constructor = from_text(&instance.target.rust_text());
  assert_eq!(constructor, Ty::applied("Result", vec![Ty::named("E")]));

  let m = Variable::new(0);
  let x = Variable::new(1);
  let applied = Ty::apply(m, vec![Ty::hole(x)]);
  let concrete = Ty::applied("Result", vec![Ty::named("u8"), Ty::named("E")]);
  let mut subst = Substitution::new();
  assert!(unify(&applied, &concrete, &mut subst).is_ok());
  assert_eq!(subst.get(&m), Some(&constructor));
  assert_eq!(subst.get(&x), Some(&Ty::named("u8")));
  assert_eq!(
    subst.resolve(&applied),
    concrete,
    "resolving flattens back to the Rust type"
  );
}

#[test]
fn a_class_that_applies_its_one_parameter_is_higher_kinded() {
  let (_, program) = fixture("partial_result");
  assert!(is_higher_kinded(class(&program, "Monad")));
  assert!(check_kinds(&program).is_empty());
  let known = collect(&program);
  assert!(known.is_higher_kinded("Monad"));
  assert_eq!(
    known.constructors_of(&function(&program, "both").sig),
    vec!["M".to_string()]
  );
}

/// The instance's members borrow the class's signatures, so without the
/// exclusion `Result` would acquire `pure` and `bind` as methods, and
/// `.bind x r` on any `Result` would resolve against them.
#[test]
fn a_higher_kinded_instance_gives_its_target_no_members() {
  let (_, program) = fixture("partial_result");
  let known = collect(&program);
  assert_eq!(known.member("Result", "bind"), None);
  assert_eq!(known.member("Result", "pure"), None);
  assert!(known.members_of("Result").is_empty());
}

/// `Apply` arises only when a reader is told the constructor variables. The
/// plain reader, which is every existing caller, reads the same text exactly as
/// it always did.
#[test]
fn a_template_reads_as_an_application_only_under_its_bound() {
  let (_, program) = fixture("partial_result");
  let both = function(&program, "both");
  let known = collect(&program);
  let m = Variable::new(0);
  let under: Vec<(String, Variable)> = known
    .constructors_of(&both.sig)
    .into_iter()
    .map(|name| (name, m))
    .collect();
  let written = both.sig.ret.as_ref().expect("both has a written return");
  assert_eq!(
    read_under(written, &under),
    Ty::apply(m, vec![Ty::tuple(vec![Ty::named("A"), Ty::named("B")])])
  );
  assert_eq!(
    read(written),
    Ty::applied("M", vec![Ty::tuple(vec![Ty::named("A"), Ty::named("B")])])
  );
}

#[test]
fn a_constructor_applied_to_two_arguments_is_an_arity_error() {
  let (source, program) = fixture("arity_two_rejected");
  let errors = check_kinds(&program);
  assert_eq!(errors.len(), 1, "{errors:?}");
  assert_eq!(errors[0].fault, KindFault::Arity);
  assert_eq!(errors[0].name, "M");
  assert_eq!(&source[errors[0].span.0..errors[0].span.1], "m a b");
}

#[test]
fn a_constructor_used_bare_is_an_error() {
  let (source, program) = fixture("bare_rejected");
  let errors = check_kinds(&program);
  assert_eq!(errors.len(), 1, "{errors:?}");
  assert_eq!(errors[0].fault, KindFault::Bare);
  assert_eq!(&source[errors[0].span.0..errors[0].span.1], "m");
}

#[test]
fn a_constructor_in_a_data_field_is_an_error() {
  let (source, program) = fixture("field_escape_rejected");
  let errors = check_kinds(&program);
  assert_eq!(errors.len(), 1, "{errors:?}");
  assert_eq!(errors[0].fault, KindFault::FieldEscape);
  assert_eq!(errors[0].name, "M");
  assert_eq!(&source[errors[0].span.0..errors[0].span.1], "(m a)");
}

/// Doc 115 §5.1: a one-constructor record whose every field applies the
/// parameter to one argument is a data type over a type constructor, and is
/// admitted (#136). An enum is not, which the fixture above keeps checking.
#[test]
fn a_record_over_a_type_constructor_is_admitted() {
  let (_, program) = fixture("wrapped_data_accepted");
  let errors = check_kinds(&program);
  assert!(errors.is_empty(), "{errors:?}");
  let Item::Data(held) = &program.items[0] else {
    panic!("the fixture starts with its data type");
  };
  assert_eq!(
    voltaic_lattice::wrapped_parameters(held),
    vec!["F".to_string()]
  );
}

/// A field that uses the parameter bare, or at two arguments beside one, has
/// no kind, and each such field is refused where it is written.
#[test]
fn a_record_using_its_constructor_bare_or_twice_is_refused() {
  let (source, program) = fixture("wrapped_data_mixed_rejected");
  let errors = check_kinds(&program);
  assert_eq!(errors.len(), 2, "{errors:?}");
  assert_eq!(errors[0].fault, KindFault::Bare);
  assert_eq!(&source[errors[0].span.0..errors[0].span.1], "f");
  assert_eq!(errors[1].fault, KindFault::Undecided);
  assert_eq!(&source[errors[1].span.0..errors[1].span.1], "(f u8 u8)");
}

#[test]
fn a_class_with_a_receiver_member_cannot_apply_its_parameter() {
  let (source, program) = fixture("receiver_member_rejected");
  assert!(!is_higher_kinded(class(&program, "Container")));
  let errors = check_kinds(&program);
  assert_eq!(errors.len(), 1, "{errors:?}");
  assert_eq!(errors[0].fault, KindFault::ReceiverMember);
  assert_eq!(&source[errors[0].span.0..errors[0].span.1], "peek");
  assert!(!collect(&program).is_higher_kinded("Container"));
}

/// Doc 103 §2.2: `class Scale t` is a trait parameter, never applied, so it is
/// not higher-kinded and its instances still give `Meters` its method.
#[test]
fn an_ordinary_class_parameter_is_unchanged() {
  let (_, program) = fixture("scale_unchanged");
  assert!(!is_higher_kinded(class(&program, "Scale")));
  assert!(check_kinds(&program).is_empty());
  let known = collect(&program);
  assert!(known.kinded.is_empty());
  assert!(known.member("Meters", "times").is_some());
}

/// Plan 105 §6 risk 2: an application nested inside `impl FnOnce(..) -> ..`
/// must still be found. The annotation reader splits that text at its
/// top-level arrow, as it does for every `impl Fn` today; what matters here is
/// that the `m<b>` inside reads as an application of the variable rather than
/// as a constructor named `M`.
#[test]
fn an_application_inside_an_impl_fn_once_is_found() {
  let (_, program) = fixture("impl_fn_once");
  assert!(check_kinds(&program).is_empty());
  let then = function(&program, "then");
  let m = Variable::new(0);
  let under = vec![("M".to_string(), m)];
  let written = then.sig.params[1]
    .ty
    .as_ref()
    .expect("the continuation is written");
  assert_eq!(written.text, "impl FnOnce(A) -> M<B>");
  let read_back = read_under(written, &under);
  assert!(read_back.holes().contains(&m), "{read_back}");
  assert!(!mentions_constructor_named(&read_back, "M"), "{read_back}");
}

/// Doc 115 §2: a class whose members apply its parameter to two arguments
/// has kind `* -> * -> *`, read from use, and a template bounded by it is a
/// template whose variable has that kind. Unifying `p<a, c>` with
/// `Result<u8, char>` binds `p` to `Result` with no remaining argument.
#[test]
fn a_class_applying_its_parameter_to_two_arguments_is_admitted() {
  let (_, program) = fixture("arity_two_accepted");
  let bifunctor = class(&program, "Bifunctor");
  assert!(is_higher_kinded(bifunctor));
  assert_eq!(class_arity(bifunctor), Some(2));
  assert!(
    check_kinds(&program).is_empty(),
    "{:?}",
    check_kinds(&program)
  );
  let known = collect(&program);
  assert_eq!(
    known.constructors_of(&function(&program, "swapped").sig),
    vec!["P".to_string()]
  );

  let p = Variable::new(0);
  let applied = Ty::apply(p, vec![Ty::named("u8"), Ty::named("char")]);
  let concrete = Ty::applied("Result", vec![Ty::named("u8"), Ty::named("char")]);
  let mut subst = Substitution::new();
  assert!(unify(&applied, &concrete, &mut subst).is_ok());
  assert_eq!(subst.get(&p), Some(&Ty::applied("Result", vec![])));
  assert_eq!(subst.resolve(&applied), concrete);
}

#[test]
fn a_parameter_applied_to_one_argument_and_to_two_is_undecided() {
  let (source, program) = fixture("undecided_rejected");
  assert_eq!(class_arity(class(&program, "Shape")), None);
  let errors = check_kinds(&program);
  assert_eq!(errors.len(), 1, "{errors:?}");
  assert_eq!(errors[0].fault, KindFault::Undecided);
  assert_eq!(errors[0].name, "P");
  assert_eq!(&source[errors[0].span.0..errors[0].span.1], "Shape");
  assert!(errors[0].to_string().contains("not settled"));
}

#[test]
fn a_parameter_applied_to_three_arguments_is_declined() {
  let (source, program) = fixture("beyond_rejected");
  let errors = check_kinds(&program);
  assert_eq!(errors.len(), 1, "{errors:?}");
  assert_eq!(errors[0].fault, KindFault::Beyond);
  assert_eq!(&source[errors[0].span.0..errors[0].span.1], "Trifunctor");
}

#[test]
fn a_two_argument_variable_applied_to_one_is_an_arity_error() {
  let (source, program) = fixture("arity_two_misapplied");
  let errors = check_kinds(&program);
  assert_eq!(errors.len(), 1, "{errors:?}");
  assert_eq!(errors[0].fault, KindFault::ArityTwo);
  assert_eq!(errors[0].name, "P");
  assert_eq!(&source[errors[0].span.0..errors[0].span.1], "p a");
}

fn vlt_files(dir: &Path, out: &mut Vec<PathBuf>) {
  let Ok(entries) = std::fs::read_dir(dir) else {
    return;
  };
  for entry in entries.flatten() {
    let path = entry.path();
    if path.is_dir() {
      vlt_files(&path, out);
    } else if voltaic_lexer::is_voltaic(&path) {
      out.push(path);
    }
  }
}

/// The example that shows specialised classes (#86, doc 103 §6.2). It is the
/// one file in the corpus written to declare a higher-kinded class, so it is
/// the one exemption below, and the test asserts it still declares one.
const PROMOTED: &str = "examples/specialised.vlt.md";

/// The invariant that keeps inference byte-identical: the test for
/// higher-kindedness is syntactic, and no existing class — in the examples or
/// in the compiler's own source — passes it, except in [`PROMOTED`].
#[test]
fn no_class_in_the_existing_corpus_is_higher_kinded() {
  let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..");
  let mut files = Vec::new();
  vlt_files(&root.join("examples"), &mut files);
  for entry in std::fs::read_dir(root.join("crates"))
    .expect("crates/ exists")
    .flatten()
  {
    vlt_files(&entry.path().join("vlt"), &mut files);
  }
  assert!(files.len() > 100, "found only {} files", files.len());
  let mut classes = 0;
  for path in &files {
    let source =
      voltaic_lexer::voltaic_text(path, std::fs::read_to_string(path).expect("readable"));
    let Ok(program) = parse_source(&source) else {
      continue;
    };
    let promoted = path.ends_with(PROMOTED);
    for item in &program.items {
      if let Item::Class(c) = item {
        classes += 1;
        assert!(
          promoted || !is_higher_kinded(c),
          "{} in {}",
          c.name.text,
          path.display()
        );
      }
    }
    if promoted {
      assert!(
        program
          .items
          .iter()
          .any(|item| matches!(item, Item::Class(c) if is_higher_kinded(c))),
        "{} is exempt because it shows a higher-kinded class, and it no longer declares one",
        path.display()
      );
    }
    assert!(check_kinds(&program).is_empty(), "{}", path.display());
    assert!(
      promoted || collect(&program).kinded.is_empty(),
      "{}",
      path.display()
    );
  }
  assert!(classes > 0, "the sweep saw no class at all");
}
