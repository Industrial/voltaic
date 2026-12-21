//! Industrial/voltaic#43: the proxy's translation, without a debugger behind it.
//!
//! `voltaic-cli/tests/dap.rs` runs a real session through `lldb-dap`; this file
//! pins what the proxy does to each message, so a change of behaviour shows up
//! here even on a machine with no debugger.
//!
//! `tests/proxy/sample.vlt` is the program and `tests/proxy/sample.vrs.map` the
//! map `voltaic build` wrote for it, committed so these tests need no compiler.
//! Regenerate it with `voltaic build tests/proxy/sample.vlt` from this crate's
//! directory when the emitter's line layout changes, then delete the `.vrs`.
//!
//! `tests/refusals/*.stderr` hold the three refusals, VLT0191–VLT0193, and
//! `voltaic-cli/tests/code_coverage.rs` reads them as a corpus.
//! `VOLTAIC_UPDATE=1` rewrites them and fails the run.

use serde_json::{Value, json};
use std::path::{Path, PathBuf};
use voltaic_dap::{Outgoing, Proxy};

fn dir() -> PathBuf {
  Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/proxy")
}

fn source() -> PathBuf {
  std::fs::canonicalize(dir().join("sample.vlt")).expect("the fixture exists")
}

fn generated() -> String {
  std::fs::canonicalize(dir())
    .expect("the fixture directory exists")
    .join("sample.vrs")
    .display()
    .to_string()
}

fn proxy() -> Proxy {
  let mut proxy = Proxy::new();
  proxy.add_root(&dir());
  proxy
}

fn request(seq: i64, command: &str, arguments: Value) -> Value {
  json!({ "seq": seq, "type": "request", "command": command, "arguments": arguments })
}

fn response(request_seq: i64, command: &str, body: Value) -> Value {
  json!({ "seq": 900, "type": "response", "request_seq": request_seq, "success": true,
          "command": command, "body": body })
}

fn to_backend(sent: Vec<Outgoing>) -> Value {
  match sent.as_slice() {
    [Outgoing::ToBackend(message)] => message.clone(),
    other => panic!("expected one message to the adapter, got {other:?}"),
  }
}

fn to_client(sent: Vec<Outgoing>) -> Value {
  match sent.as_slice() {
    [Outgoing::ToClient(message)] => message.clone(),
    other => panic!("expected one message to the editor, got {other:?}"),
  }
}

fn set_breakpoints(proxy: &mut Proxy, path: &str, lines: &[u64]) -> Value {
  let breakpoints: Vec<Value> = lines.iter().map(|l| json!({ "line": l })).collect();
  request(
    7,
    "setBreakpoints",
    json!({ "source": { "name": "sample.vlt", "path": path }, "breakpoints": breakpoints }),
  )
  .pipe(|m| to_backend(proxy.from_client(m)))
}

trait Pipe: Sized {
  fn pipe<T>(self, f: impl FnOnce(Self) -> T) -> T {
    f(self)
  }
}

impl<T> Pipe for T {}

#[test]
fn a_breakpoint_is_sent_to_the_generated_line_and_reported_on_the_vlt_line() {
  let mut proxy = proxy();
  let shown = source().display().to_string();
  let sent = set_breakpoints(&mut proxy, &shown, &[6, 12]);
  assert_eq!(sent["arguments"]["source"]["path"], generated().as_str());
  let lines: Vec<&Value> = sent["arguments"]["breakpoints"]
    .as_array()
    .expect("breakpoints")
    .iter()
    .map(|b| &b["line"])
    .collect();
  assert_eq!(
    lines,
    [&json!(5), &json!(12)],
    "line 6 is Rust 5; blank 12 moves to 13, which is Rust 12"
  );

  let answer = to_client(proxy.from_backend(response(
    7,
    "setBreakpoints",
    json!({ "breakpoints": [
      { "id": 1, "verified": true, "line": 5, "source": { "path": generated() } },
      { "id": 2, "verified": true, "line": 12, "source": { "path": generated() } },
    ] }),
  )));
  let placed = answer["body"]["breakpoints"]
    .as_array()
    .expect("breakpoints");
  assert_eq!(placed[0]["line"], 6);
  assert_eq!(
    placed[1]["line"], 13,
    "the moved breakpoint reports where it went"
  );
  assert_eq!(placed[1]["verified"], true);
  assert_eq!(placed[1]["source"]["path"], shown.as_str());
}

#[test]
fn a_frame_in_generated_rust_is_shown_on_its_vlt_line() {
  let mut proxy = proxy();
  let answer = to_client(proxy.from_backend(response(
    3,
    "stackTrace",
    json!({ "stackFrames": [
      { "id": 1, "name": "sample::main", "line": 20, "column": 9, "source": { "path": generated() } },
      { "id": 2, "name": "sample::main", "line": 23, "column": 1, "source": { "path": generated() } },
      { "id": 3, "name": "std::rt::lang_start", "line": 40, "column": 1, "source": { "path": "/rustc/rt.rs" } },
    ] }),
  )));
  let frames = answer["body"]["stackFrames"].as_array().expect("frames");
  assert_eq!(frames[0]["line"], 16, "Rust 20 is inside line 16's block");
  assert_eq!(
    frames[0]["source"]["path"],
    source().display().to_string().as_str()
  );
  assert_eq!(
    frames[1]["line"], 17,
    "a synthetic `}}` shows the line before it"
  );
  assert_eq!(frames[2]["line"], 40, "a frame with no map is left alone");
  assert_eq!(frames[2]["source"]["path"], "/rustc/rt.rs");
}

#[test]
fn generated_locals_are_hidden_unless_asked_for() {
  let locals = json!({ "variables": [
    { "name": "total", "value": "7", "variablesReference": 0 },
    { "name": "__vlt_t", "value": "15", "variablesReference": 0 },
  ] });

  let mut hidden = proxy();
  let answer = to_client(hidden.from_backend(response(4, "variables", locals.clone())));
  let names: Vec<&Value> = answer["body"]["variables"]
    .as_array()
    .expect("variables")
    .iter()
    .map(|v| &v["name"])
    .collect();
  assert_eq!(names, [&json!("total")]);

  let mut shown = proxy();
  let _ = shown.from_client(request(
    1,
    "launch",
    json!({ "program": "/x", "showGenerated": true }),
  ));
  let answer = to_client(shown.from_backend(response(4, "variables", locals)));
  let listed = answer["body"]["variables"].as_array().expect("variables");
  assert_eq!(listed.len(), 2);
  assert_eq!(
    listed[1]["presentationHint"]["kind"], "virtual",
    "a shown binder is marked"
  );
  assert!(listed[0].get("presentationHint").is_none());
}

/// One `next` from line 16 is three in Rust: lines 19, 20 and 18 all map to 16.
#[test]
fn step_over_repeats_until_the_vlt_line_changes() {
  let mut proxy = proxy();
  let frame = |line: u64| json!({ "stackFrames": [{ "id": 1, "name": "sample::main", "line": line, "source": { "path": generated() } }] });

  let asked = to_backend(proxy.from_client(request(10, "next", json!({ "threadId": 1 }))));
  assert_eq!(
    asked["command"], "stackTrace",
    "the proxy first learns where the step starts"
  );
  let first = asked["seq"].as_i64().expect("a seq");
  let forwarded = to_backend(proxy.from_backend(response(first, "stackTrace", frame(19))));
  assert_eq!(forwarded["command"], "next");
  assert_eq!(
    forwarded["seq"], 10,
    "the editor's own request goes on unchanged"
  );

  let mut line = 20;
  let mut repeats = 0;
  loop {
    let stop = json!({ "seq": 901, "type": "event", "event": "stopped", "body": { "reason": "step", "threadId": 1 } });
    let check = to_backend(proxy.from_backend(stop));
    assert_eq!(check["command"], "stackTrace");
    let seq = check["seq"].as_i64().expect("a seq");
    let sent = proxy.from_backend(response(seq, "stackTrace", frame(line)));
    match sent.as_slice() {
      [Outgoing::ToBackend(again)] if again["command"] == "next" => {
        repeats += 1;
        let swallowed = proxy.from_backend(response(
          again["seq"].as_i64().expect("a seq"),
          "next",
          json!({}),
        ));
        assert!(
          swallowed.is_empty(),
          "the proxy's own `next` is not the editor's business"
        );
        line = if line == 20 { 18 } else { 22 };
      }
      [Outgoing::ToClient(stopped)] => {
        assert_eq!(stopped["event"], "stopped");
        assert_eq!(line, 22, "it stops once Rust reaches line 17's code");
        break;
      }
      other => panic!("unexpected {other:?}"),
    }
  }
  assert_eq!(repeats, 2);
}

#[test]
fn breakpoint_locations_are_the_lines_with_code() {
  let mut proxy = proxy();
  let answer = to_client(proxy.from_client(request(
    5,
    "breakpointLocations",
    json!({ "source": { "path": source() }, "line": 10, "endLine": 13 }),
  )));
  let lines: Vec<&Value> = answer["body"]["breakpoints"]
    .as_array()
    .expect("locations")
    .iter()
    .map(|b| &b["line"])
    .collect();
  assert_eq!(
    lines,
    [&json!(11), &json!(13)],
    "10 is `main =`, which emits nothing, and 12 is blank"
  );
}

fn refusal_case(name: &str, found: &str) {
  let path = Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/refusals")
    .join(format!("{name}.stderr"));
  let text = format!("{found}\n");
  if std::env::var_os("VOLTAIC_UPDATE").is_some() {
    std::fs::write(&path, &text).expect("should write the expectation");
    panic!("rewrote {}; review it and run again", path.display());
  }
  let expected = std::fs::read_to_string(&path).unwrap_or_default();
  assert_eq!(
    text, expected,
    "{name}: VOLTAIC_UPDATE=1 rewrites the expectation"
  );
}

fn refused(answer: &Value, at: usize) -> String {
  let placed = &answer["body"]["breakpoints"][at];
  assert_eq!(placed["verified"], false, "{answer:#}");
  placed["message"].as_str().expect("a message").to_string()
}

#[test]
fn a_vlt_with_no_map_is_refused_with_vlt0191() {
  let mut proxy = proxy();
  let answer = to_client(proxy.from_client(request(
    7,
    "setBreakpoints",
    json!({ "source": { "path": "tests/proxy/unbuilt.vlt" }, "breakpoints": [{ "line": 1 }] }),
  )));
  refusal_case("map_missing", &refused(&answer, 0));
}

#[test]
fn a_line_with_no_code_after_it_is_refused_with_vlt0192() {
  let mut proxy = proxy();
  let sent = set_breakpoints(&mut proxy, "tests/proxy/sample.vlt", &[18]);
  assert!(
    sent["arguments"]["breakpoints"]
      .as_array()
      .expect("breakpoints")
      .is_empty()
  );
  let answer =
    to_client(proxy.from_backend(response(7, "setBreakpoints", json!({ "breakpoints": [] }))));
  refusal_case("line_unmapped", &refused(&answer, 0));
}

#[test]
fn an_adapter_that_will_not_start_is_refused_with_vlt0193() {
  let adapter = ["voltaic-no-such-debug-adapter".to_string()];
  let input: Box<dyn std::io::Read + Send> = Box::new(std::io::empty());
  let mut output = Vec::new();
  let failed = voltaic_dap::serve_with(&adapter, input, &mut output).expect_err("should refuse");
  refusal_case("adapter_missing", &failed);
}
