//! #41: completion, find-references and rename, driven over the protocol.
//!
//! The owner's rulings of 2026-12-06 and 2026-12-12 are the contract.
//! Completion offers the locals and top-level names in scope, the fields of a
//! workspace `data`, its methods, the members of the classes it is an instance
//! of, and #316's table of `std` methods for any other receiver, marked
//! incomplete. References and rename follow Lattice's binders through
//! `voltaic_lattice::Query`, so a shadowing binder keeps its own uses. Rename
//! refuses a keyword, a generated `__vlt_` name, something that is not a name,
//! and a name already in scope.
//!
//! Every document is `tests/navigate/shapes.vlt`; positions are found by
//! searching it, never written as numbers.

use lsp_server::{Connection, Message, Notification, Request, RequestId, Response};
use lsp_types::notification::{DidOpenTextDocument, Exit, Notification as NotificationTrait};
use lsp_types::request::{Completion, References, Rename, Request as RequestTrait, Shutdown};
use lsp_types::{
  CompletionItemKind, CompletionParams, CompletionResponse, DidOpenTextDocumentParams, Location,
  PartialResultParams, Position, ReferenceContext, ReferenceParams, RenameParams,
  TextDocumentIdentifier, TextDocumentItem, TextDocumentPositionParams, Uri,
  WorkDoneProgressParams, WorkspaceEdit,
};
use std::cell::Cell;
use std::path::Path;
use std::str::FromStr;

struct Session {
  editor: Connection,
  server: Option<std::thread::JoinHandle<Result<(), String>>>,
  next: Cell<i32>,
  source: String,
}

impl Session {
  fn open(name: &str) -> Self {
    let params = serde_json::json!({
      "initializationOptions": { "inlineEvaluation": { "enabled": false } },
    });
    let (server_side, editor) = Connection::memory();
    let server = std::thread::spawn(move || voltaic_lsp::serve_with(&server_side, &params));
    let path = Path::new(env!("CARGO_MANIFEST_DIR"))
      .join("tests/navigate")
      .join(name);
    let source = std::fs::read_to_string(&path)
      .unwrap_or_else(|e| panic!("should read {}: {e}", path.display()));
    let session = Self {
      editor,
      server: Some(server),
      next: Cell::new(1),
      source,
    };
    session
      .editor
      .sender
      .send(Message::Notification(Notification {
        method: DidOpenTextDocument::METHOD.to_string(),
        params: serde_json::to_value(DidOpenTextDocumentParams {
          text_document: TextDocumentItem {
            uri: uri(),
            language_id: "voltaic".to_string(),
            version: 1,
            text: session.source.clone(),
          },
        })
        .expect("params serialise"),
      }))
      .expect("the server should be listening");
    session
  }

  fn ask<P: serde::Serialize>(
    &self,
    method: &str,
    params: &P,
  ) -> Result<serde_json::Value, String> {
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
      match self.editor.receiver.recv().expect("a reply should arrive") {
        Message::Response(Response {
          response_result, ..
        }) => return response_result.map_err(|e| e.message),
        _ => continue,
      }
    }
  }

  /// The position just after the `nth` occurrence of `needle`.
  fn after(&self, needle: &str, nth: usize) -> Position {
    let at = self
      .source
      .match_indices(needle)
      .nth(nth)
      .unwrap_or_else(|| panic!("`{needle}` occurs fewer than {} times", nth + 1))
      .0
      + needle.len();
    let before = &self.source[..at];
    let line = before.matches('\n').count();
    let column = at - before.rfind('\n').map_or(0, |n| n + 1);
    Position {
      line: u32::try_from(line).expect("a small file"),
      character: u32::try_from(column).expect("a short line"),
    }
  }

  fn here(&self, at: Position) -> TextDocumentPositionParams {
    TextDocumentPositionParams {
      text_document: TextDocumentIdentifier { uri: uri() },
      position: at,
    }
  }

  fn complete(&self, at: Position) -> (bool, Vec<(String, Option<CompletionItemKind>)>) {
    let answer = self
      .ask(
        Completion::METHOD,
        &CompletionParams {
          text_document_position: self.here(at),
          work_done_progress_params: WorkDoneProgressParams::default(),
          partial_result_params: PartialResultParams::default(),
          context: None,
        },
      )
      .expect("completion answers");
    match serde_json::from_value::<CompletionResponse>(answer).expect("a completion response") {
      CompletionResponse::List(list) => (
        list.is_incomplete,
        list.items.into_iter().map(|i| (i.label, i.kind)).collect(),
      ),
      CompletionResponse::Array(items) => (
        false,
        items.into_iter().map(|i| (i.label, i.kind)).collect(),
      ),
    }
  }

  fn references(&self, at: Position, declaration: bool) -> Vec<String> {
    let answer = self
      .ask(
        References::METHOD,
        &ReferenceParams {
          text_document_position: self.here(at),
          work_done_progress_params: WorkDoneProgressParams::default(),
          partial_result_params: PartialResultParams::default(),
          context: ReferenceContext {
            include_declaration: declaration,
          },
        },
      )
      .expect("references answer");
    let found: Vec<Location> = serde_json::from_value(answer).expect("locations");
    found.iter().map(|l| self.line_of(l.range.start)).collect()
  }

  fn rename(&self, at: Position, to: &str) -> Result<Vec<String>, String> {
    let answer = self.ask(
      Rename::METHOD,
      &RenameParams {
        text_document_position: self.here(at),
        new_name: to.to_string(),
        work_done_progress_params: WorkDoneProgressParams::default(),
      },
    )?;
    let edit: WorkspaceEdit = serde_json::from_value(answer).expect("a workspace edit");
    let edits = edit
      .changes
      .expect("changes")
      .remove(&uri())
      .expect("edits to this document");
    Ok(edits.iter().map(|e| self.line_of(e.range.start)).collect())
  }

  /// The text of the line a position is on, trimmed: what a reviewer reads.
  fn line_of(&self, at: Position) -> String {
    self
      .source
      .lines()
      .nth(at.line as usize)
      .expect("a line")
      .trim()
      .to_string()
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
  Uri::from_str("file:///navigate-probe.vlt.md").expect("a literal URI should parse")
}

fn labels(items: &[(String, Option<CompletionItemKind>)]) -> Vec<&str> {
  items.iter().map(|(l, _)| l.as_str()).collect()
}

#[test]
fn completion_after_a_workspace_receiver_offers_its_fields_methods_and_class_members() {
  let session = Session::open("shapes.vlt.md");
  let (incomplete, items) = session.complete(session.after("doubled = sq.", 0));
  let offered = labels(&items);
  assert!(
    !incomplete,
    "a workspace type's members are all known: {offered:?}"
  );
  for wanted in ["side", "perimeter", "area", "describe"] {
    assert!(
      offered.contains(&wanted),
      "`{wanted}` should be offered: {offered:?}"
    );
  }
  assert!(
    items.contains(&("side".to_string(), Some(CompletionItemKind::FIELD))),
    "`side` is a field: {items:?}"
  );
  assert!(
    !offered.contains(&"len"),
    "no std method on a workspace type: {offered:?}"
  );
}

#[test]
fn completion_after_a_std_receiver_offers_the_partial_std_table() {
  let session = Session::open("shapes.vlt.md");
  let (incomplete, items) = session.complete(session.after("counted xs = xs.", 0));
  let offered = labels(&items);
  assert!(incomplete, "the std table is partial, and says so");
  assert!(offered.contains(&"len"), "{offered:?}");
  assert!(!offered.contains(&"side"), "{offered:?}");
}

#[test]
fn completion_of_a_name_offers_what_is_in_scope() {
  let session = Session::open("shapes.vlt.md");
  let (_, items) = session.complete(session.after("  doubled + ", 0));
  let offered = labels(&items);
  for wanted in ["doubled", "sq", "total", "counted", "main", "Square"] {
    assert!(
      offered.contains(&wanted),
      "`{wanted}` is in scope: {offered:?}"
    );
  }
  assert!(
    !offered.contains(&"xs"),
    "another function's parameter is not: {offered:?}"
  );
}

#[test]
fn references_follow_the_binder() {
  let session = Session::open("shapes.vlt.md");
  let at = session.after("  doubled + ", 0);
  let at = Position {
    character: at.character - 4,
    ..at
  };
  assert_eq!(
    session.references(at, true),
    ["doubled = sq.side * 2.0", "doubled + sq.area ()"]
  );
  assert_eq!(session.references(at, false), ["doubled + sq.area ()"]);
}

#[test]
fn rename_of_a_definition_edits_its_signature_equations_and_calls() {
  let session = Session::open("shapes.vlt.md");
  let edited = session
    .rename(session.after("= total", 0), "sum_of")
    .expect("a rename");
  assert_eq!(
    edited,
    [
      "total : Square -> f64",
      "total sq =",
      "scaled sq = total sq * 2.0",
      "area = total (Square { side = 2.0 })",
    ]
  );
}

/// #567: Lattice records a use inside a string interpolation and a macro
/// argument, so rename reaches it and edits it with the others.
#[test]
fn rename_edits_a_use_inside_an_interpolation() {
  let session = Session::open("shapes.vlt.md");
  let edited = session
    .rename(session.after("counted", 0), "tallied")
    .expect("an interpolated use is followed");
  assert_eq!(
    edited,
    [
      "counted : Vec u64 -> usize",
      "counted xs = xs.len ()",
      "println! \\-> \"{area} {(scaled (Square { side = 1.0 }))} {(counted (vec! \\-> 1))}\"",
    ]
  );
  let found = session.references(session.after("counted", 0), false);
  assert_eq!(found.len(), 1, "the interpolated call: {found:?}");
}

/// A verbatim macro body is text Lattice does not parse, so a name used inside
/// one has a use no edit would reach. Rename refuses rather than half-renames.
#[test]
fn rename_refuses_a_name_used_where_lattice_cannot_follow_it() {
  let session = Session::open("shapes.vlt.md");
  let refused = session
    .rename(session.after("paired n", 0), "m")
    .expect_err("a use in a verbatim macro body");
  assert!(refused.contains("does not follow"), "{refused}");
}

#[test]
fn rename_refuses_keywords_generated_names_non_names_and_collisions() {
  let session = Session::open("shapes.vlt.md");
  let at = session.after("= total", 0);
  for (to, why) in [
    ("data", "is a keyword"),
    ("class", "is a keyword"),
    ("__vlt_total", "generated"),
    ("9lives", "not a name"),
    ("a b", "not a name"),
    ("counted", "already in scope"),
  ] {
    let refused = session.rename(at, to).expect_err(to);
    assert!(refused.contains(why), "renaming to `{to}`: {refused}");
  }
}
/// Industrial/voltaic#646: hover on a local, a parameter or an argument shows
/// that name's type and the range of the name, the type the inlay hints show,
/// and not the enclosing function.
fn hover_at(session: &Session, at: Position) -> lsp_types::Hover {
  let answer = session
    .ask(
      lsp_types::request::HoverRequest::METHOD,
      &lsp_types::HoverParams {
        text_document_position_params: session.here(at),
        work_done_progress_params: WorkDoneProgressParams::default(),
      },
    )
    .expect("hover answers");
  serde_json::from_value::<Option<lsp_types::Hover>>(answer)
    .expect("a hover response")
    .expect("the name should hover")
}

fn hover_text(hover: &lsp_types::Hover) -> String {
  let lsp_types::HoverContents::Markup(markup) = &hover.contents else {
    panic!("the server replies with markup");
  };
  markup.value.clone()
}

#[test]
fn hover_on_a_local_shows_its_type_and_range() {
  let session = Session::open("locals.vlt.md");
  let at = session.after("sum", 0);
  let hover = hover_at(&session, at);
  let text = hover_text(&hover);
  assert!(text.contains("sum : u64"), "a local's type, got {text:?}");
  assert!(
    !text.contains("total : u64"),
    "not the enclosing function, got {text:?}"
  );
  let range = hover.range.expect("the range of the name");
  assert_eq!(range.end, at);
  assert_eq!(range.start.character + 3, at.character);
}

#[test]
fn hover_on_a_parameter_shows_its_type() {
  let session = Session::open("locals.vlt.md");
  let text = hover_text(&hover_at(&session, session.after("total a", 0)));
  assert!(text.contains("a : u64"), "a parameter's type, got {text:?}");
}

#[test]
fn hover_on_an_argument_shows_the_type_of_the_name() {
  let session = Session::open("locals.vlt.md");
  let text = hover_text(&hover_at(&session, session.after("sum", 1)));
  assert!(text.contains("sum : u64"), "a use's type, got {text:?}");
}

/// #534, doc 143 §4.4: `voltaic refactor rename` edits through
/// `voltaic_lsp::renaming_at`, so on every rename the server accepts the two
/// must make the same edit.
#[test]
fn the_command_line_rename_makes_the_servers_edit() {
  let session = Session::open("shapes.vlt.md");
  let text = voltaic_lexer::translate(&session.source);
  for (needle, to) in [("= total", "sum_of"), ("counted", "tallied")] {
    let at = session.after(needle, 0);
    let served = session.rename(at, to).expect("the server renames");
    let start: usize = text
      .split_inclusive('\n')
      .take(at.line as usize)
      .map(str::len)
      .sum();
    let offset = start + at.character as usize;
    let renaming = voltaic_lsp::renaming_at(&text, Path::new("/navigate-probe.vlt.md"), offset, to)
      .expect("the command line renames");
    let made: Vec<String> = renaming
      .spans
      .iter()
      .map(|s| {
        let line = text[..s.0].matches('\n').count();
        text.lines().nth(line).expect("a line").trim().to_string()
      })
      .collect();
    assert_eq!(made, served, "{needle} -> {to}");
  }
}
