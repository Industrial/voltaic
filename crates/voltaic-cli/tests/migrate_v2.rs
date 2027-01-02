//! The 2.0 corpus migrates (Industrial/voltaic#640).
//!
//! `tests/migrate/v2/` holds every `examples/*.vlt` of the `v2.0.0` tag that has a
//! `.stdout`: 57 programs, the nearest thing to a 2.0 user's code. Beside each is
//! `<name>.vrs`, the Rust the published 2.0.0 binary built from it, and its
//! `<name>.stdout`. The recorded `.vrs` is what the gate compares against, so no
//! 2.0 binary is needed here.
//!
//! Each program is migrated the way `docs/MIGRATION.md` §3.11 says, with
//! `--interpolation` and then the default pass, then `--only continue` and
//! `--only return` as §3.12 ends, and must then build, compile and print what it
//! printed under 2.0.
//!
//! Three hold a construct whose 3.0 lowering differs from 2.0's (`??`, `catch`,
//! `try`), so no respelling keeps their Rust and the gate refuses them. They must be
//! reported `manual` with §6.7's reason and left untouched, and §6.7's hand
//! migration must work: `<name>.prepared.vlt` is the same program with that change
//! made under 2.0, `<name>.prepared.vrs` is the Rust 2.0.0 built from it, and that
//! pair migrates like any other.
//!
//! To refresh the fixtures: `git archive v2.0.0 examples`, then `voltaic build` with
//! the 2.0.0 binary for each `.vrs`.

mod support;

use std::path::{Path, PathBuf};
use std::process::{Command, Output};

/// The programs §6.7 covers.
const MANUAL: [&str; 3] = ["ascription", "coalesce", "fallible"];

/// Programs a 4.0 rewrite refuses for a reason its design already names, with the
/// rewrite. Doc 142 §2.4: the file keeps the prefix of rewrites that passed, so it
/// must still print what it printed. `strings`, which holds `String::from("inner")`
/// in a string hole, was refused at `dotted` until the rewrite opened a space before
/// the bracket (#505). Since `voltaic migrate` runs the 4.0 rewrites over the text its
/// 3.0 pass wrote, in the same run (#513), these four reach a rewrite that names
/// what is left for a person: a blanket instance over a type variable, a same-depth
/// `:=`, a local instance, and an update of an unnamed record. `specialised`, whose instances are over
/// type constructors this file does not declare, was among them until #789: those
/// now become top-level blocks. `class`, whose move reordered its `impl`s, and
/// `receiver`, whose class is declared below its type, were among them until the
/// owner's ruling of 2027-01-01 on #523 let a top-level block stand anywhere in
/// the file that declares its type, so `headers` deletes the word in place.
/// `local` declares a class and its instance inside a function body, whose 4.0
/// block goes under the local `data`; `headers` reaches only the top level, and
/// since the `instance` header is refused it names the local one as manual.
const REFUSED_4: [(&str, &str); 4] = [
  ("binder", "headers"),
  ("control", "reassign"),
  ("local", "headers"),
  ("record", "record"),
];

/// Programs holding a construct #536's census removed (`docs/DECLINED.md`): a
/// declared operator, `over` and a pattern synonym. The first run's 3.x passes
/// leave them in place, so the guide's second run, the 4.0 default pass, is what
/// writes the call, the assignment and the pattern, and only then does the file
/// build again.
const CULLED: [&str; 3] = ["operator", "optic", "synonym"];

fn fixtures() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/migrate/v2")
}

fn read(path: &Path) -> String {
  std::fs::read_to_string(path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// Every program of the corpus, by name.
fn corpus() -> Vec<String> {
  let mut names: Vec<String> = std::fs::read_dir(fixtures())
    .expect("the corpus directory should exist")
    .flatten()
    .filter_map(|entry| {
      let name = entry.file_name().to_string_lossy().to_string();
      name.strip_suffix(".stdout").map(str::to_string)
    })
    .collect();
  names.sort();
  names
}

/// A scratch directory holding `<name>.vlt` and `<name>.vrs`, copied from the
/// fixtures `<from>.vlt` and `<from>.vrs`.
fn scratch(name: &str, from: &str) -> PathBuf {
  let dir = std::env::temp_dir().join(format!(
    "voltaic-migrate-v2-{name}-{}-{}",
    from.replace(['.', '/'], "-"),
    std::process::id()
  ));
  std::fs::remove_dir_all(&dir).ok();
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  for extension in ["vlt", "vrs"] {
    std::fs::copy(
      fixtures().join(format!("{from}.{extension}")),
      dir.join(format!("{name}.{extension}")),
    )
    .expect("should copy the fixture");
  }
  dir
}

fn voltaic(args: &[&str], dir: &Path) -> Output {
  Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(args)
    .current_dir(dir)
    .output()
    .expect("should run the voltaic binary")
}

/// Migrate `<name>.vlt` in `dir` as the guide says. The answer is the default
/// pass's: whether it succeeded, and what it printed. A file the default pass
/// took to 4.0 then takes the two rewrites held to the tests, `--only continue`
/// and `--only return`, as `docs/MIGRATION.md` §3.12 runs them last: `return` is
/// refused since #526, so a 2.0 program that wrote one builds only after them.
fn migrate(name: &str, dir: &Path) -> (bool, String) {
  let file = format!("{name}.vlt");
  voltaic(&["migrate", "--interpolation", &file], dir);
  let mut out = voltaic(&["migrate", &file], dir);
  if CULLED.contains(&name) && out.status.success() {
    out = voltaic(&["migrate", &file], dir);
  }
  let mut said = format!(
    "{}{}",
    String::from_utf8_lossy(&out.stdout),
    String::from_utf8_lossy(&out.stderr)
  );
  if out.status.success() {
    for only in ["continue", "return"] {
      let held = voltaic(&["migrate", "--only", only, &file], dir);
      said.push_str(&String::from_utf8_lossy(&held.stdout));
      said.push_str(&String::from_utf8_lossy(&held.stderr));
    }
  }
  (out.status.success(), said)
}

/// What the migrated `<name>.vlt` prints, or why it does not get that far. A
/// program in `REFUSED_4` stopped partway through the 4.0 pass and is still
/// 3.x, which batch 10 refuses to build (doc 142 §9 OQ5), so it is read the
/// migrator's way.
fn printed(name: &str, dir: &Path) -> Result<String, String> {
  let source = dir.join(format!("{name}.vlt"));
  std::fs::remove_file(dir.join(format!("{name}.vrs"))).ok();
  let partway = REFUSED_4.iter().any(|(program, _)| program == &name);
  let case = std::panic::catch_unwind(|| {
    if partway {
      support::transpile_retired(&source, name).run()
    } else {
      support::transpile_path(&source).run()
    }
  });
  case.map_err(|_| format!("{name}: the migrated file does not build, compile and run"))
}

#[test]
fn every_v2_example_migrates_and_prints_what_it_printed() {
  if support::skip_without_rustc("every_v2_example_migrates_and_prints_what_it_printed") {
    return;
  }
  let names = corpus();
  assert_eq!(names.len(), 57, "the 2.0 corpus is 57 programs");
  let mut failures = Vec::new();
  for name in &names {
    let from = if MANUAL.contains(&name.as_str()) {
      format!("{name}.prepared")
    } else {
      name.clone()
    };
    let dir = scratch(name, &from);
    let (migrated, said) = migrate(name, &dir);
    let known = REFUSED_4
      .iter()
      .find(|(program, _)| program == name)
      .map(|(_, rewrite)| format!("the 4.0 rewrite `{rewrite}` refused"));
    if let Some(refusal) = &known {
      if migrated || !said.contains(refusal.as_str()) {
        failures.push(format!("{name}: expected {refusal}:\n{said}"));
        continue;
      }
    } else if !migrated {
      failures.push(format!("{name}: not migrated:\n{said}"));
      continue;
    }
    match printed(name, &dir) {
      Ok(out) if out == read(&fixtures().join(format!("{name}.stdout"))) => {}
      Ok(out) => failures.push(format!("{name}: prints something else:\n{out}")),
      Err(why) => failures.push(why),
    }
    std::fs::remove_dir_all(&dir).ok();
  }
  assert!(
    failures.is_empty(),
    "{} of {} programs of the 2.0 corpus do not migrate:\n{}",
    failures.len(),
    names.len(),
    failures.join("\n")
  );
}

#[test]
fn a_relowered_construct_is_reported_manual_and_the_file_is_untouched() {
  for name in MANUAL {
    let dir = scratch(name, name);
    let before = read(&dir.join(format!("{name}.vlt")));
    let (migrated, said) = migrate(name, &dir);
    assert!(!migrated, "{name} should be refused:\n{said}");
    assert!(
      said.contains("manual: the file holds") && said.contains("docs/MIGRATION.md §6.7"),
      "{name} should be reported manual, with the guide's section:\n{said}"
    );
    assert_eq!(
      read(&dir.join(format!("{name}.vlt"))),
      before,
      "{name} was refused, so it must be exactly as it was"
    );
    std::fs::remove_dir_all(&dir).ok();
  }
}

/// Industrial/voltaic#654: `--interpolation` is gated like the default pass.
/// `gate/twice.vlt` is 3.0 source beside the Rust it builds, so its `{n}` is a hole.
/// Read by the 2.0 rules it is a literal brace, and the pass would double it, which
/// prints `{n}` where the program printed a number. The gate refuses that and the
/// file stays as it was.
#[test]
fn an_interpolation_rewrite_that_changes_the_rust_is_refused() {
  let dir = scratch("twice", "gate/twice");
  let before = read(&dir.join("twice.vlt"));
  let out = voltaic(&["migrate", "--interpolation", "twice.vlt"], &dir);
  let said = String::from_utf8_lossy(&out.stdout).to_string();
  assert!(!out.status.success(), "{said}");
  assert!(
    said.contains("twice.vlt: refused: against twice.vrs: the generated Rust differs"),
    "{said}"
  );
  assert!(
    said.contains("0 rewritten, 0 left for the default pass, 1 refused"),
    "{said}"
  );
  assert_eq!(read(&dir.join("twice.vlt")), before);
  std::fs::remove_dir_all(&dir).ok();
}

/// With no recorded Rust and no `--original`, there is nothing to compare with, and
/// the pass refuses instead of writing unchecked.
#[test]
fn an_interpolation_rewrite_with_nothing_to_compare_against_is_refused() {
  let dir = scratch("unrecorded", "gate/twice");
  std::fs::remove_file(dir.join("unrecorded.vrs")).expect("should remove the record");
  let before = read(&dir.join("unrecorded.vlt"));
  let out = voltaic(&["migrate", "--interpolation", "unrecorded.vlt"], &dir);
  let said = String::from_utf8_lossy(&out.stdout).to_string();
  assert!(!out.status.success(), "{said}");
  assert!(said.contains("pass `--original"), "{said}");
  assert_eq!(read(&dir.join("unrecorded.vlt")), before);
  std::fs::remove_dir_all(&dir).ok();
}

/// The guide names the three constructs, so the section the refusal points at exists
/// and says what to do.
#[test]
fn the_guide_documents_the_manual_constructs() {
  let guide = read(&Path::new(env!("CARGO_MANIFEST_DIR")).join("../../docs/MIGRATION.md"));
  let section = guide
    .split("### 6.7")
    .nth(1)
    .expect("docs/MIGRATION.md should have a §6.7");
  for construct in ["`??`", "`catch`", "`try`", "unwrap_or"] {
    assert!(
      section.contains(construct),
      "docs/MIGRATION.md §6.7 should name {construct}"
    );
  }
}
