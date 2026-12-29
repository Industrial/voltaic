//! Plan 40 §3: an LSP session driven over an in-process `Connection`.
//!
//! Decision 6's reason for doing it this way rather than spawning the binary
//! and speaking JSON-RPC over pipes: this is the **same protocol path** — the
//! same `Message` types, the same serialisation, the same `serve` loop — with
//! no process to manage and no pipes to drain. So a hanging test is a deadlock
//! in the code rather than in the harness.
//!
//! Every test ends by sending `shutdown` and `exit`, which is criterion 8: a
//! server that leaks a thread per session is a bug users report as "my machine
//! is slow", and a test that never shuts the server down would not notice.

use lsp_server::{Connection, Message, Notification, Request, RequestId, Response};
use lsp_types::notification::{
  DidOpenTextDocument, Exit, Notification as NotificationTrait, PublishDiagnostics,
};
use lsp_types::request::{
  DocumentSymbolRequest, FoldingRangeRequest, Formatting, GotoDefinition, HoverRequest,
  Request as RequestTrait, SemanticTokensFullRequest, Shutdown,
};
use lsp_types::{
  DidOpenTextDocumentParams, DocumentFormattingParams, DocumentSymbolParams,
  DocumentSymbolResponse, FoldingRange, FoldingRangeParams, FormattingOptions,
  GotoDefinitionParams, GotoDefinitionResponse, Hover, HoverContents, HoverParams,
  PartialResultParams, Position, PublishDiagnosticsParams, SemanticTokens, TextDocumentIdentifier,
  TextDocumentItem, TextDocumentPositionParams, Uri, WorkDoneProgressParams,
};
use std::str::FromStr;

/// A running server and the editor's end of the wire.
struct Session {
  editor: Connection,
  server: Option<std::thread::JoinHandle<Result<(), String>>>,
}

impl Session {
  /// Start a server on a thread, with the editor's end returned.
  ///
  /// `initialize` is not sent: `serve` does not perform the handshake —
  /// `main` does, before the loop — so a test that sent one would be testing
  /// the binary's first ten lines and would then have to answer the server's
  /// reply. Criterion 1 is asserted directly against `capabilities()`
  /// instead, which is the same value the binary sends.
  fn start() -> Self {
    let (server_side, editor) = Connection::memory();
    let server = std::thread::spawn(move || voltaic_lsp::serve(&server_side));
    Self {
      editor,
      server: Some(server),
    }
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
    self.notify(DidOpenTextDocument::METHOD, &params);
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

  /// Send a request and wait for its response, skipping notifications.
  fn request<P: serde::Serialize>(&self, id: i32, method: &str, params: &P) -> serde_json::Value {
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
      match self.editor.receiver.recv().expect("a reply should arrive") {
        Message::Response(Response {
          response_result, ..
        }) => return response_result.expect("the server replies with a result, never an error"),
        // A `publishDiagnostics` can overtake a reply, which is the protocol
        // working as designed — diagnostics are unsolicited.
        _ => continue,
      }
    }
  }

  /// The next `publishDiagnostics` the server sends.
  fn diagnostics(&self) -> PublishDiagnosticsParams {
    loop {
      match self
        .editor
        .receiver
        .recv()
        .expect("diagnostics should arrive")
      {
        Message::Notification(notification)
          if notification.method == PublishDiagnostics::METHOD =>
        {
          return serde_json::from_value(notification.params).expect("should deserialise");
        }
        _ => continue,
      }
    }
  }
}

impl Drop for Session {
  /// Criterion 8: `shutdown` then `exit`, and the thread must end.
  ///
  /// In `Drop` so that every test gets it without remembering, and so that a
  /// test that fails mid-way still shuts the server down rather than leaving
  /// a thread parked on a channel.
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
    // Dropping the editor's sender closes the channel, which ends the loop
    // even if the handshake above was not honoured — so the join cannot hang.
    if let Some(server) = self.server.take() {
      drop(std::mem::replace(&mut self.editor, Connection::memory().0));
      server
        .join()
        .expect("the server thread should not panic")
        .expect("the server should exit cleanly");
    }
  }
}

fn page() -> Uri {
  Uri::from_str("file:///probe.vlt.md").expect("a literal URI should parse")
}

fn uri() -> Uri {
  Uri::from_str("file:///probe.vlt").expect("a literal URI should parse")
}

fn fixture(name: &str) -> String {
  let path = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("../..")
    .join(name);
  std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("should read {}: {e}", path.display()))
}

/// A literate corpus page's code, for a test that opens it under [`uri`]'s plain
/// `.vlt` name. The translation keeps every line where it was.
fn code(name: &str) -> String {
  let path = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
    .join("../..")
    .join(name);
  voltaic_driver::voltaic_text(&path, fixture(name))
}

/// Criterion 1: the advertised list is exactly what is implemented.
///
/// Asserted as a **count plus the seven names**, so adding a capability to the
/// struct without a handler fails here. The alternative — eyeballing the JSON
/// — is what lets a server drift into advertising what it does not do, and
/// plan 40's criterion 1 says why that is worse than advertising nothing: an
/// editor told a capability exists stops looking for another source for it.
///
/// # Four became seven, and the count is the point
///
/// Plan 71 leaf 5 added `hover`, `definition` and `foldingRange`, and this test
/// is the one it had to change rather than weaken — leaf 5 says so in those
/// terms. The three that arrived are **not** the three plan 40 §6 declined: §6
/// refused the hover that reports a *type* and the definition that follows an
/// *import*, both of which need name resolution. Each of these is a span lookup
/// over an AST that already carries spans, and `capabilities.vlt`'s own doc
/// comment carries the table of what each one never does.
///
/// # Seven became nine
///
/// Plan 100 leaf 7 (Industrial/voltaic#220) added `inlayHint` and `codeAction`:
/// the inferred judgement beside each unsigned definition, and the action that
/// writes its type as a signature. Neither needs the scope tree — both read
/// Lattice's judgements of one file, the ones `voltaic sig` prints. This test
/// used to assert `code_action_provider.is_none()`; it now also asserts the
/// exact key set the server sends, which is the count the heading promised.
///
/// # Nine became eleven
///
/// Industrial/voltaic#157 added `codeLens` and `executeCommand`: the
/// "Evaluate" lens on a binding that is not evaluated on save, and the
/// `voltaic.evaluate` command it runs. Sync now asks for `didSave` too, which
/// is when evaluation happens. `tests/evaluate.rs` drives all three.
///
/// # Eleven became fourteen
///
/// Industrial/voltaic#41 added `completion`, `references` and `rename`. They
/// were declined here for want of a scope tree; #39's query layer
/// (`voltaic_lattice::Query`) is that tree, built from Lattice's own walk, so
/// the server still holds no resolver of its own. `tests/navigate.rs` drives
/// all three.
#[test]
fn capabilities_are_exactly_the_fourteen_implemented() {
  let advertised = voltaic_lsp::capabilities();
  assert!(advertised.text_document_sync.is_some(), "sync");
  assert!(advertised.document_symbol_provider.is_some(), "symbols");
  assert!(
    advertised.document_formatting_provider.is_some(),
    "formatting"
  );
  assert!(advertised.semantic_tokens_provider.is_some(), "tokens");
  assert!(advertised.hover_provider.is_some(), "hover");
  assert!(advertised.definition_provider.is_some(), "definition");
  assert!(advertised.folding_range_provider.is_some(), "folding");
  assert!(advertised.inlay_hint_provider.is_some(), "inlay hints");
  assert!(advertised.code_action_provider.is_some(), "code actions");
  assert!(advertised.code_lens_provider.is_some(), "code lenses");
  assert!(
    advertised.execute_command_provider.is_some(),
    "the evaluate command"
  );

  assert!(advertised.completion_provider.is_some(), "completion");
  assert!(advertised.references_provider.is_some(), "references");
  assert!(advertised.rename_provider.is_some(), "rename");

  let sent = serde_json::to_value(&advertised).expect("capabilities serialise");
  let mut keys: Vec<&str> = sent
    .as_object()
    .expect("an object")
    .keys()
    .map(String::as_str)
    .collect();
  keys.sort_unstable();
  assert_eq!(
    keys,
    [
      "codeActionProvider",
      "codeLensProvider",
      "completionProvider",
      "definitionProvider",
      "documentFormattingProvider",
      "documentSymbolProvider",
      "executeCommandProvider",
      "foldingRangeProvider",
      "hoverProvider",
      "inlayHintProvider",
      "referencesProvider",
      "renameProvider",
      "semanticTokensProvider",
      "textDocumentSync",
    ],
    "exactly the fourteen implemented, and nothing else"
  );
}

/// Criterion 2: a syntax error is reported against the `.vlt`, with its `VLT`
/// code.
#[test]
fn a_syntax_error_publishes_an_rdx_diagnostic() {
  let session = Session::start();
  // `main =` with nothing indented under it: the body is missing, which is a
  // parse error rather than a lex one.
  session.open(&uri(), "main : ()\nmain =\n");
  let published = session.diagnostics();

  assert_eq!(published.uri, uri());
  assert!(
    !published.diagnostics.is_empty(),
    "a broken file should publish something"
  );
  let first = &published.diagnostics[0];
  assert_eq!(first.source.as_deref(), Some("voltaic"));
  let code = match first.code.as_ref().expect("a diagnostic carries a code") {
    lsp_types::NumberOrString::String(text) => text.clone(),
    lsp_types::NumberOrString::Number(n) => n.to_string(),
  };
  assert!(
    code.starts_with("VLT"),
    "the code should be Voltaic's own, got {code}"
  );
  assert_eq!(
    first.severity,
    Some(lsp_types::DiagnosticSeverity::ERROR),
    "a parse failure is an error"
  );
}

/// Criterion 3: `VLT1001` is a **warning**, and the pragma suppresses it.
///
/// Plan 38 built both halves. This asserts they survive the trip through the
/// protocol, where a severity is an integer and an off-by-one is invisible.
///
/// Plan 53 made it three cases rather than two. The attribute silences the
/// warning outright and is consumed, so the document is clean; the comment
/// silences it and raises `VLT1002` in its place, which is the deprecation
/// replacing what used to be a silent no-op.
#[test]
fn the_unwrap_lint_is_a_warning_and_the_pragma_silences_it() {
  let session = Session::start();
  session.open(
    &uri(),
    "main : ()\nmain =\n  x = .unwrap (Some 1)\n  println! \\-> \"{x}\"\n  ()\n",
  );
  let published = session.diagnostics();
  let warnings: Vec<_> = published
    .diagnostics
    .iter()
    .filter(|d| d.severity == Some(lsp_types::DiagnosticSeverity::WARNING))
    .collect();
  assert_eq!(warnings.len(), 1, "one unwrap, one warning: {published:?}");
  let code = match warnings[0].code.as_ref().expect("a code") {
    lsp_types::NumberOrString::String(text) => text.clone(),
    lsp_types::NumberOrString::Number(n) => n.to_string(),
  };
  assert_eq!(code, "VLT1001");

  let pragma = Session::start();
  pragma.open(
    &uri(),
    "main : ()\nmain =\n  @voltaic::allow unwrap\n  x = .unwrap (Some 1)\n  println! \\-> \"{x}\"\n  ()\n",
  );
  assert!(
    pragma.diagnostics().diagnostics.is_empty(),
    "the attribute should suppress it, and is consumed rather than reported"
  );

  let deprecated = Session::start();
  deprecated.open(
    &uri(),
    "main : ()\nmain =\n  x = .unwrap (Some 1)  -- voltaic: allow unwrap\n  println! \\-> \"{x}\"\n  ()\n",
  );
  let published = deprecated.diagnostics();
  let codes: Vec<String> = published
    .diagnostics
    .iter()
    .map(|d| match d.code.as_ref().expect("a code") {
      lsp_types::NumberOrString::String(text) => text.clone(),
      lsp_types::NumberOrString::Number(n) => n.to_string(),
    })
    .collect();
  assert_eq!(
    codes,
    vec!["VLT1002".to_string()],
    "the comment should suppress `VLT1001` and deprecate itself: {published:?}"
  );
}

/// Criterion 4: `documentSymbol` returns the item list.
#[test]
fn document_symbols_are_the_items() {
  let session = Session::start();
  let source = code("examples/class.vlt.md");
  session.open(&uri(), &source);

  let value = session.request(
    1,
    DocumentSymbolRequest::METHOD,
    &DocumentSymbolParams {
      text_document: TextDocumentIdentifier { uri: uri() },
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: lsp_types::PartialResultParams::default(),
    },
  );
  let response: DocumentSymbolResponse = serde_json::from_value(value).expect("a symbol response");
  let DocumentSymbolResponse::Nested(found) = response else {
    panic!("the server replies with the nested form");
  };

  let expected = voltaic_parser::parse_source(&source)
    .expect("the example parses")
    .items
    .len();
  assert_eq!(found.len(), expected, "one symbol per item");
  // The names are the declarations', which is what makes an outline useful.
  let names: Vec<&str> = found.iter().map(|s| s.name.as_str()).collect();
  assert!(names.contains(&"Shape"), "the class is there: {names:?}");
  assert!(names.contains(&"main"), "and main: {names:?}");
}

/// Criterion 5: an edit for a non-canonical document, none for an example.
///
/// The second half is plan 34 §1.5's *"the corpus is the style guide"*
/// asserted through the protocol rather than through the formatter's own
/// tests.
#[test]
fn formatting_edits_only_what_is_not_canonical() {
  let session = Session::start();
  // Two blank lines where one is canonical, which is leaf 1's rule and needs
  // no construct to demonstrate.
  session.open(
    &uri(),
    "main : ()\nmain =\n  println! \\-> \"{1}\"\n  ()\n\n\n",
  );
  let edits = formatting_of(&session, 1);
  assert_eq!(edits.len(), 1, "one full-range edit");
  assert!(
    edits[0].new_text.ends_with("  ()\n"),
    "and it is the canonical text: {:?}",
    edits[0].new_text
  );

  let canonical = Session::start();
  canonical.open(&uri(), &fixture("examples/hello.vlt.md"));
  assert!(
    formatting_of(&canonical, 2).is_empty(),
    "an example is already canonical, so there is nothing to edit"
  );
}

fn formatting_of(session: &Session, id: i32) -> Vec<lsp_types::TextEdit> {
  let value = session.request(
    id,
    Formatting::METHOD,
    &DocumentFormattingParams {
      text_document: TextDocumentIdentifier { uri: uri() },
      options: FormattingOptions::default(),
      work_done_progress_params: WorkDoneProgressParams::default(),
    },
  );
  serde_json::from_value(value).unwrap_or_default()
}

/// Criterion 6: the delta encoding is correct, asserted by decoding it back.
///
/// A relative encoding is exactly where a wrong length shifts every later
/// token silently, so the assertion reconstructs absolute positions and checks
/// them against the source's own lines.
#[test]
fn semantic_tokens_decode_to_the_right_places() {
  let session = Session::start();
  let source = "main : ()\nmain =\n  println! \\-> \"{1}\"\n  ()\n";
  session.open(&uri(), source);

  let tokens: SemanticTokens =
    serde_json::from_value(tokens_of(&session, 1)).expect("a token response");
  assert!(!tokens.data.is_empty(), "there are tokens");

  let lines: Vec<&str> = source.lines().collect();
  let legend = voltaic_lsp::capabilities();
  let count = match legend.semantic_tokens_provider {
    Some(lsp_types::SemanticTokensServerCapabilities::SemanticTokensOptions(options)) => {
      options.legend.token_types.len()
    }
    _ => panic!("the legend is advertised"),
  };

  let mut line = 0usize;
  let mut start = 0usize;
  for token in &tokens.data {
    if token.delta_line > 0 {
      line += token.delta_line as usize;
      start = token.delta_start as usize;
    } else {
      start += token.delta_start as usize;
    }
    let text = lines
      .get(line)
      .unwrap_or_else(|| panic!("a token claims line {line}, which the source does not have"));
    let end = start + token.length as usize;
    assert!(
      end <= text.chars().count(),
      "a token runs past the end of line {line}: {start}..{end} of {:?}",
      text
    );
    assert!(
      (token.token_type as usize) < count,
      "the type index {} is outside the legend of {count}",
      token.token_type
    );
  }

  // The first token is `main`, an identifier, at the start of line 0 — which
  // pins the encoding's base case: a first token has to be absolute.
  assert_eq!(tokens.data[0].delta_line, 0);
  assert_eq!(tokens.data[0].delta_start, 0);
  assert_eq!(tokens.data[0].length, 4);
}

/// Criterion 7: a document that does not parse answers every request.
///
/// An editor sends requests while the user is mid-keystroke, so the
/// half-written state is the normal state. A server that panicked here would
/// be useless in exactly the moment it is needed — and because `serve` runs on
/// a thread, a panic would surface as the `Drop` impl's join failing rather
/// than as a hang.
#[test]
fn a_broken_document_answers_everything() {
  let session = Session::start();
  session.open(&uri(), "main : ()\nmain =\n  println! \\-> \"{(((}\"\n");
  // The diagnostics come first and prove the document is genuinely broken.
  assert!(!session.diagnostics().diagnostics.is_empty());

  // Asserted on the wire value rather than on the deserialised enum.
  // `DocumentSymbolResponse` has two variants that are both JSON arrays —
  // `Flat` and `Nested` — so an **empty** one is ambiguous and serde picks
  // whichever it tries first. A test that matched on the variant failed here
  // with `the nested form` while the server was behaving correctly, which is
  // the protocol's shape and not a defect to work around.
  let symbols = session.request(
    1,
    DocumentSymbolRequest::METHOD,
    &DocumentSymbolParams {
      text_document: TextDocumentIdentifier { uri: uri() },
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: lsp_types::PartialResultParams::default(),
    },
  );
  assert_eq!(
    symbols,
    serde_json::json!([]),
    "no symbols, rather than a panic"
  );

  assert!(
    formatting_of(&session, 2).is_empty(),
    "no edit, rather than a panic"
  );

  let tokens: SemanticTokens =
    serde_json::from_value(tokens_of(&session, 3)).expect("a token response");
  // No assertion on the count: unbalanced parentheses are a **lex** error in
  // Voltaic, not a parse one — `VLT0012`, `UnbalancedDelimiter`, because the
  // lexer tracks bracket depth to decide where a continuation line ends. So
  // this file does not lex and has no tokens, which is the right answer and
  // not the one the first version of this test assumed.
  let _ = tokens;
}

/// And the other kind of broken: a document that **lexes** but does not parse
/// still gets its colour.
///
/// Worth its own test rather than a second assertion above, because the two
/// failures are at different stages and only this one proves the useful
/// property — that a syntax error does not take the highlighting with it.
#[test]
fn a_document_that_lexes_still_colours() {
  let session = Session::start();
  // A signature with no equation under it: lexes cleanly, fails to parse.
  session.open(&uri(), "main : ()\nmain =\n");
  assert!(!session.diagnostics().diagnostics.is_empty());

  let tokens: SemanticTokens =
    serde_json::from_value(tokens_of(&session, 1)).expect("a token response");
  assert!(
    !tokens.data.is_empty(),
    "a file that lexes still colours, even when it does not parse"
  );
}

fn tokens_of(session: &Session, id: i32) -> serde_json::Value {
  session.request(
    id,
    SemanticTokensFullRequest::METHOD,
    &lsp_types::SemanticTokensParams {
      text_document: TextDocumentIdentifier { uri: uri() },
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: lsp_types::PartialResultParams::default(),
    },
  )
}

/// An unadvertised method gets a `null` result rather than an error.
///
/// Plan 40's `answer` says why: an error reply shows up in the user's log as
/// though they had done something wrong, when it was the editor that asked.
#[test]
fn an_unknown_method_is_answered_with_null() {
  let session = Session::start();
  session.open(&uri(), "main : ()\nmain =\n  println! \\-> \"{1}\"\n  ()\n");
  let _ = session.diagnostics();
  let value = session.request(1, "textDocument/hover", &serde_json::Value::Null);
  assert_eq!(value, serde_json::Value::Null);
}

/// Plan 71 leaf 5: `hover` names the declaration the cursor is inside.
///
/// A **position in a fixture**, never a string literal — `AGENTS.md`'s rule,
/// and leaf 5's AC restates it. The position is computed from the fixture's own
/// text rather than hardcoded, so an edit to the example moves the cursor with
/// it instead of silently pointing somewhere else.
#[test]
fn hover_names_the_declaration_under_the_cursor() {
  let session = Session::start();
  let source = code("tests/unreachable/operator.vlt.md");
  session.open(&uri(), &source);

  let at = position_of(&source, "merge a b =");
  let value = session.request(
    1,
    HoverRequest::METHOD,
    &HoverParams {
      text_document_position_params: TextDocumentPositionParams {
        text_document: TextDocumentIdentifier { uri: uri() },
        position: at,
      },
      work_done_progress_params: WorkDoneProgressParams::default(),
    },
  );
  let answer: Option<Hover> = serde_json::from_value(value).expect("a hover response");
  let hover = answer.expect("a cursor inside a function should hover");
  let HoverContents::Markup(markup) = hover.contents else {
    panic!("the server replies with markup");
  };
  assert!(
    markup.value.contains("fn merge"),
    "the hover should name the enclosing declaration, got {:?}",
    markup.value
  );
  // And its first line, which for a function is the signature — the one line
  // of a Voltaic declaration that says the most.
  assert!(
    markup.value.contains("merge : BTreeSet u32"),
    "and show its signature line, got {:?}",
    markup.value
  );
  assert!(
    hover.range.is_some(),
    "a hover carries the range it describes"
  );
}

/// And a cursor outside every declaration hovers nothing.
///
/// The other half of the contract: `hover` either names the enclosing
/// declaration or returns nothing, and never guesses.
///
/// The position is inside a **leading comment**, which is the one place inside
/// a file that is reliably outside every item span: comments are trivia, and an
/// item's span starts at its first *token*. A position past the end of the file
/// would not do — `offset_of` clamps to the nearest real offset by design, so
/// it lands on the last item, and that clamp is what keeps a cursor racing
/// against an edit from producing an error in the user's log.
#[test]
fn hover_outside_a_declaration_is_none() {
  let session = Session::start();
  session.open(
    &uri(),
    "-- a comment above the item\nmain : ()\nmain =\n  ()\n",
  );
  let value = session.request(
    1,
    HoverRequest::METHOD,
    &HoverParams {
      text_document_position_params: TextDocumentPositionParams {
        text_document: TextDocumentIdentifier { uri: uri() },
        position: Position {
          line: 0,
          character: 5,
        },
      },
      work_done_progress_params: WorkDoneProgressParams::default(),
    },
  );
  let answer: Option<Hover> = serde_json::from_value(value).expect("a hover response");
  assert!(answer.is_none(), "nothing there, so nothing to say");
}

/// Plan 71 leaf 5: `definition` jumps to the declaration in the same file.
#[test]
fn definition_finds_the_declaration_in_this_file() {
  let session = Session::start();
  let source = code("tests/unreachable/operator.vlt.md");
  session.open(&uri(), &source);

  // The `merge` on the `infixl` line is a **use**; the declaration is above it.
  let at = position_of(&source, "infixl 6 <+> = merge");
  let at = Position {
    line: at.line,
    character: at.character + 15,
  };
  let value = session.request(
    1,
    GotoDefinition::METHOD,
    &GotoDefinitionParams {
      text_document_position_params: TextDocumentPositionParams {
        text_document: TextDocumentIdentifier { uri: uri() },
        position: at,
      },
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: PartialResultParams::default(),
    },
  );
  let answer: Option<GotoDefinitionResponse> =
    serde_json::from_value(value).expect("a definition response");
  let GotoDefinitionResponse::Scalar(location) = answer.expect("`merge` is declared in this file")
  else {
    panic!("the server replies with a single location");
  };
  assert_eq!(location.uri, uri(), "the same document");
  let declared_at = position_of(&source, "merge : BTreeSet u32");
  assert_eq!(
    location.range.start.line, declared_at.line,
    "it should point at the declaration, not at the use"
  );
}

/// And a name this file does not declare answers with nothing.
///
/// Not an error and not a guess: the lookup is same-file by design, so an
/// imported name is outside the contract and the editor keeps its own fallback
/// for that request.
#[test]
fn definition_of_a_name_this_file_does_not_declare_is_none() {
  let session = Session::start();
  let source = "main : ()\nmain =\n  println! \\-> \"hi\"\n";
  session.open(&uri(), source);
  let value = session.request(
    1,
    GotoDefinition::METHOD,
    &GotoDefinitionParams {
      text_document_position_params: TextDocumentPositionParams {
        text_document: TextDocumentIdentifier { uri: uri() },
        // On `println`, which no item here declares.
        position: Position {
          line: 2,
          character: 3,
        },
      },
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: PartialResultParams::default(),
    },
  );
  let answer: Option<GotoDefinitionResponse> =
    serde_json::from_value(value).expect("a definition response");
  assert!(answer.is_none(), "not this file's name, so not its answer");
}

/// Plan 71 leaf 5: `foldingRange` is the indented blocks, from the lexer.
///
/// The assertion is structural rather than a count: every range must start
/// above where it ends, and the file's own `main =` header must be foldable.
/// A count would pin the fixture's shape rather than the capability's.
#[test]
fn folding_ranges_are_the_indented_blocks() {
  let session = Session::start();
  let source = code("tests/unreachable/operator.vlt.md");
  session.open(&uri(), &source);

  let value = session.request(
    1,
    FoldingRangeRequest::METHOD,
    &FoldingRangeParams {
      text_document: TextDocumentIdentifier { uri: uri() },
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: PartialResultParams::default(),
    },
  );
  let found: Vec<FoldingRange> = serde_json::from_value(value).expect("a folding response");
  assert!(
    !found.is_empty(),
    "a file with indented bodies should fold somewhere"
  );
  for range in &found {
    assert!(
      range.end_line > range.start_line,
      "a fold spans more than one line, got {range:?}"
    );
  }
  // `main =` opens the longest block in the fixture, so its header line must
  // be the start of some range.
  let main_at = position_of(&source, "main =\n");
  assert!(
    found.iter().any(|r| r.start_line == main_at.line),
    "the `main =` header should be foldable, got {found:?}"
  );
}

/// And a document that does not lex folds nothing rather than erroring.
#[test]
fn folding_a_broken_document_is_empty() {
  let session = Session::start();
  // An unterminated string: the lexer stops, so there are no indent tokens to
  // trust.
  session.open(&uri(), "main : ()\nmain =\n  \"unterminated\n");
  let value = session.request(
    1,
    FoldingRangeRequest::METHOD,
    &FoldingRangeParams {
      text_document: TextDocumentIdentifier { uri: uri() },
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: PartialResultParams::default(),
    },
  );
  let found: Vec<FoldingRange> = serde_json::from_value(value).expect("a folding response");
  assert!(
    found.is_empty(),
    "half a file's folds is worse than none, got {found:?}"
  );
}

/// The line and column of `needle`'s first byte in `source`.
///
/// So a cursor position is derived from the fixture rather than written down.
/// A hardcoded line number is the thing that rots when an example gains a
/// comment, and it rots **silently** — the test still passes, pointing at
/// whatever moved into that line.
fn position_of(source: &str, needle: &str) -> Position {
  let at = source
    .find(needle)
    .unwrap_or_else(|| panic!("the fixture should contain {needle:?}"));
  let before = &source[..at];
  let line = before.matches('\n').count();
  let line_start = before.rfind('\n').map_or(0, |i| i + 1);
  let character: usize = source[line_start..at].chars().map(char::len_utf16).sum();
  Position {
    line: u32::try_from(line).unwrap_or(u32::MAX),
    character: u32::try_from(character).unwrap_or(u32::MAX),
  }
}

/// Plan 100 leaf 7's fixture: signed and unsigned definitions side by side.
const INFERRED: &str = "crates/voltaic-lsp/tests/inferred/signatures.vlt.md";

/// What `voltaic sig` prints for [`INFERRED`], captured beside it. The hints
/// must show these judgements and no others, so the server cannot drift from
/// the command line.
const LISTING: &str = "crates/voltaic-lsp/tests/inferred/signatures.listing";

/// The whole document, as a range.
fn everything(source: &str) -> lsp_types::Range {
  lsp_types::Range {
    start: Position {
      line: 0,
      character: 0,
    },
    end: Position {
      line: u32::try_from(source.lines().count()).unwrap_or(u32::MAX),
      character: 0,
    },
  }
}

fn hints_of(session: &Session, id: i32, uri: &Uri, source: &str) -> Vec<lsp_types::InlayHint> {
  let value = session.request(
    id,
    lsp_types::request::InlayHintRequest::METHOD,
    &lsp_types::InlayHintParams {
      work_done_progress_params: WorkDoneProgressParams::default(),
      text_document: TextDocumentIdentifier { uri: uri.clone() },
      range: everything(source),
    },
  );
  let answer: Option<Vec<lsp_types::InlayHint>> =
    serde_json::from_value(value).expect("an inlay hint response");
  answer.unwrap_or_default()
}

fn actions_at(session: &Session, id: i32, at: Position) -> Vec<lsp_types::CodeActionOrCommand> {
  let value = session.request(
    id,
    lsp_types::request::CodeActionRequest::METHOD,
    &lsp_types::CodeActionParams {
      text_document: TextDocumentIdentifier { uri: page() },
      range: lsp_types::Range { start: at, end: at },
      context: lsp_types::CodeActionContext::default(),
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: PartialResultParams::default(),
    },
  );
  let answer: Option<Vec<lsp_types::CodeActionOrCommand>> =
    serde_json::from_value(value).expect("a code action response");
  answer.unwrap_or_default()
}

/// The identifier that ends at `at`, read back out of the document.
fn name_before(source: &str, at: Position) -> String {
  let line = source
    .lines()
    .nth(at.line as usize)
    .expect("the hint is on a line of the document");
  let head = &line[..at.character as usize];
  let start = head
    .rfind(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
    .map_or(0, |i| i + 1);
  head[start..].to_string()
}

/// The byte offset of an LSP position, for the ASCII fixture.
fn offset_in(source: &str, at: Position) -> usize {
  let mut offset = 0;
  for (index, line) in source.split_inclusive('\n').enumerate() {
    if index == at.line as usize {
      return offset + at.character as usize;
    }
    offset += line.len();
  }
  source.len()
}

/// Apply the one action's edits to `source`, as an editor would.
fn applied(source: &str, action: &lsp_types::CodeActionOrCommand) -> String {
  let lsp_types::CodeActionOrCommand::CodeAction(action) = action else {
    panic!("the server answers with code actions, not commands");
  };
  assert_eq!(
    action.kind,
    Some(lsp_types::CodeActionKind::REFACTOR_REWRITE)
  );
  let edits = action
    .edit
    .as_ref()
    .and_then(|edit| edit.changes.as_ref())
    .and_then(|changes| changes.get(&page()))
    .expect("the action carries an edit to this document");
  let mut text = source.to_string();
  let mut ordered = edits.clone();
  ordered.sort_by_key(|edit| std::cmp::Reverse(offset_in(source, edit.range.start)));
  for edit in ordered {
    let start = offset_in(source, edit.range.start);
    let end = offset_in(source, edit.range.end);
    text.replace_range(start..end, &edit.new_text);
  }
  text
}

/// The type half of a `voltaic sig` line: everything before its row and modes.
fn type_half(judgement: &str) -> &str {
  let end = [" ! ", " @ "]
    .iter()
    .filter_map(|mark| judgement.find(mark))
    .min()
    .unwrap_or(judgement.len());
  &judgement[..end]
}

/// The listing's judgement of `name`.
fn listed(name: &str) -> String {
  let listing = fixture(LISTING);
  let prefix = format!("{name} : ");
  listing
    .lines()
    .find_map(|line| line.strip_prefix(&prefix))
    .unwrap_or_else(|| panic!("`voltaic sig` lists `{name}`"))
    .to_string()
}

/// Plan 100 leaf 7: every unsigned definition shows its inferred judgement
/// beside its name — the text `voltaic sig` prints — and a signed one shows
/// nothing, because its signature is already on the page.
#[test]
fn inlay_hints_show_each_unsigned_definitions_judgement() {
  let session = Session::start();
  let source = fixture(INFERRED);
  session.open(&page(), &source);

  let hints = hints_of(&session, 1, &page(), &source);
  let listing = fixture(LISTING);
  let mut named = Vec::new();
  for hint in &hints {
    let lsp_types::InlayHintLabel::String(label) = &hint.label else {
      panic!("a hint is one string");
    };
    let name = name_before(&source, hint.position);
    assert!(
      listing
        .lines()
        .any(|line| line == format!("{name} {label}")),
      "`{name} {label}` should be a line `voltaic sig` prints:\n{listing}"
    );
    assert_eq!(hint.kind, Some(lsp_types::InlayHintKind::TYPE));
    named.push(name);
  }
  named.sort();
  assert_eq!(
    named,
    ["doubled", "loose", "shown"],
    "one hint per unsigned definition, none for `label` or `scaled`"
  );
}

/// Plan 100 leaf 7's code action: on an unsigned definition it writes the
/// inferred type above the equation, moving `export` onto the signature line
/// — a signature cannot sit above `export shown p = …` (VLT0105). The result
/// parses, and the definition no longer gets a hint, because it is signed.
#[test]
fn the_code_action_writes_the_inferred_type_as_a_signature() {
  let source = fixture(INFERRED);
  for (equation, visibility, name) in [
    ("pub shown p", "pub ", "shown"),
    ("pub(crate) doubled n", "pub(crate) ", "doubled"),
  ] {
    let session = Session::start();
    session.open(&page(), &source);
    let found = actions_at(&session, 1, position_of(&source, equation));
    assert_eq!(found.len(), 1, "one action at `{equation}`, got {found:?}");
    let edited = applied(&source, &found[0]);

    let judgement = listed(name);
    let written = type_half(&judgement);
    let parameter = equation.rsplit(' ').next().expect("a parameter");
    let expected = format!("{visibility}{name} : {written}\n{name} {parameter} =");
    assert!(
      edited.contains(&expected),
      "the action should write `{name} : {written}` above the equation:\n{edited}"
    );
    assert!(
      voltaic_parser::parse_source(&voltaic_lexer::translate(&edited)).is_ok(),
      "the edited document should parse:\n{edited}"
    );

    let signed = Uri::from_str("file:///signed.vlt.md").expect("a literal URI should parse");
    session.open(&signed, &edited);
    let after = hints_of(&session, 2, &signed, &edited);
    assert!(
      after
        .iter()
        .all(|hint| name_before(&edited, hint.position) != name),
      "`{name}` is signed now, so it gets no hint"
    );
    assert_eq!(after.len(), 2, "the other two stay unsigned");
  }
}

/// No action where there is nothing to write: a definition already signed,
/// and one whose inferred type still has holes (`?N`), which has no Rust
/// spelling and could not be written as a signature.
#[test]
fn no_code_action_on_a_signed_or_unfinished_definition() {
  let session = Session::start();
  let source = fixture(INFERRED);
  session.open(&page(), &source);
  assert!(
    listed("loose").contains('?'),
    "the fixture's `loose` should still have a hole"
  );
  for (id, equation) in [(1, "scaled n = n * 2"), (2, "loose p")] {
    let found = actions_at(&session, id, position_of(&source, equation));
    assert!(found.is_empty(), "no action at `{equation}`, got {found:?}");
  }
}

/// #226's fixture: unsigned published methods beside unsigned free functions.
const METHODS: &str = "crates/voltaic-lsp/tests/inferred/methods.vlt.md";

/// What `voltaic sig --require-signatures` prints for [`METHODS`], committed
/// beside it. `crates/voltaic-cli/tests/require_signatures.rs` keeps it equal to
/// the command's real output, so the action is compared with the command and
/// not with a copy that could go stale.
const SUGGESTED: &str = "crates/voltaic-lsp/tests/inferred/methods.suggested";

/// Each `(position, name, type)` the command suggests: the position is where
/// its refusal points, the start of the definition.
fn suggestions() -> Vec<(Position, String, String)> {
  let listing = fixture(SUGGESTED);
  let mut found = Vec::new();
  let mut lines = listing.lines();
  while let Some(line) = lines.next() {
    if !line.ends_with("is published with no written signature") {
      continue;
    }
    let mut at = line.split(':').skip(1).take(2).map(|n| {
      n.parse::<u32>()
        .expect("the refusal names a line and a column")
    });
    let (row, column) = (at.next().expect("a line"), at.next().expect("a column"));
    let next = lines.next().expect("a suggestion follows the refusal");
    let (name, ty) = next
      .trim_start()
      .strip_prefix("write  ")
      .and_then(|rest| rest.split_once(" : "))
      .unwrap_or_else(|| panic!("expected a `write` line, found {next:?}"));
    found.push((
      Position {
        line: row - 1,
        character: column - 1,
      },
      name.to_string(),
      ty.to_string(),
    ));
  }
  found
}

/// The one edit an action carries.
fn inserted(action: &lsp_types::CodeActionOrCommand) -> lsp_types::TextEdit {
  let lsp_types::CodeActionOrCommand::CodeAction(action) = action else {
    panic!("the server answers with code actions, not commands");
  };
  let edits = action
    .edit
    .as_ref()
    .and_then(|edit| edit.changes.as_ref())
    .and_then(|changes| changes.get(&page()))
    .expect("the action carries an edit to this document");
  assert_eq!(edits.len(), 1, "one insertion per action");
  edits[0].clone()
}

/// The indentation of the line `at` is on.
fn indent_at(source: &str, at: Position) -> String {
  source
    .lines()
    .nth(at.line as usize)
    .expect("the position is on a line of the document")
    .chars()
    .take_while(|c| c.is_whitespace())
    .collect()
}

/// #226: on an instance member the action writes the signature `voltaic sig
/// --require-signatures` suggests, receiver borrowed as inferred, at the
/// member's own indentation — so the equation below it stays in the block.
#[test]
fn the_code_action_writes_a_methods_signature_with_its_receiver() {
  let source = fixture(METHODS);
  let session = Session::start();
  session.open(&page(), &source);
  let (at, name, ty) = suggestions()
    .into_iter()
    .find(|s| s.1 == "depth")
    .expect("the command suggests a signature for `depth`");
  assert!(
    ty.contains("Self"),
    "the suggestion spells the receiver: {ty}"
  );
  let found = actions_at(&session, 1, at);
  assert_eq!(found.len(), 1, "one action on `depth`, got {found:?}");
  let edited = applied(&source, &found[0]);
  let indent = indent_at(&source, at);
  let expected = format!("{indent}pub {name} : {ty}\n{indent}{name} (it Point) =");
  assert!(
    edited.contains(&expected),
    "the action should write `{name} : {ty}` above the member:\n{edited}"
  );
  assert!(
    voltaic_parser::parse_source(&voltaic_lexer::translate(&edited)).is_ok(),
    "the edited document should parse:\n{edited}"
  );

  let signed = Uri::from_str("file:///signed.vlt.md").expect("a literal URI should parse");
  session.open(&signed, &edited);
  let after = hints_of(&session, 2, &signed, &edited);
  assert!(
    after
      .iter()
      .all(|hint| name_before(&edited, hint.position) != name),
    "`{name}` is signed now, so it gets no hint"
  );
}

/// #226: the editor and the command suggest the same line. Every action over
/// the fixture inserts exactly `name : τ` from the command's `write` line,
/// followed by the definition's indentation so its equation keeps its column.
/// That there is no action beyond these is the next test's count.
#[test]
fn every_code_action_inserts_what_sig_suggests() {
  let source = fixture(METHODS);
  let session = Session::start();
  session.open(&page(), &source);
  let suggested = suggestions();
  assert_eq!(
    suggested.iter().map(|s| s.1.as_str()).collect::<Vec<_>>(),
    ["depth", "across", "shown", "applied"],
    "the expectation covers two methods and two free functions"
  );
  for (id, (at, name, ty)) in (1..).zip(&suggested) {
    let found = actions_at(&session, id, *at);
    assert_eq!(found.len(), 1, "one action on `{name}`, got {found:?}");
    let edit = inserted(&found[0]);
    assert_eq!(
      edit.new_text,
      format!("{name} : {ty}\n{}", indent_at(&source, *at)),
      "the action on `{name}` should insert the command's suggestion"
    );
  }
}

/// #226, after #223's paste test: every action applied at once gives a
/// document that satisfies `--require-signatures` and emits byte-identical
/// Rust to the unsigned one — and, where a rustc answers, that rustc accepts.
#[test]
fn the_written_signatures_build_to_the_same_rust() {
  let source = fixture(METHODS);
  let session = Session::start();
  session.open(&page(), &source);
  let value = session.request(
    1,
    lsp_types::request::CodeActionRequest::METHOD,
    &lsp_types::CodeActionParams {
      text_document: TextDocumentIdentifier { uri: page() },
      range: everything(&source),
      context: lsp_types::CodeActionContext::default(),
      work_done_progress_params: WorkDoneProgressParams::default(),
      partial_result_params: PartialResultParams::default(),
    },
  );
  let found: Option<Vec<lsp_types::CodeActionOrCommand>> =
    serde_json::from_value(value).expect("a code action response");
  let found = found.unwrap_or_default();
  assert_eq!(
    found.len(),
    suggestions().len(),
    "one action per suggestion"
  );
  let mut edits: Vec<lsp_types::TextEdit> = found.iter().map(inserted).collect();
  edits.sort_by_key(|edit| std::cmp::Reverse(offset_in(&source, edit.range.start)));
  let mut edited = source.clone();
  for edit in edits {
    let start = offset_in(&source, edit.range.start);
    let end = offset_in(&source, edit.range.end);
    edited.replace_range(start..end, &edit.new_text);
  }

  let mut program = voltaic_parser::parse_source(&voltaic_lexer::translate(&edited))
    .unwrap_or_else(|e| panic!("the edited document should parse: {e:?}\n{edited}"));
  voltaic_driver::settle_members(&mut program);
  let walked = voltaic_lattice::walk(&program);
  let outcome = voltaic_lattice::solve_with(&walked.store, &walked.known);
  let missing = voltaic_lattice::unwritten(&walked, &outcome);
  assert!(
    missing.is_empty(),
    "every published definition is signed now, but {missing:?} are not:\n{edited}"
  );

  let scratch = std::env::temp_dir().join(format!("voltaic-lsp-written-{}", std::process::id()));
  std::fs::create_dir_all(&scratch).expect("should make a scratch directory");
  let before = scratch.join("before.vlt.md");
  let after = scratch.join("after.vlt.md");
  std::fs::write(&before, &source).expect("should copy the fixture");
  std::fs::write(&after, &edited).expect("should write the edited document");
  let rust_before = voltaic_driver::emit_file(&before, "methods.vlt.md").map(|e| e.rust);
  let rust_after = voltaic_driver::emit_file(&after, "methods.vlt.md").map(|e| e.rust);
  let checked = voltaic_driver::rustc_path()
    .map(|_| voltaic_driver::check(&after, &voltaic_lexer::translate(&edited)));
  std::fs::remove_dir_all(&scratch).ok();

  assert_eq!(
    rust_before.expect("the unsigned fixture emits"),
    rust_after.expect("the signed document emits"),
    "writing the suggested signatures down should not change the generated Rust:\n{edited}"
  );
  if let Some(checked) = checked {
    let outcome = checked.expect("rustc should run");
    assert!(
      !outcome.failed,
      "rustc should accept the signed document: {:?}\n{edited}",
      outcome.diagnostics
    );
  } else {
    eprintln!(
      "the_written_signatures_build_to_the_same_rust: no rustc, so rustc's half was skipped"
    );
  }
}

/// #220, after the owner's ruling of 2026-12-09 (#321, proposal 13): a binding
/// written with no ascription shows the type Lattice inferred for it, so the
/// type the surface lets a reader leave out is still on the screen.
const LOCALS: &str = "crates/voltaic-lsp/tests/inferred/locals.vlt.md";

/// The hints [`LOCALS`] should get, one `name : type` per line, in order.
const LOCAL_HINTS: &str = "crates/voltaic-lsp/tests/inferred/locals.hints";

/// Every unascribed binding whose type is solved shows it after its name, and
/// an ascribed one (`kept : u64 = …`) shows nothing: its type is on the page.
/// The fixture's definitions are all signed, so every hint here is a local's.
#[test]
fn inlay_hints_show_the_inferred_type_of_each_unascribed_binding() {
  let session = Session::start();
  let source = fixture(LOCALS);
  session.open(&page(), &source);

  let mut hints = hints_of(&session, 1, &page(), &source);
  hints.sort_by_key(|hint| (hint.position.line, hint.position.character));
  let shown: Vec<String> = hints
    .iter()
    .map(|hint| {
      let lsp_types::InlayHintLabel::String(label) = &hint.label else {
        panic!("a hint is one string");
      };
      assert_eq!(hint.kind, Some(lsp_types::InlayHintKind::TYPE));
      format!("{} {label}", name_before(&source, hint.position))
    })
    .collect();
  let expected: Vec<String> = fixture(LOCAL_HINTS).lines().map(str::to_string).collect();
  assert_eq!(
    shown, expected,
    "one hint per unascribed binding, none for `kept`"
  );
}

const LITERATE_SAMPLE: &str = "crates/voltaic-lsp/tests/literate/sample.vlt.md";
const LITERATE_BROKEN: &str = "crates/voltaic-lsp/tests/literate/broken.vlt.md";

fn literate_uri(name: &str) -> Uri {
  Uri::from_str(&format!("file:///{name}.vlt.md")).expect("a literal URI should parse")
}

/// #489: a `.vlt.md` document is translated line for line, so a diagnostic
/// lands on the Markdown line of the code that caused it and nothing is
/// published for the prose around it.
#[test]
fn a_literate_document_publishes_diagnostics_at_markdown_positions() {
  let session = Session::start();
  let source = fixture(LITERATE_BROKEN);
  let at = literate_uri("broken");
  session.open(&at, &source);
  let published = session.diagnostics();

  assert!(
    !published.diagnostics.is_empty(),
    "the broken code block should publish something"
  );
  let first_code = source
    .lines()
    .position(|l| l.starts_with("```voltaic"))
    .expect("the fixture has a fence") as u32
    + 1;
  let last_code = source
    .lines()
    .position(|l| l == "```")
    .expect("the fixture closes its fence") as u32;
  for diagnostic in &published.diagnostics {
    let line = diagnostic.range.start.line;
    assert!(
      (first_code..=last_code).contains(&line),
      "a diagnostic at line {line} is outside the code block {first_code}..={last_code}: {published:?}"
    );
  }

  let clean = Session::start();
  clean.open(&literate_uri("sample"), &fixture(LITERATE_SAMPLE));
  assert!(
    clean.diagnostics().diagnostics.is_empty(),
    "prose and a rust fence publish nothing"
  );
}

/// #489: hover and inlay hints work inside the code blocks, at Markdown
/// positions, and the document is neither formatted nor coloured as Voltaic.
#[test]
fn a_literate_document_hovers_and_hints_inside_its_code_blocks() {
  let session = Session::start();
  let source = fixture(LITERATE_SAMPLE);
  let at = literate_uri("sample");
  session.open(&at, &source);

  let cursor = position_of(&source, "scaled n = n * 2");
  let value = session.request(
    1,
    HoverRequest::METHOD,
    &HoverParams {
      text_document_position_params: TextDocumentPositionParams {
        text_document: TextDocumentIdentifier { uri: at.clone() },
        position: cursor,
      },
      work_done_progress_params: WorkDoneProgressParams::default(),
    },
  );
  let answer: Option<Hover> = serde_json::from_value(value).expect("a hover response");
  let hover = answer.expect("a cursor inside a code block should hover");
  let HoverContents::Markup(markup) = hover.contents else {
    panic!("the server replies with markup");
  };
  assert!(markup.value.contains("fn scaled"), "got {:?}", markup.value);

  let hints = hints_of(&session, 2, &at, &source);
  let mut named: Vec<String> = hints
    .iter()
    .map(|hint| name_before(&source, hint.position))
    .collect();
  named.sort();
  assert_eq!(
    named,
    ["loose"],
    "one hint, for the one unsigned definition"
  );
  let code_line = source
    .lines()
    .position(|l| l == "loose p = scaled p")
    .expect("the fixture has the line") as u32;
  assert_eq!(hints[0].position.line, code_line);

  let formatted = session.request(
    3,
    Formatting::METHOD,
    &DocumentFormattingParams {
      text_document: TextDocumentIdentifier { uri: at.clone() },
      options: FormattingOptions::default(),
      work_done_progress_params: WorkDoneProgressParams::default(),
    },
  );
  assert!(
    formatted.is_null(),
    "a Markdown document is never rewritten as Voltaic, got {formatted}"
  );
}

/// A local `@lazy` binding, Industrial/voltaic#137.
const LAZY_LOCALS: &str = "crates/voltaic-lsp/tests/inferred/lazy_locals.vlt.md";

/// The hints [`LAZY_LOCALS`] should get, one `name : type` per line, in order.
const LAZY_LOCAL_HINTS: &str = "crates/voltaic-lsp/tests/inferred/lazy_locals.hints";

/// A `@lazy` local's hint is `@lazy T`: Lattice and the reader see `T`, and the
/// marker keeps visible that the value is computed on its first use (#137,
/// doc 116 §3). A plain binding beside it is unchanged.
#[test]
fn inlay_hints_mark_a_lazy_binding() {
  let session = Session::start();
  let source = fixture(LAZY_LOCALS);
  session.open(&page(), &source);

  let mut hints = hints_of(&session, 1, &page(), &source);
  hints.sort_by_key(|hint| (hint.position.line, hint.position.character));
  let shown: Vec<String> = hints
    .iter()
    .map(|hint| {
      let lsp_types::InlayHintLabel::String(label) = &hint.label else {
        panic!("a hint is one string");
      };
      format!("{} {label}", name_before(&source, hint.position))
    })
    .collect();
  let expected: Vec<String> = fixture(LAZY_LOCAL_HINTS)
    .lines()
    .map(str::to_string)
    .collect();
  assert_eq!(shown, expected, "the lazy binding's hint carries `@lazy`");
}

/// Industrial/voltaic#53, doc 126 §4: the fill is a standard code action, so
/// an editor needs nothing but the request every LSP client already sends.
/// This drives it the way one does: open the document, ask for the actions at
/// the hole, apply the first one's edit, and the hole is gone.
#[test]
fn the_code_action_fills_a_hole_over_the_wire() {
  let source = fixture("crates/voltaic-lsp/tests/holes/function.vlt.md");
  let session = Session::start();
  session.open(&page(), &source);
  let _ = session.diagnostics();

  let at = position_of(&source, "?cost");
  let actions = actions_at(&session, 2, at);
  let titles: Vec<String> = actions
    .iter()
    .map(|action| match action {
      lsp_types::CodeActionOrCommand::CodeAction(action) => action.title.clone(),
      lsp_types::CodeActionOrCommand::Command(command) => command.title.clone(),
    })
    .collect();
  assert_eq!(
    titles.first().map(String::as_str),
    Some("Fill `?cost` with `(price order)`"),
    "got {titles:?}"
  );

  let filled = applied(&source, &actions[0]);
  assert!(
    filled.contains("doubled order quick = 2 * (price order)\n"),
    "the edit replaces the hole and nothing else:\n{filled}"
  );
  assert!(
    voltaic_lsp::holes_in(&filled).is_empty(),
    "no hole is left:\n{filled}"
  );
}

#[path = "session/dotted.rs"]
mod dotted;

#[path = "session/parallel.rs"]
mod parallel;
