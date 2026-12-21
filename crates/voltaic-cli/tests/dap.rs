//! Industrial/voltaic#43: a scripted debugger session through `voltaic dap`.
//!
//! The test builds `tests/dap/stepping.vlt` with `voltaic build`, compiles the
//! `.vrs` with `rustc -g`, and drives `voltaic dap` over the Debug Adapter
//! Protocol with `lldb-dap` behind it. It asserts the four things the ticket's
//! acceptance criteria name: a breakpoint set on a `.vlt` line stops there,
//! step-over follows `.vlt` lines, locals carry their source names with the
//! `__vlt_` ones hidden, and a breakpoint on a line with no code moves to the
//! next line that has some.
//!
//! **Linux only, and skipped without `lldb-dap`.** `devenv.nix` provides it; a
//! machine without it prints why the test did nothing rather than failing,
//! because the adapter is an external program and not this repository's code.
//! `docs/127 - 129 - Source Debugging.md` §3 has the decision behind both.

use serde_json::{Value, json};
use std::io::{BufRead, BufReader, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, ChildStdin, Command, Stdio};
use std::sync::mpsc::{Receiver, channel};
use std::time::Duration;

mod support;

const WAIT: Duration = Duration::from_secs(60);

fn fixture() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/dap/stepping.vlt")
}

/// `lldb-dap`, if one answers `--version`.
fn lldb_dap() -> Option<String> {
  let adapter = std::env::var("VOLTAIC_DAP_ADAPTER").unwrap_or_else(|_| "lldb-dap".to_string());
  Command::new(&adapter)
    .arg("--version")
    .output()
    .ok()
    .filter(|o| o.status.success())
    .map(|_| adapter)
}

fn skip(test: &str) -> Option<String> {
  if !cfg!(target_os = "linux") {
    eprintln!("skipping {test}: the scripted debugger session is Linux-only");
    return None;
  }
  if support::skip_without_rustc(test) {
    return None;
  }
  let found = lldb_dap();
  if found.is_none() {
    eprintln!(
      "skipping {test}: no `lldb-dap` answered `--version`; install lldb (devenv.nix provides it) \
       or set VOLTAIC_DAP_ADAPTER"
    );
  }
  found
}

/// The fixture, built and compiled with debug information in a scratch directory.
fn compiled() -> (PathBuf, PathBuf, PathBuf) {
  let dir = std::env::temp_dir().join(format!("voltaic-dap-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  let source = dir.join("stepping.vlt");
  std::fs::copy(fixture(), &source).expect("should copy the fixture");
  let built = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["build", "stepping.vlt"])
    .current_dir(&dir)
    .output()
    .expect("voltaic should run");
  assert!(
    built.status.success(),
    "voltaic build failed:\n{}",
    String::from_utf8_lossy(&built.stderr)
  );
  let program = dir.join("stepping");
  let compiled = Command::new(support::rustc())
    .args(["-g", "-C", "opt-level=0", "--edition", "2024", "-o"])
    .arg(&program)
    .arg(dir.join("stepping.vrs"))
    .output()
    .expect("rustc should run");
  assert!(
    compiled.status.success(),
    "rustc failed:\n{}",
    String::from_utf8_lossy(&compiled.stderr)
  );
  let source = std::fs::canonicalize(&source).expect("the fixture should canonicalise");
  (dir, source, program)
}

struct Session {
  child: Child,
  input: ChildStdin,
  arrivals: Receiver<Value>,
  seen: Vec<Value>,
  seq: i64,
}

impl Session {
  fn start(adapter: &str, dir: &Path) -> Self {
    let mut child = Command::new(env!("CARGO_BIN_EXE_voltaic"))
      .args(["dap", "--adapter", adapter])
      .current_dir(dir)
      .stdin(Stdio::piped())
      .stdout(Stdio::piped())
      .stderr(Stdio::inherit())
      .spawn()
      .expect("voltaic dap should start");
    let input = child.stdin.take().expect("a stdin");
    let output = child.stdout.take().expect("a stdout");
    let (sender, arrivals) = channel();
    std::thread::spawn(move || {
      let mut reader = BufReader::new(output);
      while let Some(message) = read(&mut reader) {
        if sender.send(message).is_err() {
          break;
        }
      }
    });
    Self {
      child,
      input,
      arrivals,
      seen: Vec::new(),
      seq: 0,
    }
  }

  fn send(&mut self, command: &str, arguments: Value) -> i64 {
    self.seq += 1;
    let message =
      json!({ "seq": self.seq, "type": "request", "command": command, "arguments": arguments });
    let text = message.to_string();
    write!(self.input, "Content-Length: {}\r\n\r\n{text}", text.len()).expect("should write");
    self.input.flush().expect("should flush");
    self.seq
  }

  /// The first message `wanted` accepts, reading until one arrives.
  fn wait(&mut self, what: &str, wanted: impl Fn(&Value) -> bool) -> Value {
    if let Some(at) = self.seen.iter().position(&wanted) {
      return self.seen.remove(at);
    }
    loop {
      let message = self.arrivals.recv_timeout(WAIT).unwrap_or_else(|_| {
        panic!(
          "timed out waiting for {what}; the session so far:\n{:#?}",
          self.seen
        )
      });
      if wanted(&message) {
        return message;
      }
      self.seen.push(message);
    }
  }

  fn request(&mut self, command: &str, arguments: Value) -> Value {
    let seq = self.send(command, arguments);
    let answer = self.wait(&format!("the `{command}` response"), |m| {
      m["type"] == "response" && m["request_seq"] == seq
    });
    assert_eq!(answer["success"], true, "`{command}` failed: {answer:#}");
    answer
  }

  fn event(&mut self, name: &str) -> Value {
    let name = name.to_string();
    self.wait(&format!("the `{name}` event"), move |m| {
      m["type"] == "event" && m["event"] == name.as_str()
    })
  }

  /// The top frames of the stopped thread: `(path, line, name)` each.
  fn frames(&mut self, thread: &Value) -> Vec<(String, u64, String)> {
    let answer = self.request(
      "stackTrace",
      json!({ "threadId": thread, "startFrame": 0, "levels": 2 }),
    );
    answer["body"]["stackFrames"]
      .as_array()
      .expect("frames")
      .iter()
      .map(|f| {
        (
          f["source"]["path"].as_str().unwrap_or("").to_string(),
          f["line"].as_u64().unwrap_or(0),
          f["name"].as_str().unwrap_or("").to_string(),
        )
      })
      .collect()
  }

  fn stopped(&mut self) -> Value {
    let stop = self.event("stopped");
    stop["body"]["threadId"].clone()
  }
}

impl Drop for Session {
  fn drop(&mut self) {
    let _ = self.child.kill();
    let _ = self.child.wait();
  }
}

fn read(reader: &mut impl BufRead) -> Option<Value> {
  let mut length = None;
  loop {
    let mut line = String::new();
    if reader.read_line(&mut line).ok()? == 0 {
      return None;
    }
    let line = line.trim_end();
    if line.is_empty() && length.is_some() {
      break;
    }
    if let Some(rest) = line.strip_prefix("Content-Length:") {
      length = rest.trim().parse::<usize>().ok();
    }
  }
  let mut body = vec![0; length?];
  reader.read_exact(&mut body).ok()?;
  serde_json::from_slice(&body).ok()
}

#[test]
fn a_breakpoint_on_a_vlt_line_stops_there_and_step_over_follows_vlt_lines() {
  let Some(adapter) =
    skip("a_breakpoint_on_a_vlt_line_stops_there_and_step_over_follows_vlt_lines")
  else {
    return;
  };
  let (dir, source, program) = compiled();
  let shown = source.display().to_string();
  let mut session = Session::start(&adapter, &dir);

  session.request(
    "initialize",
    json!({ "adapterID": "voltaic", "pathFormat": "path", "linesStartAt1": true, "columnsStartAt1": true }),
  );
  session.send(
    "launch",
    json!({ "program": program, "cwd": dir, "stopOnEntry": false }),
  );
  session.event("initialized");

  // Line 12 is blank, so the breakpoint moves to line 13; line 18 is the
  // body's `()`, which emits no Rust, and nothing after it does either.
  let set = session.request(
    "setBreakpoints",
    json!({ "source": { "path": shown }, "breakpoints": [{ "line": 12 }, { "line": 18 }] }),
  );
  let placed = set["body"]["breakpoints"].as_array().expect("breakpoints");
  assert_eq!(placed.len(), 2, "{set:#}");
  assert_eq!(placed[0]["verified"], true, "{set:#}");
  assert_eq!(
    placed[0]["line"], 13,
    "the blank line's breakpoint should move to 13: {set:#}"
  );
  assert_eq!(placed[0]["source"]["path"], shown.as_str(), "{set:#}");
  assert_eq!(placed[1]["verified"], false, "{set:#}");
  assert!(
    placed[1]["message"]
      .as_str()
      .is_some_and(|m| m.starts_with("error[VLT0192]")),
    "{set:#}"
  );

  session.request("configurationDone", json!({}));
  let thread = session.stopped();
  let top = session.frames(&thread);
  assert_eq!(
    (top[0].0.as_str(), top[0].1),
    (shown.as_str(), 13),
    "{top:?}"
  );

  // Into `add`: its first statement, with `main`'s call below it.
  session.request("stepIn", json!({ "threadId": thread }));
  let thread = session.stopped();
  let top = session.frames(&thread);
  assert_eq!(
    (top[0].0.as_str(), top[0].1),
    (shown.as_str(), 6),
    "{top:?}"
  );
  assert!(top[0].2.contains("add"), "{top:?}");
  assert_eq!(
    (top[1].0.as_str(), top[1].1),
    (shown.as_str(), 13),
    "{top:?}"
  );

  // Out of `add`, back to the call it returns into, and down `main` one
  // `.vlt` line per step. Line 16's ascription is a block of four Rust lines
  // holding a `__vlt_t`, and lldb's line table steps through three of them
  // (19, 20, then 18 for the call), so the one step-over from 16 to 17 is
  // three Rust-level `next`s the proxy repeats on the client's behalf.
  let mut thread = thread;
  for expected in [7, 13, 14, 15, 16, 17] {
    session.request("next", json!({ "threadId": thread }));
    thread = session.stopped();
    let top = session.frames(&thread);
    assert_eq!(
      (top[0].0.as_str(), top[0].1),
      (shown.as_str(), expected),
      "{top:?}"
    );
  }

  // Locals under their source names, and no generated binder among them.
  let trace = session.request(
    "stackTrace",
    json!({ "threadId": thread, "startFrame": 0, "levels": 1 }),
  );
  let frame = trace["body"]["stackFrames"][0]["id"].clone();
  let scopes = session.request("scopes", json!({ "frameId": frame }));
  let locals = scopes["body"]["scopes"][0]["variablesReference"].clone();
  let variables = session.request("variables", json!({ "variablesReference": locals }));
  let names: Vec<&str> = variables["body"]["variables"]
    .as_array()
    .expect("variables")
    .iter()
    .filter_map(|v| v["name"].as_str())
    .collect();
  for wanted in ["x", "y", "total"] {
    assert!(
      names.contains(&wanted),
      "`{wanted}` should be a local: {names:?}"
    );
  }
  assert!(
    names.iter().all(|n| !n.starts_with("__vlt_")),
    "generated binders should be hidden: {names:?}"
  );

  session.request("continue", json!({ "threadId": thread }));
  session.event("exited");
  let _ = session.send("disconnect", json!({ "terminateDebuggee": true }));
  let _ = std::fs::remove_dir_all(&dir);
}
