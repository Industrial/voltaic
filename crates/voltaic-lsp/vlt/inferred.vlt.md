# Inferred signatures and types

A definition written without a signature, and a local bound without a type, still have
the type Lattice infers. This module shows those types as inlay hints and offers a code
action that writes an inferred signature above its definition
([doc 98 §10.11](<../../../docs/98 - 100 - The Signature Sidecar.md#1011-leaf-7-inlay-hints-and-the-write-signature-action-industrialvoltaic220>)).

```voltaic
import lsp_types::{CodeAction, CodeActionKind, CodeActionOrCommand, InlayHint, InlayHintKind, InlayHintLabel, Range, TextEdit, Uri, WorkspaceEdit}
import voltaic_ast::Span

import crate::serve::{offset_of, position_of}
```

An `Unsigned` is a definition with no written signature: its name, the judgement shown
in its hint, the signature that can be written for it when there is one, and the spans
of the whole item and of its name.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Unsigned
  pub(crate) name      String
  pub(crate) judgement String
  pub(crate) signature (Option String)
  pub(crate) item      Span
  pub(crate) named     Span
```

`unsigned` lists the unsigned definitions of a document.

```voltaic
pub(crate) unsigned : &str -> Vec Unsigned
unsigned source = (analyse source).0
```

`analyse` parses and settles the document and queries it once for both lists: the
unsigned definitions, and every local whose type has no holes left, with its type and
an `@lazy ` prefix when the binding is lazy.

```voltaic
pub(crate) analyse : &str -> (Vec Unsigned, Vec (Span, String))
analyse source =
  Ok parsed = voltaic_parser::parse_source source else return (Vec::new (), Vec::new ())
  mut program = parsed
  voltaic_driver::settle_members $ &mut program
  query      = voltaic_lattice::Query::of $ &program
  lazy       = (voltaic_driver::laziness $ &program).locals
  mut locals = Vec::new ()
  mut it0 = query.lets ().into_iter ()
  loop
    Some local = it0.next () else break
    marker =
      | lazy.iter ().any (\at -> at.0 == local.0.0) = "@lazy "
      | _                                           = ""
    | local.1.holes ().is_empty () = locals.push (local.0, format! \-> "{marker}{local.1}")
  mut listed = Vec::new ()
  mut it = query.report.definitions.iter ()
  loop
    Some definition = it.next () else break
    | definition.written.is_some () =
      continue

    | declaration (&program) definition.span is Some named = listed.push (Unsigned {
      name = definition.name.clone (),
      judgement = voltaic_lattice::judgement_of definition (&query.outcome),
      signature = voltaic_lattice::signature_of definition (&query.outcome),
      item = definition.span,
      named,
    })
  (listed, locals)
```

`declaration` finds the name of the function, or instance method, whose item starts at
a span.

```voltaic
pub(crate) declaration : &Program -> Span -> Option Span
declaration program at =
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn decl        =
      | decl.span == at =
        return Some decl.name.span
    | item is Item::Instance block =
      mut it1 = block.members.iter ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method decl && decl.span == at =
          return Some decl.name.span
    | _                            = ()
  None
```

`indentation` is the whitespace at the start of the line holding an offset, so a
written signature lines up with its definition.

```voltaic
pub(crate) indentation : &str -> usize -> String
indentation source at =
  before     = (source.get (0..at)).unwrap_or ""
  line_start = (before.rfind '\n').map_or 0 (+ 1)
  (((before.get (line_start..before.len ())).unwrap_or "").chars ().take_while (\c -> c.is_whitespace ())).collect ()
```

`hints` turns both lists into type hints, placed after each name that falls inside the
requested range.

```voltaic
pub(crate) hints : &str -> Range -> Vec InlayHint
hints source within =
  low = offset_of source within.start
  high = offset_of source within.end
  (definitions, locals) = analyse source
  mut labelled = Vec::new ()
  mut it = definitions.into_iter ()
  loop
    Some one = it.next () else break
    labelled.push (one.named.1, one.judgement)
  mut it1 = locals.into_iter ()
  loop
    Some local = it1.next () else break
    labelled.push (local.0.1, local.1)
  mut found = Vec::new ()
  mut it2 = labelled.into_iter ()
  loop
    Some hint = it2.next () else break
    at = hint.0
    | at < low || at > high =
      continue
    found.push (InlayHint {
      position = position_of source at,
      label = InlayHintLabel::String $ format! \-> ": {hint.1}",
      kind = Some InlayHintKind::TYPE,
      text_edits = None,
      tooltip = None,
      padding_left = Some true,
      padding_right = None,
      r#data = None,
    })
  found
```

`actions` offers, for each unsigned definition in range that has a writable signature,
an edit that inserts `name : signature` on its own line above the definition.

```voltaic
@allow(clippy::mutable_key_type, reason = "WorkspaceEdit's changes are keyed by Uri, the type lsp-types itself uses for that map")
pub(crate) actions : &str -> &Uri -> Range -> Vec CodeActionOrCommand
actions source uri within =
  low       = offset_of source within.start
  high      = offset_of source within.end
  mut found = Vec::new ()
  mut it = (unsigned source).into_iter ()
  loop
    Some one = it.next () else break
    | high < one.item.0 || low > one.item.1 =
      continue

    | &one.signature is Some written =
      at     = position_of source one.named.0
      indent = indentation source one.named.0
      edit = TextEdit {
        range = Range {
          start = at,
          end = at,
        },
        new_text = format! \-> "{one.name} : {written}\n{indent}",
      }
      edits       = vec! \-> edit
      mut changes = HashMap::new ()
      changes.insert (uri.clone ()) edits
      found.push (CodeActionOrCommand::CodeAction (CodeAction {
        title = format! \-> "Write the inferred signature of `{one.name}`",
        kind = Some CodeActionKind::REFACTOR_REWRITE,
        diagnostics = None,
        edit = Some (WorkspaceEdit {
          changes = Some changes,
          document_changes = None,
          change_annotations = None,
        }),
        command = None,
        is_preferred = None,
        disabled = None,
        r#data = None,
      }))
  found
```
