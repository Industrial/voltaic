//! Industrial/voltaic#43: a scripted debugger session through `voltaic dap`.
//!
//! The test builds `tests/dap/stepping.vlt.md` with `voltaic build`, compiles the
//! `.vrs` with `rustc -g`, and drives `voltaic dap` over the Debug Adapter
//! Protocol with `lldb-dap` behind it. It asserts the four things the ticket's
//! acceptance criteria name: a breakpoint set on a `.vlt` line stops there,
//! step-over follows `.vlt` lines, locals carry their source names with the
//! `__vlt_` ones hidden, and a breakpoint on a line with no code moves to the
//! next line that has some.
//!
//! A second fixture, `tests/dap/binders.vlt.md`, stops inside a closure the
//! compiler wrote, where a `__vlt_1` really is in scope: it is absent by
//! default and present, marked `virtual`, under `showGenerated`.
//!
//! **The session is also a file.** `tests/dap/session.transcript` is what the
//! client sent and what `voltaic dap` answered, compared as exact text and
//! rewritten under `VOLTAIC_UPDATE=1`. It is the evidence the ticket's REVIEW
//! step asks for in the form a session without a screen can produce; doc 127
//! §10 says what it does and does not stand in for.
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

fn fixture(name: &str) -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/dap")
    .join(format!("{name}.vlt.md"))
}

/// The recorded session: what the client sent and what `voltaic dap` answered,
/// reduced to the parts the proxy is responsible for.
fn transcript_path() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/dap/session.transcript")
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

/// A fixture, built and compiled with debug information in a scratch directory.
fn compiled(name: &str) -> (PathBuf, PathBuf, PathBuf) {
  let dir = std::env::temp_dir().join(format!("voltaic-dap-{}", std::process::id()));
  std::fs::create_dir_all(&dir).expect("should create a scratch directory");
  let source = dir.join(format!("{name}.vlt.md"));
  std::fs::copy(fixture(name), &source).expect("should copy the fixture");
  let built = Command::new(env!("CARGO_BIN_EXE_voltaic"))
    .args(["build", &format!("{name}.vlt.md")])
    .current_dir(&dir)
    .output()
    .expect("voltaic should run");
  assert!(
    built.status.success(),
    "voltaic build failed:\n{}",
    String::from_utf8_lossy(&built.stderr)
  );
  let program = dir.join(name);
  let compiled = Command::new(support::rustc())
    .args(["-g", "-C", "opt-level=0", "--edition", "2024", "-o"])
    .arg(&program)
    .arg(dir.join(format!("{name}.vrs")))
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
  source: String,
  transcript: Vec<String>,
}

/// A function's name as the transcript shows it: without the crate, and
/// without the symbol hash some debuggers leave on the end.
fn short(name: &str) -> String {
  let mut parts: Vec<&str> = name.split("::").collect();
  let hashed = |part: &str| {
    part.len() == 17 && part.starts_with('h') && part[1..].chars().all(|c| c.is_ascii_hexdigit())
  };
  if parts.last().is_some_and(|last| hashed(last)) {
    parts.pop();
  }
  if parts.len() > 1 {
    parts.remove(0);
  }
  parts.join("::")
}

impl Session {
  fn start(adapter: &str, dir: &Path, source: &Path) -> Self {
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
      source: source.display().to_string(),
      transcript: Vec::new(),
    }
  }

  fn note(&mut self, line: impl Into<String>) {
    self.transcript.push(line.into());
  }

  /// The source's file name, which is how the transcript names it: the
  /// scratch directory differs from run to run.
  fn file(&self) -> String {
    Path::new(&self.source)
      .file_name()
      .map(|n| n.to_string_lossy().into_owned())
      .unwrap_or_default()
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

  /// The top frame's locals: `(name, value, presentation kind)` each.
  fn locals(&mut self, thread: &Value) -> Vec<(String, String, String)> {
    let trace = self.request(
      "stackTrace",
      json!({ "threadId": thread, "startFrame": 0, "levels": 1 }),
    );
    let frame = trace["body"]["stackFrames"][0]["id"].clone();
    let scopes = self.request("scopes", json!({ "frameId": frame }));
    let locals = scopes["body"]["scopes"][0]["variablesReference"].clone();
    let variables = self.request("variables", json!({ "variablesReference": locals }));
    variables["body"]["variables"]
      .as_array()
      .expect("variables")
      .iter()
      .map(|v| {
        (
          v["name"].as_str().unwrap_or("").to_string(),
          v["value"].as_str().unwrap_or("").to_string(),
          v["presentationHint"]["kind"]
            .as_str()
            .unwrap_or("")
            .to_string(),
        )
      })
      .collect()
  }

  /// Sends a step or a continue and writes it into the transcript.
  fn resume(&mut self, command: &str, thread: &Value) {
    self.note(format!("> {command}"));
    self.request(command, json!({ "threadId": thread }));
  }

  /// Waits for the next stop and writes it into the transcript: the reason,
  /// the frames on the source's lines among the top two, and the top frame's
  /// named locals (a closure's environment has no name, and its value is an
  /// address). Answers the thread, the frames and the locals.
  fn stopped(&mut self) -> Stop {
    let stop = self.event("stopped");
    let thread = stop["body"]["threadId"].clone();
    let reason = stop["body"]["reason"].as_str().unwrap_or("?").to_string();
    let frames = self.frames(&thread);
    let locals = self.locals(&thread);
    let file = self.file();
    self.note(format!("< stopped ({reason})"));
    for (path, line, name) in &frames {
      if *path == self.source {
        self.note(format!("    at {file}:{line} in {}", short(name)));
      }
    }
    let mut shown: Vec<String> = locals
      .iter()
      .filter(|(name, _, _)| name.starts_with(|c: char| c.is_alphabetic() || c == '_'))
      .map(|(name, value, kind)| match kind.as_str() {
        "" => format!("{name} = {value}"),
        kind => format!("{name} = {value} ({kind})"),
      })
      .collect();
    shown.sort();
    self.note(match shown.is_empty() {
      true => "    locals: none".to_string(),
      false => format!("    locals: {}", shown.join(", ")),
    });
    Stop {
      thread,
      frames,
      locals,
    }
  }

  /// Sets breakpoints on the source's lines and writes where each went.
  fn breakpoints(&mut self, lines: &[u64]) -> Value {
    let file = self.file();
    let listed: Vec<String> = lines.iter().map(u64::to_string).collect();
    self.note(format!("> setBreakpoints {file}: {}", listed.join(", ")));
    let wanted: Vec<Value> = lines.iter().map(|line| json!({ "line": line })).collect();
    let set = self.request(
      "setBreakpoints",
      json!({ "source": { "path": self.source }, "breakpoints": wanted }),
    );
    let placed = set["body"]["breakpoints"].as_array().expect("breakpoints");
    for (asked, one) in lines.iter().zip(placed) {
      let line = match one["verified"] == true {
        true => format!("< line {asked}: verified at {file}:{}", one["line"]),
        false => format!(
          "< line {asked}: refused, {}",
          one["message"]
            .as_str()
            .unwrap_or("")
            .replace(&self.source, &file)
        ),
      };
      self.transcript.push(line);
    }
    set
  }

  /// `initialize` and `launch`, up to the `initialized` event.
  fn launch(&mut self, program: &Path, dir: &Path, options: &[(&str, Value)]) {
    self.request(
      "initialize",
      json!({ "adapterID": "voltaic", "pathFormat": "path", "linesStartAt1": true, "columnsStartAt1": true }),
    );
    let mut arguments = json!({ "program": program, "cwd": dir, "stopOnEntry": false });
    let mut shown = Vec::new();
    for (key, value) in options {
      arguments[*key] = value.clone();
      shown.push(format!(" {key}={value}"));
    }
    let name = program
      .file_name()
      .map(|n| n.to_string_lossy().into_owned())
      .unwrap_or_default();
    self.note(format!("> launch {name}{}", shown.concat()));
    self.send("launch", arguments);
    self.event("initialized");
  }

  /// Runs the program to its end and disconnects.
  fn finish(&mut self, thread: &Value) {
    self.resume("continue", thread);
    self.event("exited");
    self.note("< exited");
    let _ = self.send("disconnect", json!({ "terminateDebuggee": true }));
  }
}

/// One stop: the thread, its top frames as `(path, line, name)`, and the top
/// frame's locals as `(name, value, presentation kind)`.
struct Stop {
  thread: Value,
  frames: Vec<(String, u64, String)>,
  locals: Vec<(String, String, String)>,
}

/// Compares the session with the committed transcript, or rewrites it and
/// fails under `VOLTAIC_UPDATE`, so a changed transcript is always reviewed.
fn check_transcript(sessions: &[(&str, &[String])]) {
  let mut actual = String::from(
    "# A debugger session through `voltaic dap`, with `lldb-dap` behind it.\n# Written by `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test dap`; `>` is what the\n# editor sent, `<` is what `voltaic dap` answered. Every position is a `.vlt` line,\n# and the locals are the top frame's, by name.\n",
  );
  for (title, lines) in sessions {
    actual.push_str(&format!("\n## {title}\n\n"));
    for line in *lines {
      actual.push_str(line);
      actual.push('\n');
    }
  }
  let path = transcript_path();
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, &actual).expect("should write the transcript");
    panic!(
      "rewrote {}; review the change and run again without VOLTAIC_UPDATE",
      path.display()
    );
  }
  let expected = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  assert_eq!(
    actual,
    expected,
    "the session no longer matches {}; if the change is intended, rewrite it with VOLTAIC_UPDATE=1",
    path.display()
  );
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

/// Breakpoints, stepping and locals over `stepping.vlt.md`.
fn stepping_session(adapter: &str) -> Vec<String> {
  let (dir, source, program) = compiled("stepping");
  let shown = source.display().to_string();
  let mut session = Session::start(adapter, &dir, &source);
  session.launch(&program, &dir, &[]);

  // Line 15 is blank, so the breakpoint moves to line 16; line 21 is the
  // body's `()`, which emits no Rust, and nothing after it does either.
  let set = session.breakpoints(&[15, 21]);
  let placed = set["body"]["breakpoints"].as_array().expect("breakpoints");
  assert_eq!(placed.len(), 2, "{set:#}");
  assert_eq!(placed[0]["verified"], true, "{set:#}");
  assert_eq!(
    placed[0]["line"], 16,
    "the blank line's breakpoint should move to 16: {set:#}"
  );
  assert_eq!(placed[0]["source"]["path"], shown.as_str(), "{set:#}");
  assert_eq!(placed[1]["verified"], false, "{set:#}");
  assert!(
    placed[1]["message"]
      .as_str()
      .is_some_and(|m| m.starts_with("error[VLT0192]")),
    "{set:#}"
  );

  session.note("> configurationDone");
  session.request("configurationDone", json!({}));
  let stop = session.stopped();
  let top = &stop.frames;
  assert_eq!(
    (top[0].0.as_str(), top[0].1),
    (shown.as_str(), 16),
    "{top:?}"
  );

  // Into `add`: its first statement, with `main`'s call below it.
  session.resume("stepIn", &stop.thread);
  let mut stop = session.stopped();
  let top = &stop.frames;
  assert_eq!(
    (top[0].0.as_str(), top[0].1),
    (shown.as_str(), 9),
    "{top:?}"
  );
  assert!(top[0].2.contains("add"), "{top:?}");
  assert_eq!(
    (top[1].0.as_str(), top[1].1),
    (shown.as_str(), 16),
    "{top:?}"
  );

  // Out of `add`, back to the call it returns into, and down `main` one
  // `.vlt` line per step. Line 16's ascription is a block of four Rust lines
  // holding a `__vlt_t`, and lldb's line table steps through three of them
  // (19, 20, then 18 for the call), so the one step-over from 16 to 17 is
  // three Rust-level `next`s the proxy repeats on the client's behalf.
  for expected in [10, 16, 17, 18, 19, 20] {
    session.resume("next", &stop.thread);
    stop = session.stopped();
    let top = &stop.frames;
    assert_eq!(
      (top[0].0.as_str(), top[0].1),
      (shown.as_str(), expected),
      "{top:?}"
    );
  }

  // Locals under their source names, and no generated binder among them.
  let names: Vec<&str> = stop.locals.iter().map(|l| l.0.as_str()).collect();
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

  session.finish(&stop.thread);
  let _ = std::fs::remove_dir_all(&dir);
  std::mem::take(&mut session.transcript)
}

/// The compiler's own binders over `binders.vlt.md`, hidden or shown.
///
/// `stepping.vlt.md` cannot show this: its `__vlt_t` lives inside one `.vlt`
/// line, and a stop is always at the start of one, so no stop there has a
/// generated binder in scope and "none is listed" would hold with no proxy at
/// all. Here the breakpoint's line is a closure over `__vlt_1`, and the stop
/// is inside it.
fn binders_session(adapter: &str, show: bool) -> Vec<String> {
  let (dir, source, program) = compiled("binders");
  let shown = source.display().to_string();
  let mut session = Session::start(adapter, &dir, &source);
  let options = match show {
    true => vec![("showGenerated", json!(true))],
    false => Vec::new(),
  };
  session.launch(&program, &dir, &options);

  let set = session.breakpoints(&[14]);
  assert_eq!(set["body"]["breakpoints"][0]["verified"], true, "{set:#}");
  assert_eq!(set["body"]["breakpoints"][0]["line"], 14, "{set:#}");

  session.note("> configurationDone");
  session.request("configurationDone", json!({}));
  let stop = session.stopped();
  let top = &stop.frames;
  assert_eq!(
    (top[0].0.as_str(), top[0].1),
    (shown.as_str(), 14),
    "{top:?}"
  );
  assert!(
    top[0].2.contains("closure"),
    "the stop should be inside the section's closure: {top:?}"
  );
  let generated: Vec<&(String, String, String)> = stop
    .locals
    .iter()
    .filter(|l| l.0.starts_with("__vlt_"))
    .collect();
  match show {
    false => assert!(
      generated.is_empty(),
      "generated binders should be hidden: {:?}",
      stop.locals
    ),
    true => {
      assert_eq!(
        generated.len(),
        1,
        "`__vlt_1` should be listed: {:?}",
        stop.locals
      );
      assert_eq!(
        (generated[0].0.as_str(), generated[0].2.as_str()),
        ("__vlt_1", "virtual"),
        "and marked as the compiler's: {:?}",
        stop.locals
      );
    }
  }

  session.finish(&stop.thread);
  let _ = std::fs::remove_dir_all(&dir);
  std::mem::take(&mut session.transcript)
}

#[test]
fn a_breakpoint_on_a_vlt_line_stops_there_and_step_over_follows_vlt_lines() {
  let Some(adapter) =
    skip("a_breakpoint_on_a_vlt_line_stops_there_and_step_over_follows_vlt_lines")
  else {
    return;
  };
  let stepping = stepping_session(&adapter);
  let hidden = binders_session(&adapter, false);
  let marked = binders_session(&adapter, true);
  check_transcript(&[
    ("Breakpoints, stepping and locals", &stepping),
    ("The compiler's binders, hidden by default", &hidden),
    ("The compiler's binders, shown and marked", &marked),
  ]);
}
