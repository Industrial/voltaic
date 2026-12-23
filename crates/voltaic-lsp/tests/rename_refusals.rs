//! #41 Q4: every rename refusal carries a VLT code, pinned over the protocol.
//!
//! A refusal is a JSON-RPC `RequestFailed` error whose message is rendered as
//! `error[VLT07nn]: <reason>`, the same head a build diagnostic has, so
//! `voltaic-cli/tests/code_coverage.rs` reads the expectations here as a corpus
//! and VLT0713–VLT0716 are reached like every other code.
//!
//! Each case is `tests/rename/vlt/<case>.vlt.md`, opened under its real path so
//! the server can find its sidecar and its siblings, with `<case>.rename` (the
//! text the cursor sits after, then the new name) and `<case>.stderr` (the
//! refusal). `VOLTAIC_UPDATE=1` rewrites the expectations and fails the run.

use lsp_server::{Connection, Message, Notification, Request, RequestId, Response};
use lsp_types::notification::{DidOpenTextDocument, Exit, Notification as NotificationTrait};
use lsp_types::request::{Rename, Request as RequestTrait, Shutdown};
use lsp_types::{
  DidOpenTextDocumentParams, Position, RenameParams, TextDocumentIdentifier, TextDocumentItem,
  TextDocumentPositionParams, Uri, WorkDoneProgressParams,
};
use std::path::{Path, PathBuf};
use std::str::FromStr;

fn cases() -> Vec<PathBuf> {
  let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join("tests/rename/vlt");
  let mut found: Vec<PathBuf> = std::fs::read_dir(&dir)
    .expect("should read tests/rename/vlt")
    .map(|e| e.expect("an entry").path())
    .filter(|p| p.extension().is_some_and(|x| x == "rename"))
    .collect();
  found.sort();
  found
}

fn position_after(source: &str, needle: &str) -> Position {
  let at = source
    .find(needle)
    .unwrap_or_else(|| panic!("`{needle}` should occur"))
    + needle.len();
  let before = &source[..at];
  Position {
    line: u32::try_from(before.matches('\n').count()).expect("a small file"),
    character: u32::try_from(at - before.rfind('\n').map_or(0, |n| n + 1)).expect("a short line"),
  }
}

/// The server's answer to one rename: the refusal's message, or `None`.
fn refusal(path: &Path, at: Position, to: &str) -> Option<String> {
  let source = std::fs::read_to_string(path).expect("should read the case");
  let uri = Uri::from_str(&format!("file://{}", path.display())).expect("a file URI");
  let params = serde_json::json!({
    "initializationOptions": { "inlineEvaluation": { "enabled": false } },
  });
  let (server_side, editor) = Connection::memory();
  let server = std::thread::spawn(move || voltaic_lsp::serve_with(&server_side, &params));
  let send = |message: Message| {
    editor
      .sender
      .send(message)
      .expect("the server should listen")
  };
  send(Message::Notification(Notification {
    method: DidOpenTextDocument::METHOD.to_string(),
    params: serde_json::to_value(DidOpenTextDocumentParams {
      text_document: TextDocumentItem {
        uri: uri.clone(),
        language_id: "voltaic".to_string(),
        version: 1,
        text: source,
      },
    })
    .expect("params serialise"),
  }));
  send(Message::Request(Request {
    id: RequestId::from(1),
    method: Rename::METHOD.to_string(),
    params: serde_json::to_value(RenameParams {
      text_document_position: TextDocumentPositionParams {
        text_document: TextDocumentIdentifier { uri },
        position: at,
      },
      new_name: to.to_string(),
      work_done_progress_params: WorkDoneProgressParams::default(),
    })
    .expect("params serialise"),
  }));
  let answer = loop {
    if let Message::Response(Response {
      response_result, ..
    }) = editor.receiver.recv().expect("a reply should arrive")
    {
      break response_result.err().map(|e| e.message);
    }
  };
  send(Message::Request(Request {
    id: RequestId::from(2),
    method: Shutdown::METHOD.to_string(),
    params: serde_json::Value::Null,
  }));
  send(Message::Notification(Notification {
    method: Exit::METHOD.to_string(),
    params: serde_json::Value::Null,
  }));
  drop(editor);
  server
    .join()
    .expect("the server thread should not panic")
    .expect("the server should exit cleanly");
  answer
}

#[test]
fn every_rename_refusal_matches_its_expectation() {
  let update = std::env::var_os("VOLTAIC_UPDATE").is_some();
  let mut differing = Vec::new();
  for case in cases() {
    let spec = std::fs::read_to_string(&case).expect("should read the case's rename");
    let mut lines = spec.lines();
    let needle = lines.next().expect("the text the cursor follows");
    let to = lines.next().expect("the new name");
    let source_path = case.with_extension("vlt.md");
    let source = std::fs::read_to_string(&source_path).expect("should read the case");
    let code = voltaic_lexer::voltaic_text(&source_path, source.clone());
    let got = refusal(&source_path, position_after(&code, needle), to)
      .unwrap_or_else(|| "(not refused)".to_string());
    let got = format!("{got}\n");
    let expected_path = case.with_extension("stderr");
    if update {
      std::fs::write(&expected_path, &got).expect("should write the expectation");
      continue;
    }
    let expected = std::fs::read_to_string(&expected_path).unwrap_or_default();
    if expected != got {
      differing.push(format!(
        "{}:\n  expected {expected:?}\n  got      {got:?}",
        case.display()
      ));
    }
  }
  assert!(
    !update,
    "rewrote the expectations; review the diff and run again"
  );
  assert!(differing.is_empty(), "{}", differing.join("\n"));
}
