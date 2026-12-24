//! #512: go-to-definition and hover on each segment of a dotted path, over the
//! wire. A child of `session.rs`, whose `Session` and helpers it uses, kept apart
//! for `line_cap.rs`.

use super::*;

/// #512's fixture: a module chain declared in the file and a `std` path.
const DOTTED: &str = "crates/voltaic-lsp/tests/navigate/dotted.vlt.md";

/// The position of `segment` inside the first occurrence of `chain`.
fn segment_of(source: &str, chain: &str, segment: &str) -> Position {
  let at = position_of(source, chain);
  let inside = chain.find(segment).expect("the segment is in the chain");
  Position {
    line: at.line,
    character: at.character + u32::try_from(inside).unwrap_or(0),
  }
}

fn definition_at(session: &Session, id: i32, at: Position) -> Option<GotoDefinitionResponse> {
  let value = session.request(
    id,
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
  serde_json::from_value(value).expect("a definition response")
}

fn hover_at(session: &Session, id: i32, at: Position) -> Option<String> {
  let value = session.request(
    id,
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
  answer.map(|hover| match hover.contents {
    HoverContents::Markup(markup) => markup.value,
    _ => panic!("the server replies with markup"),
  })
}

/// #512 (doc 141 §1.8): go-to-definition on each segment of `inner.deeper.deep`
/// lands on what that segment names, and a segment of `std.fs.read_to_string`,
/// which this file does not declare, answers nothing.
#[test]
fn definition_follows_each_segment_of_a_dotted_path() {
  let session = Session::start();
  let source = code(DOTTED);
  session.open(&uri(), &source);
  let chain = "inner.deeper.deep}";
  for (id, (segment, declared)) in [
    ("inner", "module inner"),
    ("deeper", "pub module deeper"),
    ("deep}", "pub deep : u32"),
  ]
  .into_iter()
  .enumerate()
  {
    let at = segment_of(&source, chain, segment);
    let answer = definition_at(&session, i32::try_from(id).unwrap_or(0) + 1, at);
    let Some(GotoDefinitionResponse::Scalar(location)) = answer else {
      panic!("`{segment}` is declared in this file");
    };
    assert_eq!(
      location.range.start.line,
      position_of(&source, declared).line,
      "`{segment}` should land on `{declared}`"
    );
  }
  let at = segment_of(&source, "std.fs.read_to_string path", "read_to_string");
  assert!(
    definition_at(&session, 9, at).is_none(),
    "`std` is not this file's"
  );
}

/// Hover on a segment names what it reaches: an item of this file by keyword and
/// path, or a path through `std` with its Rust spelling.
#[test]
fn hover_describes_each_segment_of_a_dotted_path() {
  let session = Session::start();
  let source = code(DOTTED);
  session.open(&uri(), &source);
  let deep = hover_at(
    &session,
    1,
    segment_of(&source, "inner.deeper.deep}", "deep}"),
  )
  .expect("`deep` is declared here");
  assert!(deep.contains("fn inner.deeper.deep"), "{deep:?}");
  let deeper = hover_at(
    &session,
    2,
    segment_of(&source, "inner.deeper.deep}", "deeper"),
  )
  .expect("`deeper` is declared here");
  assert!(deeper.contains("module inner.deeper"), "{deeper:?}");
  let fs = hover_at(
    &session,
    3,
    segment_of(&source, "std.fs.read_to_string path", "fs"),
  )
  .expect("a `std` path hovers");
  assert!(
    fs.contains("path std.fs") && fs.contains("`std::fs`"),
    "{fs:?}"
  );
  let read = hover_at(
    &session,
    4,
    segment_of(&source, "std.fs.read_to_string path", "read_to_string"),
  )
  .expect("a `std` path hovers");
  assert!(read.contains("`std::fs::read_to_string`"), "{read:?}");
}
