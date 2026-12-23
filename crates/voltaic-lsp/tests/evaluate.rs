//! #157: inline evaluation, driven over the protocol.
//!
//! The owner's rulings of 2026-12-12 are the contract: a parameterless
//! top-level binding whose solved row is a subset of `{fail, none}` is
//! evaluated on save and shown as `⇒ <Debug>` at the end of its line; every
//! other binding gets an "Evaluate" code lens instead; the server runs
//! `voltaic eval` as a child process with a wall clock per batch, one batch at
//! a time, a new save cancelling the old; results are cached by content hash;
//! an untrusted workspace evaluates nothing.
//!
//! The evaluator is `tests/evaluate/voltaic.sh`, which answers by name in
//! `voltaic eval`'s output format and logs every name it is asked for. So
//! these tests need no rustc and assert the server's half exactly: what is
//! run, when, and what is shown. The last test runs the real `voltaic` when
//! the workspace has built it, and says so when it has not.

use lsp_server::{Connection, Message, Notification, Request, RequestId, Response};
use lsp_types::notification::{
  DidChangeTextDocument, DidOpenTextDocument, DidSaveTextDocument, Exit,
  Notification as NotificationTrait,
};
use lsp_types::request::{
  CodeLensRequest, DocumentSymbolRequest, ExecuteCommand, HoverRequest, InlayHintRequest,
  Request as RequestTrait, Shutdown,
};
use lsp_types::{
  CodeLens, CodeLensParams, DidChangeTextDocumentParams, DidOpenTextDocumentParams,
  DidSaveTextDocumentParams, DocumentSymbolParams, ExecuteCommandParams, Hover, HoverContents,
  HoverParams, InlayHint, InlayHintLabel, InlayHintParams, PartialResultParams, Position, Range,
  TextDocumentContentChangeEvent, TextDocumentIdentifier, TextDocumentItem,
  TextDocumentPositionParams, Uri, VersionedTextDocumentIdentifier, WorkDoneProgressParams,
};
use std::cell::Cell;
use std::path::{Path, PathBuf};
use std::str::FromStr;
use std::time::{Duration, Instant};

/// The method the server sends when a batch has new values to show.
const REFRESH: &str = "workspace/inlayHint/refresh";

/// How long a test waits for a batch the stub answers at once.
const PATIENCE: Duration = Duration::from_secs(60);

/// A scratch directory per test: the stub's log, and the document's home.
struct Scratch(PathBuf);

impl Scratch {
  fn new(tag: &str) -> Self {
    let dir =
      std::env::temp_dir().join(format!("voltaic-lsp-evaluate-{tag}-{}", std::process::id()));
    std::fs::remove_dir_all(&dir).ok();
    std::fs::create_dir_all(&dir).expect("should create a scratch directory");
    Self(dir)
  }

  fn log(&self) -> PathBuf {
    self.0.join("asked.log")
  }

  /// Every name the stub was asked to evaluate, in order.
  fn asked(&self) -> Vec<String> {
    std::fs::read_to_string(self.log())
      .unwrap_or_default()
      .lines()
      .map(str::to_string)
      .collect()
  }

  fn uri(&self) -> Uri {
    Uri::from_str(&format!("file://{}/document.vlt.md", self.0.display()))
      .expect("a scratch path is a URI")
  }
}

impl Drop for Scratch {
  fn drop(&mut self) {
    std::fs::remove_dir_all(&self.0).ok();
  }
}

fn manifest_dir() -> &'static Path {
  Path::new(env!("CARGO_MANIFEST_DIR"))
}

fn fixture(name: &str) -> String {
  let path = manifest_dir().join("tests/evaluate").join(name);
  std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// `initialize`'s params as the server reads them: the stub as the
/// evaluator, refresh supported, and the given limit and trust.
fn params(scratch: &Scratch, timeout_ms: u64, trusted: bool) -> serde_json::Value {
  let stub = manifest_dir().join("tests/evaluate/voltaic.sh");
  serde_json::json!({
    "capabilities": { "workspace": { "inlayHint": { "refreshSupport": true } } },
    "initializationOptions": { "inlineEvaluation": {
      "timeoutMs": timeout_ms,
      "trusted": trusted,
      "command": ["sh", stub.display().to_string(), scratch.log().display().to_string()],
    } },
  })
}

struct Session {
  editor: Connection,
  server: Option<std::thread::JoinHandle<Result<(), String>>>,
  refreshes: Cell<usize>,
  next: Cell<i32>,
}

impl Session {
  fn start(params: serde_json::Value) -> Self {
    let (server_side, editor) = Connection::memory();
    let server = std::thread::spawn(move || voltaic_lsp::serve_with(&server_side, &params));
    Self {
      editor,
      server: Some(server),
      refreshes: Cell::new(0),
      next: Cell::new(1),
    }
  }

  fn notify<P: serde::Serialize>(&self, method: &str, params: &P) {
    self
      .editor
      .sender
      .send(Message::Notification(Notification {
        method: method.to_string(),
        params: serde_json::to_value(params).expect("params should serialise"),
      }))
      .expect("the server should be listening");
  }

  fn open(&self, uri: &Uri, text: &str) {
    self.notify(
      DidOpenTextDocument::METHOD,
      &DidOpenTextDocumentParams {
        text_document: TextDocumentItem {
          uri: uri.clone(),
          language_id: "voltaic".to_string(),
          version: 1,
          text: text.to_string(),
        },
      },
    );
  }

  fn change(&self, uri: &Uri, text: &str) {
    self.notify(
      DidChangeTextDocument::METHOD,
      &DidChangeTextDocumentParams {
        text_document: VersionedTextDocumentIdentifier {
          uri: uri.clone(),
          version: 2,
        },
        content_changes: vec![TextDocumentContentChangeEvent {
          range: None,
          range_length: None,
          text: text.to_string(),
        }],
      },
    );
  }

  fn save(&self, uri: &Uri) {
    self.notify(
      DidSaveTextDocument::METHOD,
      &DidSaveTextDocumentParams {
        text_document: TextDocumentIdentifier { uri: uri.clone() },
        text: None,
      },
    );
  }

  /// Answer a refresh the server asked for, and count it.
  fn absorb(&self, message: Message) -> Option<Response> {
    match message {
      Message::Response(response) => Some(response),
      Message::Request(request) if request.method == REFRESH => {
        self.refreshes.set(self.refreshes.get() + 1);
        let _ = self.editor.sender.send(Message::Response(Response::new_ok(
          request.id,
          serde_json::Value::Null,
        )));
        None
      }
      _ => None,
    }
  }

  fn request<P: serde::Serialize>(&self, method: &str, params: &P) -> serde_json::Value {
    let id = self.next.get();
    self.next.set(id + 1);
    self
      .editor
      .sender
      .send(Message::Request(Request {
        id: RequestId::from(id),
        method: method.to_string(),
        params: serde_json::to_value(params).expect("params should serialise"),
      }))
      .expect("the server should be listening");
    loop {
      let message = self.editor.receiver.recv().expect("a reply should arrive");
      if let Some(response) = self.absorb(message) {
        return response
          .response_result
          .expect("the server replies with a result, never an error");
      }
    }
  }

  /// Wait for the next refresh: a batch has finished.
  fn refreshed(&self, within: Duration) {
    let seen = self.refreshes.get();
    let deadline = Instant::now() + within;
    while self.refreshes.get() == seen {
      let left = deadline.saturating_duration_since(Instant::now());
      let message = self
        .editor
        .receiver
        .recv_timeout(left)
        .unwrap_or_else(|_| panic!("no refresh arrived within {within:?}"));
      let _ = self.absorb(message);
    }
  }

  fn hints(&self, uri: &Uri, source: &str) -> Vec<InlayHint> {
    let value = self.request(
      InlayHintRequest::METHOD,
      &InlayHintParams {
        work_done_progress_params: WorkDoneProgressParams::default(),
        text_document: TextDocumentIdentifier { uri: uri.clone() },
        range: Range {
          start: Position {
            line: 0,
            character: 0,
          },
          end: Position {
            line: u32::try_from(source.lines().count()).unwrap_or(u32::MAX),
            character: 0,
          },
        },
      },
    );
    let answer: Option<Vec<InlayHint>> = serde_json::from_value(value).expect("inlay hints");
    answer.unwrap_or_default()
  }

  /// `name ⇒ value` for every value hint, in document order.
  fn values(&self, uri: &Uri, source: &str) -> Vec<String> {
    let mut found: Vec<(Position, String)> = self
      .hints(uri, source)
      .into_iter()
      .filter_map(|hint| match hint.label {
        InlayHintLabel::String(label) if label.starts_with('⇒') => Some((hint.position, label)),
        _ => None,
      })
      .collect();
    found.sort_by_key(|(at, _)| (at.line, at.character));
    found
      .into_iter()
      .map(|(at, label)| format!("{} {label}", binding_on(source, at)))
      .collect()
  }

  fn lenses(&self, uri: &Uri) -> Vec<CodeLens> {
    let value = self.request(
      CodeLensRequest::METHOD,
      &CodeLensParams {
        text_document: TextDocumentIdentifier { uri: uri.clone() },
        work_done_progress_params: WorkDoneProgressParams::default(),
        partial_result_params: PartialResultParams::default(),
      },
    );
    let answer: Option<Vec<CodeLens>> = serde_json::from_value(value).expect("code lenses");
    answer.unwrap_or_default()
  }

  fn symbols(&self, uri: &Uri) {
    self.request(
      DocumentSymbolRequest::METHOD,
      &DocumentSymbolParams {
        text_document: TextDocumentIdentifier { uri: uri.clone() },
        work_done_progress_params: WorkDoneProgressParams::default(),
        partial_result_params: PartialResultParams::default(),
      },
    );
  }
}

impl Drop for Session {
  fn drop(&mut self) {
    let _ = self.editor.sender.send(Message::Request(Request {
      id: RequestId::from(9999),
      method: Shutdown::METHOD.to_string(),
      params: serde_json::Value::Null,
    }));
    let _ = self.editor.sender.send(Message::Notification(Notification {
      method: Exit::METHOD.to_string(),
      params: serde_json::Value::Null,
    }));
    if let Some(server) = self.server.take() {
      drop(std::mem::replace(&mut self.editor, Connection::memory().0));
      server
        .join()
        .expect("the server thread should not panic")
        .expect("the server should exit cleanly");
    }
  }
}

/// The binding whose equation is on `at`'s line: its first word, after
/// `const` for a constant.
fn binding_on(source: &str, at: Position) -> String {
  let line = source
    .lines()
    .nth(at.line as usize)
    .expect("the hint is on a line of the document");
  let words: Vec<&str> = line.split_whitespace().collect();
  let word = if words.first() == Some(&"const") {
    words[1]
  } else {
    words[0]
  };
  word.to_string()
}

/// The binding a lens offers to evaluate, from its command's arguments.
fn lensed(lens: &CodeLens) -> String {
  let command = lens.command.as_ref().expect("a lens carries its command");
  assert_eq!(command.title, "Evaluate");
  assert_eq!(command.command, "voltaic.evaluate");
  command.arguments.as_ref().expect("the command's arguments")[1]
    .as_str()
    .expect("the binding's name")
    .to_string()
}

/// AC 1: a pure binding's value appears beside its line after a save, cut to
/// eighty characters; only the pure ones are run.
#[test]
fn a_pure_binding_shows_its_value_after_save() {
  let scratch = Scratch::new("pure");
  let session = Session::start(params(&scratch, 10_000, true));
  let source = fixture("bindings.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);
  assert!(
    session.values(&uri, &source).is_empty(),
    "nothing is evaluated before a save"
  );

  session.save(&uri);
  session.refreshed(PATIENCE);
  let expected: Vec<String> = fixture("bindings.values")
    .lines()
    .map(str::to_string)
    .collect();
  assert_eq!(session.values(&uri, &source), expected);
  let mut asked = scratch.asked();
  asked.sort();
  let mut wanted: Vec<String> = expected
    .iter()
    .map(|line| line.split(' ').next().unwrap_or_default().to_string())
    .collect();
  wanted.sort();
  assert_eq!(asked, wanted, "exactly the pure bindings were run");
}

/// AC 2: `io` in a row, or a call the file cannot see into, is never run on
/// save. Each gets a lens instead, and runs only when the lens is clicked.
#[test]
fn an_io_binding_is_never_evaluated_automatically() {
  let scratch = Scratch::new("io");
  let session = Session::start(params(&scratch, 10_000, true));
  let source = fixture("bindings.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);
  session.save(&uri);
  session.refreshed(PATIENCE);

  let asked = scratch.asked();
  assert!(
    !asked
      .iter()
      .any(|name| name == "greeting" || name == "rolled"),
    "an `io` binding and a call into `rand` never run on save: {asked:?}"
  );
  let mut offered: Vec<String> = session.lenses(&uri).iter().map(lensed).collect();
  offered.sort();
  assert_eq!(offered, ["greeting", "rolled"]);

  let lens = session
    .lenses(&uri)
    .into_iter()
    .find(|lens| lensed(lens) == "greeting")
    .expect("a lens for `greeting`");
  let command = lens.command.expect("its command");
  session.request(
    ExecuteCommand::METHOD,
    &ExecuteCommandParams {
      command: command.command,
      arguments: command.arguments.unwrap_or_default(),
      work_done_progress_params: WorkDoneProgressParams::default(),
    },
  );
  session.refreshed(PATIENCE);
  assert!(
    session
      .values(&uri, &source)
      .contains(&"greeting ⇒ 42".to_string()),
    "the clicked lens shows the value, and only the value: {:?}",
    session.values(&uri, &source)
  );
  assert_eq!(scratch.asked().last().map(String::as_str), Some("greeting"));
}

/// Ruling 1's "any other closed expression": a binding inside a function body
/// whose right-hand side names nothing local gets an Evaluate lens. Clicking it
/// hoists the expression into a top-level binding of the evaluated document
/// (the stub refuses a name it cannot find there), and the value is shown at
/// the end of that line. A binding that reads a parameter or another local is
/// not closed and gets no lens.
#[test]
fn a_closed_binding_inside_a_body_is_evaluated_from_its_lens() {
  let scratch = Scratch::new("inner");
  let session = Session::start(params(&scratch, 10_000, true));
  let source = fixture("inner.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);

  let lenses = session.lenses(&uri);
  let offered: Vec<String> = lenses.iter().map(lensed).collect();
  assert_eq!(
    offered,
    ["evaluated_11"],
    "only `answer = base + 2` is closed"
  );

  let command = lenses
    .into_iter()
    .next()
    .and_then(|lens| lens.command)
    .expect("its command");
  session.request(
    ExecuteCommand::METHOD,
    &ExecuteCommandParams {
      command: command.command,
      arguments: command.arguments.unwrap_or_default(),
      work_done_progress_params: WorkDoneProgressParams::default(),
    },
  );
  session.refreshed(PATIENCE);
  assert_eq!(scratch.asked(), ["evaluated_11"]);
  assert_eq!(session.values(&uri, &source), ["answer ⇒ 42"]);
}

/// #157's remainder (doc 113 §7): a closed binding inside a nested block (a
/// guard's arm), one whose right-hand side spans several lines, and the closed
/// tail of a body, typed by the function's return type, each get a lens. The
/// stub refuses a name the hoisted document does not define, so a lens that
/// answers proves its expression was hoisted.
#[test]
fn nested_multi_line_and_tail_expressions_are_evaluated_from_their_lenses() {
  let scratch = Scratch::new("shapes");
  let session = Session::start(params(&scratch, 10_000, true));
  let source = fixture("inner_shapes.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);

  let lenses = session.lenses(&uri);
  let mut offered: Vec<String> = lenses.iter().map(lensed).collect();
  offered.sort();
  assert_eq!(
    offered,
    ["evaluated_16", "evaluated_19", "evaluated_28"],
    "the nested binding, the multi-line record and the tail are closed"
  );
  for lens in lenses {
    let command = lens.command.expect("its command");
    session.request(
      ExecuteCommand::METHOD,
      &ExecuteCommandParams {
        command: command.command,
        arguments: command.arguments.unwrap_or_default(),
        work_done_progress_params: WorkDoneProgressParams::default(),
      },
    );
    session.refreshed(PATIENCE);
  }
  let mut shown = session.values(&uri, &source);
  shown.sort();
  assert_eq!(shown, ["base ⇒ 42", "nested ⇒ 42", "spread ⇒ 42"]);
}

/// The last of #157 (doc 113 §7, slice 4): a closed argument and a closed
/// branch each get a lens, typed by `Query::type_of` and named for their line
/// and column, since several can share a line. `n` and `double n` read a
/// parameter and get none; a lone name and a literal are not worth offering.
#[test]
fn closed_arguments_and_branches_are_evaluated_from_their_lenses() {
  let scratch = Scratch::new("parts");
  let session = Session::start(params(&scratch, 10_000, true));
  let source = fixture("inner_parts.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);

  let lenses = session.lenses(&uri);
  let mut offered: Vec<String> = lenses.iter().map(lensed).collect();
  offered.sort();
  assert_eq!(
    offered,
    ["evaluated_16_17", "evaluated_20_13", "evaluated_26_15"],
    "the argument `double base`, the guard's `double base` and the row's `add base 2`"
  );
  for lens in lenses {
    let command = lens.command.expect("its command");
    session.request(
      ExecuteCommand::METHOD,
      &ExecuteCommandParams {
        command: command.command,
        arguments: command.arguments.unwrap_or_default(),
        work_done_progress_params: WorkDoneProgressParams::default(),
      },
    );
    session.refreshed(PATIENCE);
  }
  let hints: Vec<(u32, u32)> = session
    .hints(&uri, &source)
    .into_iter()
    .filter_map(|hint| match hint.label {
      InlayHintLabel::String(label) if label.starts_with('⇒') => {
        Some((hint.position.line, hint.position.character))
      }
      _ => None,
    })
    .collect();
  assert_eq!(
    hints,
    [(15, 28), (19, 23), (25, 24)],
    "each value sits at the end of its expression, not of its line"
  );
}

/// AC 3: a batch past its limit is killed, shows `⇒ timed out`, and the
/// server answers other requests while it runs.
#[test]
fn a_long_evaluation_times_out_without_blocking_the_server() {
  let scratch = Scratch::new("timeout");
  let session = Session::start(params(&scratch, 1_000, true));
  let source = fixture("slow.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);

  let saved = Instant::now();
  session.save(&uri);
  session.symbols(&uri);
  assert!(
    saved.elapsed() < Duration::from_millis(1_000),
    "a request is answered while the batch runs, not after it"
  );
  session.refreshed(PATIENCE);
  assert!(
    saved.elapsed() < Duration::from_secs(20),
    "the child was killed at the limit rather than waited for: {:?}",
    saved.elapsed()
  );
  assert_eq!(session.values(&uri, &source), ["slow ⇒ timed out"]);
}

/// Ruling 6: one batch at a time, and a new save cancels the running one —
/// so a quick batch is not stuck behind a slow one.
#[test]
fn a_new_save_cancels_the_running_batch() {
  let scratch = Scratch::new("cancel");
  let session = Session::start(params(&scratch, 60_000, true));
  let uri = scratch.uri();
  session.open(&uri, &fixture("slow.vlt.md"));
  session.save(&uri);
  let started = Instant::now();
  while !scratch.asked().contains(&"slow".to_string()) {
    assert!(started.elapsed() < PATIENCE, "the slow batch never started");
    std::thread::sleep(Duration::from_millis(20));
  }

  let quick = fixture("quick.vlt.md");
  session.change(&uri, &quick);
  session.save(&uri);
  session.refreshed(PATIENCE);
  assert!(
    started.elapsed() < Duration::from_secs(20),
    "the second batch did not wait out the first: {:?}",
    started.elapsed()
  );
  assert_eq!(session.values(&uri, &quick), ["total ⇒ 55"]);
}

/// Ruling 5: an unchanged binding is not run again, and an edit reruns only
/// what it changed.
#[test]
fn a_save_reruns_only_what_changed() {
  let scratch = Scratch::new("cache");
  let session = Session::start(params(&scratch, 10_000, true));
  let source = fixture("bindings.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);
  session.save(&uri);
  session.refreshed(PATIENCE);
  let first = scratch.asked().len();

  session.save(&uri);
  session.symbols(&uri);
  std::thread::sleep(Duration::from_millis(500));
  assert_eq!(scratch.asked().len(), first, "nothing changed, nothing ran");

  // The same document with `first`'s list changed and nothing else.
  let edited = fixture("bindings_edited.vlt.md");
  session.change(&uri, &edited);
  session.save(&uri);
  session.refreshed(PATIENCE);
  assert_eq!(
    scratch.asked()[first..],
    ["first".to_string()],
    "only the edited binding ran again"
  );
  assert_eq!(
    session.values(&uri, &edited).len(),
    fixture("bindings.values").lines().count(),
    "the untouched bindings keep their values"
  );
}

/// Ruling 4: the hint is cut, and hover carries the whole value.
#[test]
fn hover_shows_the_whole_value() {
  let scratch = Scratch::new("hover");
  let session = Session::start(params(&scratch, 10_000, true));
  let source = fixture("bindings.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);
  session.save(&uri);
  session.refreshed(PATIENCE);

  let at = source.find("long = ").expect("the fixture binds `long`");
  let line = source[..at].matches('\n').count();
  let value = session.request(
    HoverRequest::METHOD,
    &HoverParams {
      text_document_position_params: TextDocumentPositionParams {
        text_document: TextDocumentIdentifier { uri: uri.clone() },
        position: Position {
          line: u32::try_from(line).unwrap_or(u32::MAX),
          character: 1,
        },
      },
      work_done_progress_params: WorkDoneProgressParams::default(),
    },
  );
  let hover: Option<Hover> = serde_json::from_value(value).expect("a hover");
  let HoverContents::Markup(markup) = hover.expect("a hover on `long`").contents else {
    panic!("the server hovers with markup");
  };
  assert!(
    markup.value.contains(&"x".repeat(200)),
    "the hover has the whole value: {}",
    markup.value
  );
}

/// Ruling 7: a workspace the editor marks untrusted runs nothing, and offers
/// nothing to run.
#[test]
fn an_untrusted_workspace_evaluates_nothing() {
  let scratch = Scratch::new("untrusted");
  let session = Session::start(params(&scratch, 10_000, false));
  let source = fixture("bindings.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);
  session.save(&uri);
  assert!(session.values(&uri, &source).is_empty());
  assert!(session.lenses(&uri).is_empty());
  std::thread::sleep(Duration::from_millis(500));
  assert!(scratch.asked().is_empty(), "the evaluator never ran");
}

/// Ruling 3 end to end: the real `voltaic eval` as the child, when this
/// workspace has built it beside the test binary. The value is compiled by
/// rustc, so the limit is generous: this is about the answer, not the clock.
#[test]
fn the_real_evaluator_answers_a_pure_binding() {
  let built = std::env::current_exe()
    .ok()
    .and_then(|exe| exe.parent()?.parent().map(|dir| dir.join("voltaic")))
    .filter(|path| path.is_file());
  let Some(voltaic) = built else {
    eprintln!("the_real_evaluator_answers_a_pure_binding: no built `voltaic`, so skipped");
    return;
  };
  let scratch = Scratch::new("real");
  let session = Session::start(serde_json::json!({
    "capabilities": { "workspace": { "inlayHint": { "refreshSupport": true } } },
    "initializationOptions": { "inlineEvaluation": {
      "timeoutMs": 300_000,
      "command": [voltaic.display().to_string()],
    } },
  }));
  let source = fixture("quick.vlt.md");
  let uri = scratch.uri();
  session.open(&uri, &source);
  session.save(&uri);
  session.refreshed(Duration::from_secs(330));
  assert_eq!(session.values(&uri, &source), ["total ⇒ 55"]);
}
