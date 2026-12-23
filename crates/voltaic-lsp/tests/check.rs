//! #39 slice 3: the language server publishes both passes.
//!
//! `docs/109 - 111 - The Query Layer.md` §6. Every open, change and save
//! publishes Lattice's pass at once, the provisional one; an open or a save
//! then runs rustc on the document after a debounce, and publishes its
//! verdict. A change or a later save cancels a rustc pass that has not
//! answered. Driven over an in-process `Connection`, as `session.rs` is.

use lsp_server::{Connection, Message, Notification, Request, RequestId};
use lsp_types::notification::{
  DidChangeTextDocument, DidOpenTextDocument, DidSaveTextDocument, Exit,
  Notification as NotificationTrait, PublishDiagnostics,
};
use lsp_types::request::{Request as RequestTrait, Shutdown};
use lsp_types::{
  DidChangeTextDocumentParams, DidOpenTextDocumentParams, DidSaveTextDocumentParams,
  NumberOrString, PublishDiagnosticsParams, TextDocumentContentChangeEvent, TextDocumentIdentifier,
  TextDocumentItem, Uri, VersionedTextDocumentIdentifier,
};
use std::path::Path;
use std::str::FromStr;
use std::time::Duration;

const PATIENCE: Duration = Duration::from_secs(60);

struct Session {
  editor: Connection,
  server: Option<std::thread::JoinHandle<Result<(), String>>>,
}

impl Session {
  fn start(debounce_ms: u64) -> Self {
    let params = serde_json::json!({
      "initializationOptions": {
        "check": { "debounceMs": debounce_ms },
        "inlineEvaluation": { "enabled": false },
      },
    });
    let (server_side, editor) = Connection::memory();
    let server = std::thread::spawn(move || voltaic_lsp::serve_with(&server_side, &params));
    Self {
      editor,
      server: Some(server),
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

  fn open(&self, text: &str) {
    self.notify(
      DidOpenTextDocument::METHOD,
      &DidOpenTextDocumentParams {
        text_document: TextDocumentItem {
          uri: uri(),
          language_id: "voltaic".to_string(),
          version: 1,
          text: text.to_string(),
        },
      },
    );
  }

  fn change(&self, text: &str) {
    self.notify(
      DidChangeTextDocument::METHOD,
      &DidChangeTextDocumentParams {
        text_document: VersionedTextDocumentIdentifier {
          uri: uri(),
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

  fn save(&self, text: &str) {
    self.notify(
      DidSaveTextDocument::METHOD,
      &DidSaveTextDocumentParams {
        text_document: TextDocumentIdentifier { uri: uri() },
        text: Some(text.to_string()),
      },
    );
  }

  /// The next `publishDiagnostics`, as (source, code) pairs.
  fn published(&self) -> Vec<(String, String)> {
    loop {
      match self
        .editor
        .receiver
        .recv_timeout(PATIENCE)
        .expect("diagnostics should arrive")
      {
        Message::Notification(notification)
          if notification.method == PublishDiagnostics::METHOD =>
        {
          let params: PublishDiagnosticsParams =
            serde_json::from_value(notification.params).expect("should deserialise");
          return params
            .diagnostics
            .iter()
            .map(|d| {
              let code = match d.code.as_ref().expect("a code") {
                NumberOrString::String(text) => text.clone(),
                NumberOrString::Number(n) => n.to_string(),
              };
              (d.source.clone().unwrap_or_default(), code)
            })
            .collect();
        }
        _ => continue,
      }
    }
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

fn uri() -> Uri {
  Uri::from_str("file:///check-probe.vlt.md").expect("a literal URI should parse")
}

fn fixture(name: &str) -> String {
  let path = Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("tests/check")
    .join(name);
  std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

fn no_rustc(test: &str) -> bool {
  if voltaic_driver::rustc_path().is_some() {
    return false;
  }
  eprintln!("skipping {test}: no rustc");
  true
}

fn has(published: &[(String, String)], source: &str, code: &str) -> bool {
  published.iter().any(|(s, c)| s == source && c == code)
}

#[test]
fn lattice_is_published_first_and_rustc_after() {
  if no_rustc("lattice_is_published_first_and_rustc_after") {
    return;
  }
  let session = Session::start(300);
  session.open(&fixture("conflict.vlt.md"));

  let provisional = session.published();
  assert!(
    has(&provisional, "voltaic-lattice", "VLT1004"),
    "Lattice's conflict, provisional: {provisional:?}"
  );
  assert!(
    provisional.iter().all(|(s, _)| s != "rustc"),
    "rustc has not answered yet: {provisional:?}"
  );

  let verdict = session.published();
  assert!(
    has(&verdict, "rustc", "E0308"),
    "rustc's verdict: {verdict:?}"
  );
  assert!(
    has(&verdict, "voltaic-lattice", "VLT1004"),
    "rustc failed, so the conflict stands: {verdict:?}"
  );
}

#[test]
fn a_clean_document_is_clean_only_once_rustc_says_so() {
  if no_rustc("a_clean_document_is_clean_only_once_rustc_says_so") {
    return;
  }
  let session = Session::start(300);
  session.open(&fixture("clean.vlt.md"));
  assert_eq!(session.published(), Vec::new(), "Lattice finds nothing");
  assert_eq!(session.published(), Vec::new(), "and rustc confirms it");
}

#[test]
fn an_edit_before_rustc_runs_cancels_its_pass() {
  if no_rustc("an_edit_before_rustc_runs_cancels_its_pass") {
    return;
  }
  let session = Session::start(1500);
  session.open(&fixture("conflict.vlt.md"));
  let opened = session.published();
  assert!(has(&opened, "voltaic-lattice", "VLT1004"), "{opened:?}");

  let clean = fixture("clean.vlt.md");
  session.change(&clean);
  assert_eq!(session.published(), Vec::new(), "the change's Lattice pass");
  session.save(&clean);
  assert_eq!(session.published(), Vec::new(), "the save's Lattice pass");

  let verdict = session.published();
  assert_eq!(
    verdict,
    Vec::new(),
    "one verdict, the saved text's; the opened text's pass was cancelled"
  );
}
