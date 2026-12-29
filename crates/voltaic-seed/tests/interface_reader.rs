//! The seeds read every interface file the tree tracks (#529, doc 143 §1.6).
//!
//! `./bootstrap.sh` runs `seed/voltaic-g2.wasm` and `seed/voltaic-g4.wasm` over
//! the crates' `vlt/` trees, and both resolve against the **tracked** interface
//! files beside the sources. Both blobs carry the voltaic 3 reader, which knows
//! the sidecar's old kinds and skips a line it cannot read. Voltaic 4's
//! interface file adds kinds — the header, `edition`, `variant`, `instance`,
//! `macro` and `hash` lines — and every one of them is shaped so that the old
//! reader skips it rather than misreading it (doc 143 §1.8, `docs/INTERFACE.md`
//! §2.2). That is why the format needed no seed refresh.
//!
//! This test is that property as a gate rather than an assumption. It stages
//! every crate named in `seed/GENERATION` twice in a scratch workspace: once
//! with the interface files as tracked, once with each one cut down to the kinds
//! the seeds know. Each crate is then compiled by its generation's blob in both
//! workspaces, and the generated Rust must be byte-identical. A new kind shaped
//! so that the old reader takes it for a contract, a member or a judgement
//! changes a byte here, and the fix is to reshape the line or to refresh the seed.
//!
//! `tests/fixtures/interface_names/` adds the shapes the compiler's own crates
//! do not publish: functions named `requires` and `ensures`, which the old
//! reader would take for a contract if a new kind put either word second, an
//! enumeration's variants and an exported macro.

use std::path::{Path, PathBuf};
use std::process::Command;

fn workspace_root() -> PathBuf {
  PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

/// `(crate, generation)` for every line of `seed/GENERATION`.
fn listed() -> Vec<(String, String)> {
  let text = std::fs::read_to_string(workspace_root().join("seed/GENERATION"))
    .expect("seed/GENERATION is tracked");
  text
    .lines()
    .map(|line| line.split('#').next().unwrap_or("").trim())
    .filter(|line| !line.is_empty())
    .map(|line| {
      let words: Vec<&str> = line.split_whitespace().collect();
      (words[0].to_string(), words[2].to_string())
    })
    .collect()
}

/// A line of a kind voltaic 4 added, which the seeds' reader does not know.
fn is_new_kind(line: &str) -> bool {
  let words: Vec<&str> = line.split(' ').collect();
  line.starts_with("# voltaic interface ")
    || line.starts_with("edition ")
    || line.starts_with("hash ")
    || line.starts_with("instance ")
    || (words.len() == 2 && words[1] == "macro")
    || (words.len() == 3 && words[1] == "variant" && words[0].contains('.'))
}

fn copy_tree(from: &Path, to: &Path, cut: bool, counted: &mut usize) {
  std::fs::create_dir_all(to).expect("should create the staged directory");
  for entry in std::fs::read_dir(from)
    .expect("should read a vlt/ tree")
    .flatten()
  {
    let path = entry.path();
    let target = to.join(entry.file_name());
    if path.is_dir() {
      copy_tree(&path, &target, cut, counted);
      continue;
    }
    let name = path.to_string_lossy().to_string();
    if !name.ends_with(".sig") {
      std::fs::copy(&path, &target).expect("should copy a source");
      continue;
    }
    let text = std::fs::read_to_string(&path).expect("should read an interface file");
    let new = text.lines().filter(|l| is_new_kind(l)).count();
    *counted += new;
    let written: String = if cut {
      text
        .lines()
        .filter(|l| !is_new_kind(l))
        .map(|l| format!("{l}\n"))
        .collect()
    } else {
      text
    };
    std::fs::write(&target, written).expect("should write an interface file");
  }
}

/// A scratch workspace: the repository's `Cargo.toml` and `Cargo.lock`, which
/// is where a dotted path learns its dependencies, and `crates/<name>/` with its
/// manifest and `vlt/` for every crate, which is the layout `workspace_above`
/// resolves a crate import through.
fn stage(root: &Path, crates: &[(String, PathBuf)], cut: bool) -> usize {
  let _ = std::fs::remove_dir_all(root);
  std::fs::create_dir_all(root).expect("should create the scratch workspace");
  let repo = workspace_root();
  for file in ["Cargo.toml", "Cargo.lock"] {
    std::fs::copy(repo.join(file), root.join(file)).expect("should copy the workspace's manifest");
  }
  let mut counted = 0;
  for (name, vlt) in crates {
    copy_tree(
      vlt,
      &root.join("crates").join(name).join("vlt"),
      cut,
      &mut counted,
    );
    let manifest = repo.join("crates").join(name).join("Cargo.toml");
    if manifest.is_file() {
      std::fs::copy(&manifest, root.join("crates").join(name).join("Cargo.toml"))
        .expect("should copy a crate's manifest");
    }
  }
  counted
}

fn compile(generation: &str, workspace: &Path, name: &str, out: &Path) -> Result<(), String> {
  let blob = workspace_root().join(format!("seed/voltaic-{generation}.wasm"));
  let vlt = workspace.join("crates").join(name).join("vlt");
  let _ = std::fs::remove_dir_all(out);
  std::fs::create_dir_all(out).expect("should create the output directory");
  let run = Command::new("wasmtime")
    .arg("run")
    .arg("--dir")
    .arg(workspace)
    .arg("--dir")
    .arg(out)
    .arg(&blob)
    .arg(&vlt)
    .arg(out)
    .current_dir(workspace)
    .output()
    .expect("should run wasmtime — devenv.nix pins it");
  if run.status.success() {
    Ok(())
  } else {
    Err(String::from_utf8_lossy(&run.stderr).into_owned())
  }
}

/// The generated `.rs` under `dir`. The source maps beside them are left out:
/// they name the staged source by its absolute path, which differs by staging.
fn files(dir: &Path) -> Vec<(PathBuf, Vec<u8>)> {
  let mut found = Vec::new();
  let mut pending = vec![dir.to_path_buf()];
  while let Some(at) = pending.pop() {
    for entry in std::fs::read_dir(&at).into_iter().flatten().flatten() {
      let path = entry.path();
      if path.is_dir() {
        pending.push(path);
      } else if path.extension().is_some_and(|e| e == "rs") {
        let bytes = std::fs::read(&path).expect("should read generated Rust");
        found.push((
          path.strip_prefix(dir).expect("under dir").to_path_buf(),
          bytes,
        ));
      }
    }
  }
  found.sort();
  found
}

/// The first file and line where two generated trees differ, if they do.
fn first_difference(left: &Path, right: &Path) -> Option<String> {
  let ours = files(left);
  let theirs = files(right);
  let names = |set: &[(PathBuf, Vec<u8>)]| set.iter().map(|f| f.0.clone()).collect::<Vec<_>>();
  if names(&ours) != names(&theirs) {
    return Some("the two runs wrote different files".to_string());
  }
  for (one, other) in ours.iter().zip(theirs.iter()) {
    if one.1 == other.1 {
      continue;
    }
    let a = String::from_utf8_lossy(&one.1).into_owned();
    let b = String::from_utf8_lossy(&other.1).into_owned();
    let line = a
      .lines()
      .zip(b.lines())
      .position(|(x, y)| x != y)
      .unwrap_or(a.lines().count().min(b.lines().count()));
    return Some(format!(
      "{} line {}:\n    tracked: {}\n    cut:     {}",
      one.0.display(),
      line + 1,
      a.lines().nth(line).unwrap_or(""),
      b.lines().nth(line).unwrap_or("")
    ));
  }
  None
}

#[test]
fn the_seed_reads_every_interface_file() {
  let root = workspace_root();
  let mut jobs: Vec<(String, String)> = listed();
  let mut crates: Vec<(String, PathBuf)> = jobs
    .iter()
    .map(|(name, _)| (name.clone(), root.join("crates").join(name).join("vlt")))
    .collect();
  crates.push((
    "interface-names".to_string(),
    root.join("crates/voltaic-seed/tests/fixtures/interface_names/vlt"),
  ));
  let mut generations: Vec<String> = jobs.iter().map(|j| j.1.clone()).collect();
  generations.sort();
  generations.dedup();
  for generation in &generations {
    jobs.push(("interface-names".to_string(), generation.clone()));
  }

  let scratch = std::env::temp_dir().join(format!("voltaic-seed-interface-{}", std::process::id()));
  let tracked = scratch.join("tracked");
  let cut = scratch.join("cut");
  let new_lines = stage(&tracked, &crates, false);
  stage(&cut, &crates, true);
  assert!(
    new_lines > 0,
    "no tracked interface file has a voltaic 4 kind, so this test compares nothing"
  );

  let threads = std::thread::available_parallelism()
    .map(|n| n.get())
    .unwrap_or(2)
    .clamp(1, 4);
  let queue = std::sync::Mutex::new(jobs.clone());
  let failures = std::sync::Mutex::new(Vec::<String>::new());
  std::thread::scope(|scope| {
    for _ in 0..threads {
      scope.spawn(|| {
        loop {
          let Some((name, generation)) = queue.lock().expect("the queue").pop() else {
            break;
          };
          let left = scratch
            .join("out-tracked")
            .join(format!("{name}-{generation}"));
          let right = scratch.join("out-cut").join(format!("{name}-{generation}"));
          let verdict = match (
            compile(&generation, &tracked, &name, &left),
            compile(&generation, &cut, &name, &right),
          ) {
            (Ok(()), Ok(())) => first_difference(&left, &right).map(|at| {
              format!(
                "{name}: the {generation} seed generates different Rust once the interface \
                 files lose their voltaic 4 lines, so it misreads one of them: {at}"
              )
            }),
            (Err(e), Ok(())) | (Ok(()), Err(e)) => Some(format!(
              "{name}: the {generation} seed compiles one staging and not the other:\n{e}"
            )),
            (Err(_), Err(_)) if name == "interface-names" && generation != "g4" => None,
            (Err(e), Err(_)) => Some(format!(
              "{name}: the {generation} seed compiles neither staging:\n{e}"
            )),
          };
          if let Some(said) = verdict {
            failures.lock().expect("the failures").push(said);
          }
        }
      });
    }
  });
  let failed = failures.into_inner().expect("the failures");
  let _ = std::fs::remove_dir_all(&scratch);
  assert!(failed.is_empty(), "{}", failed.join("\n"));
}

#[test]
fn every_new_kind_is_recognised_and_no_old_one_is() {
  for line in [
    "# voltaic interface 1.0 — generated, do not edit",
    "edition 4.0",
    "hash vh1:00ff requires",
    "instance Display Square",
    "loud macro",
    "Shape.Circle variant 1",
  ] {
    assert!(is_new_kind(line), "{line}");
  }
  for line in [
    "peek : Cursor -> Option<char> ! none @ it shared",
    "Point.x field",
    "Point.area method",
    "Shape.area requires &self -> f64",
    "clamp ensures result <= n",
    "Port refines it.0 >= 1 by Port::parse",
    "| both : Functor f => f a -> f a",
    "@lazy TABLE",
  ] {
    assert!(!is_new_kind(line), "{line}");
  }
}
