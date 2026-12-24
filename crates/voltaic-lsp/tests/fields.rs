//! #516 AC 3: a field a member reads by its bare name is a `property` semantic
//! token, so a field and a local look different in the editor.
//!
//! Its own file rather than another test in `session.rs`, which sits at the
//! 1,500-line cap `line_cap.rs` enforces. The session harness is the same
//! in-process `Connection` that file uses, cut down to what one request needs.

use lsp_server::{Connection, Message, Notification, Request, RequestId, Response};
use lsp_types::notification::{DidOpenTextDocument, Exit, Notification as NotificationTrait};
use lsp_types::request::{Request as RequestTrait, SemanticTokensFullRequest, Shutdown};
use lsp_types::{
  DidOpenTextDocumentParams, PartialResultParams, SemanticTokenType, SemanticTokens,
  SemanticTokensParams, SemanticTokensServerCapabilities, TextDocumentIdentifier, TextDocumentItem,
  Uri, WorkDoneProgressParams,
};
use std::str::FromStr;

/// A running server and the editor's end of the wire.
struct Session {
  editor: Connection,
  server: Option<std::thread::JoinHandle<Result<(), String>>>,
}

impl Session {
  fn start() -> Self {
    let (server_side, editor) = Connection::memory();
    let server = std::thread::spawn(move || voltaic_lsp::serve(&server_side));
    Self {
      editor,
      server: Some(server),
    }
  }

  fn send(&self, message: Message) {
    self
      .editor
      .sender
      .send(message)
      .expect("the server should be listening");
  }

  fn open(&self, uri: &Uri, text: &str) {
    let params = DidOpenTextDocumentParams {
      text_document: TextDocumentItem {
        uri: uri.clone(),
        language_id: "voltaic".to_string(),
        version: 1,
        text: text.to_string(),
      },
    };
    self.send(Message::Notification(Notification {
      method: DidOpenTextDocument::METHOD.to_string(),
      params: serde_json::to_value(params).expect("params should serialise"),
    }));
  }

  /// The semantic tokens of a document, skipping the notifications before them.
  fn tokens(&self, uri: &Uri) -> SemanticTokens {
    let params = SemanticTokensParams {
      text_document: TextDocumentIdentifier { uri: uri.clone() },
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: PartialResultParams::default(),
    };
    self.send(Message::Request(Request {
      id: RequestId::from(1),
      method: SemanticTokensFullRequest::METHOD.to_string(),
      params: serde_json::to_value(params).expect("params should serialise"),
    }));
    loop {
      if let Message::Response(Response {
        response_result, ..
      }) = self.editor.receiver.recv().expect("a reply should arrive")
      {
        let value = response_result.expect("the server replies with a result");
        return serde_json::from_value(value).expect("a token response");
      }
    }
  }
}

impl Drop for Session {
  /// `shutdown` then `exit`, and the thread must end, as in `session.rs`.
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

/// The page's code, opened under a plain `.vlt` name: the translation keeps
/// every line where it was, and a literate page gets no tokens.
fn code(name: &str) -> String {
  let path = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("../..")
    .join(name);
  let text = std::fs::read_to_string(&path)
    .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
  voltaic_driver::voltaic_text(&path, text)
}

/// The two fields `bump` reads by bare name are `property` tokens, and nothing
/// else is: the delta encoding decoded back to absolute positions gives exactly
/// those two, on the line that holds them.
#[test]
fn a_bare_field_read_in_a_member_is_a_property() {
  let session = Session::start();
  let uri = Uri::from_str("file:///probe.vlt").expect("a literal URI should parse");
  let source = code("crates/voltaic-lsp/tests/fields/member.vlt.md");
  session.open(&uri, &source);
  let tokens = session.tokens(&uri);
  let Some(SemanticTokensServerCapabilities::SemanticTokensOptions(options)) =
    voltaic_lsp::capabilities().semantic_tokens_provider
  else {
    panic!("the legend is advertised")
  };
  let property = options
    .legend
    .token_types
    .iter()
    .position(|t| *t == SemanticTokenType::PROPERTY)
    .expect("the legend has `property`");

  let lines: Vec<&str> = source.lines().collect();
  let (mut line, mut start, mut found) = (0usize, 0usize, Vec::new());
  for token in &tokens.data {
    (line, start) = match token.delta_line {
      0 => (line, start + token.delta_start as usize),
      down => (line + down as usize, token.delta_start as usize),
    };
    if token.token_type as usize == property {
      let text: String = lines[line]
        .chars()
        .skip(start)
        .take(token.length as usize)
        .collect();
      found.push((line, text));
    }
  }
  let read = lines
    .iter()
    .position(|l| l.trim_start().starts_with("count +="))
    .expect("the fixture reads `count`");
  assert_eq!(
    found,
    vec![(read, "count".to_string()), (read, "step".to_string())],
    "exactly the two bare field reads are properties"
  );
}
