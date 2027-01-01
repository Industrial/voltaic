# Serving requests

`serve` is the server's loop. It keeps the open documents, starts the two background
workers, [`checks`](checks.vlt.md) for the rustc pass and
[`evaluations`](evaluations.vlt.md) for inline evaluation, and answers each message in
turn until the client asks it to shut down. The request handlers for the simpler
features live here too: symbols, formatting, semantic tokens, hover, go-to-definition
and folding; the others are in their own modules and are dispatched from `answer`. How
the protocol features were chosen is [doc 35](<../../../docs/35 - 40 - LSP.md>).

```voltaic
import std.str.FromStr

import lsp_server.{Connection, ExtractError, Message, Notification, Request, RequestId, Response}
import lsp_types.notification.Notification as NotificationTrait
import lsp_types.notification.{DidChangeTextDocument, DidCloseTextDocument, DidOpenTextDocument, DidSaveTextDocument, PublishDiagnostics}
import lsp_types.request.Request as RequestTrait
import lsp_types.request.{CodeActionRequest, CodeLensRequest, Completion, DocumentSymbolRequest, ExecuteCommand, FoldingRangeRequest, Formatting, GotoDefinition, HoverRequest, InlayHintRequest, References, Rename, SemanticTokensFullRequest}
import lsp_types.{CodeActionParams, CodeLensParams, CompletionParams, Diagnostic, DiagnosticSeverity, DidSaveTextDocumentParams, DocumentFormattingParams, DocumentSymbol, DocumentSymbolParams, DocumentSymbolResponse, ExecuteCommandParams, FoldingRange, FoldingRangeKind, FoldingRangeParams, GotoDefinitionParams, GotoDefinitionResponse, Hover, HoverContents, HoverParams, InlayHintParams, Location, MarkupContent, MarkupKind, NumberOrString, Position, PublishDiagnosticsParams, Range, ReferenceParams, RenameParams, SemanticToken, SemanticTokens, SemanticTokensParams, SemanticTokensResult, SymbolKind, TextEdit, Uri}
import serde.Serialize
import serde.de.DeserializeOwned

import crate.checks.{Checks, checked}
import crate.evaluations.{COMMAND, Evaluations, Settings}
import crate.serve.position_of as to_position
import crate.serve.range_of as to_range
```

`serve` runs with no client options, and `serve_with` reads them from the
`initialize` parameters. A request is answered by `answer`, except `shutdown`, which
ends the loop. A notification first updates the documents: a save goes to inline
evaluation, an open or a change republishes the provisional diagnostics, and every
notification is passed to the rustc pass. An `exit` before `shutdown` is an error.
`handled` takes one message and says whether the loop ends there.

```voltaic
pub serve : &Connection -> Result () String
serve connection = serve_with connection $ &serde_json.Value.Null

pub serve_with : &Connection -> &serde_json.Value -> Result () String
serve_with connection params =
  documents   = Documents.new!
  evaluations = Evaluations.start connection.sender.clone! (Settings.read params)
  checks      = Checks.start connection.sender.clone! (Checks.debounce params)
  ended       = (&connection.receiver).into_iter!.find_map (message -> (handled message connection (&mut documents) (&mut evaluations) $ &checks).map_or_else (e -> Some $ Err e) (stop -> stop.then_some $ Ok ()))
  ended.unwrap_or $ Ok ()

handled : Message -> &Connection -> &mut Documents -> &mut Evaluations -> &Checks -> Result bool String
handled message connection documents evaluations checks =
  | message is Message.Request request           =
    stopping = (connection.handle_shutdown (&request)).map_err (e -> e.to_string!)
    | stopping = Ok true
    | _        =
      response = answer (&request) documents evaluations
      ((connection.sender.send (Message.Response response)).map_err (e -> e.to_string!)).map (_ -> false)
  | message is Message.Notification notification =
    | notification.method == "exit" = Err $ "exit without a prior shutdown".to_string!
    | _                             =
      saved (&notification) documents evaluations
      | absorb (&notification) documents is Some uri = publish connection (&uri) documents
      | absorb (&notification) documents is None     = ()
      checked (&notification) documents checks connection
      Ok false
  | message is Message.Response _                = Ok false
```

`absorb` applies an open, a change or a close to the documents, and names the document
whose diagnostics should be republished.

```voltaic
pub(crate) absorb : &Notification -> &mut Documents -> Option Uri
absorb notification documents =
  method = notification.method.as_str!
  | method == DidOpenTextDocument.METHOD   =
    params : lsp_types.DidOpenTextDocumentParams = (serde_json.from_value $ notification.params.clone!).ok!
    uri = params.text_document.uri.clone!
    documents.set uri.clone! params.text_document.text
    Some uri
  | method == DidChangeTextDocument.METHOD =
    params : lsp_types.DidChangeTextDocumentParams = (serde_json.from_value $ notification.params.clone!).ok!
    last_change = params.content_changes.into_iter!.last!
    uri = params.text_document.uri.clone!
    documents.set uri.clone! last_change.text
    Some uri
  | method == DidCloseTextDocument.METHOD  =
    params : lsp_types.DidCloseTextDocumentParams = (serde_json.from_value $ notification.params.clone!).ok!
    documents.close (&params.text_document.uri)
    None
  | _                                      = None
```

`saved` stores the text a save carries and hands the document to inline evaluation.

```voltaic
pub(crate) saved : &Notification -> &mut Documents -> &mut Evaluations -> ()
saved notification documents evaluations =
  | notification.method != DidSaveTextDocument.METHOD = ()
  | _                                                 =
    got : Result DidSaveTextDocumentParams serde_json.Error = serde_json.from_value $ notification.params.clone!
    | got is Ok params =
      uri = params.text_document.uri.clone!
      | &params.text is Some text = documents.set uri.clone! text.clone!
      source = (documents.text (&uri)).unwrap_or_default!.to_string!
      evaluations.saved (&uri) (&source)
      ()
    | _                = ()
    ()
```

`commanded` runs the `voltaic.evaluate` command a code lens sends, with the document
and binding name it carries.

```voltaic
pub(crate) commanded : &ExecuteCommandParams -> &Documents -> &Evaluations -> Option serde_json.Value
commanded params documents evaluations =
  | params.command != COMMAND = None
  | _                         =
    written = (params.arguments.first!.and_then serde_json.Value.as_str)?
    | Uri.from_str written is Ok uri =
      name = ((params.arguments.get 1).and_then serde_json.Value.as_str)?
      evaluations.commanded (&uri) (documents.text (&uri)).unwrap_or_default! name
      None
    | _                              = None
```

`answer` dispatches a request on its method. A request whose parameters do not parse,
or whose method the server does not answer, gets a `null` result. Hover is annotated
with any evaluated value, inlay hints and code actions merge two sources each, and a
rename answers its own response, because a refused rename is an error.

```voltaic
pub(crate) answer : &Request -> &Documents -> &Evaluations -> Response
answer request documents evaluations =
  id     = request.id.clone!
  method = request.method.as_str!

  | method == DocumentSymbolRequest.METHOD     =
    got : Result DocumentSymbolParams (ExtractError Request) = cast request DocumentSymbolRequest.METHOD
    reply id got $ params -> symbols $ (documents.text (&params.text_document.uri)).unwrap_or_default!
  | method == Formatting.METHOD                =
    got : Result DocumentFormattingParams (ExtractError Request) = cast request Formatting.METHOD
    reply id got $ params -> formatting_of documents $ &params.text_document.uri
  | method == SemanticTokensFullRequest.METHOD =
    got : Result SemanticTokensParams (ExtractError Request) = cast request SemanticTokensFullRequest.METHOD
    reply id got $ params -> tokens_of documents $ &params.text_document.uri
  | method == HoverRequest.METHOD              =
    got : Result HoverParams (ExtractError Request) = cast request HoverRequest.METHOD
    reply id got (params ->
      uri  = &params.text_document_position_params.text_document.uri
      text = (documents.text uri).unwrap_or_default!
      at   = params.text_document_position_params.position
      evaluations.annotated (hover text at) text uri at)
  | method == GotoDefinition.METHOD            =
    got : Result GotoDefinitionParams (ExtractError Request) = cast request GotoDefinition.METHOD
    reply id got (params ->
      uri  = params.text_document_position_params.text_document.uri.clone!
      text = (documents.text (&uri)).unwrap_or_default!
      definition text (&uri) params.text_document_position_params.position)
  | method == FoldingRangeRequest.METHOD       =
    got : Result FoldingRangeParams (ExtractError Request) = cast request FoldingRangeRequest.METHOD
    reply id got (params ->
      text = (documents.text (&params.text_document.uri)).unwrap_or_default!
      folding text)
  | method == InlayHintRequest.METHOD          =
    got : Result InlayHintParams (ExtractError Request) = cast request InlayHintRequest.METHOD
    reply id got (params ->
      text      = (documents.text (&params.text_document.uri)).unwrap_or_default!
      mut found = crate.inferred.hints text params.range
      found.extend (crate.implicit.hints text (&params.text_document.uri) params.range)
      found.extend (evaluations.hints text (&params.text_document.uri) params.range)
      found)
  | method == CodeLensRequest.METHOD           =
    got : Result CodeLensParams (ExtractError Request) = cast request CodeLensRequest.METHOD
    reply id got (params ->
      text = (documents.text (&params.text_document.uri)).unwrap_or_default!
      evaluations.lenses text (&params.text_document.uri))
  | method == ExecuteCommand.METHOD            =
    got : Result ExecuteCommandParams (ExtractError Request) = cast request ExecuteCommand.METHOD
    reply id got $ params -> commanded (&params) documents evaluations
  | method == Completion.METHOD                =
    got : Result CompletionParams (ExtractError Request) = cast request Completion.METHOD
    reply id got (params ->
      uri  = params.text_document_position.text_document.uri.clone!
      text = (documents.text (&uri)).unwrap_or_default!
      crate.complete.completion text (&uri) params.text_document_position.position)
  | method == References.METHOD                =
    got : Result ReferenceParams (ExtractError Request) = cast request References.METHOD
    reply id got (params ->
      uri  = params.text_document_position.text_document.uri.clone!
      text = (documents.text (&uri)).unwrap_or_default!
      crate.rename.references text (&uri) params.text_document_position.position params.context.include_declaration)
  | method == Rename.METHOD                    =
    got : Result RenameParams (ExtractError Request) = cast request Rename.METHOD
    | got is Ok params =
      uri  = params.text_document_position.text_document.uri.clone!
      text = (documents.text (&uri)).unwrap_or_default!
      crate.rename.answered id (crate.rename.rename text (&uri) params.text_document_position.position (&params.new_name))
    | _                = reply id got $ _ -> serde_json.Value.Null
  | method == CodeActionRequest.METHOD         =
    got : Result CodeActionParams (ExtractError Request) = cast request CodeActionRequest.METHOD
    reply id got (params ->
      uri       = params.text_document.uri.clone!
      text      = (documents.text (&uri)).unwrap_or_default!
      mut found = crate.inferred.actions text (&uri) params.range
      found.extend (crate.fill.actions text (&uri) params.range)
      found.extend (crate.parallel.actions text (&uri) params.range)
      found)
  | _                                          = Response id: id response_result: (Ok serde_json.Value.Null)
```

`cast` reads a request's parameters as the type its method expects.

```voltaic
pub(crate) cast : DeserializeOwned p => &Request -> &str -> Result p (ExtractError Request)
cast request method =
  extracted = request.clone!.extract method
  extracted.map (pair -> pair.1)
```

`declared` names a top-level item with the keyword that declares it. Hover shows the
pair, and `definition` jumps to the item whose name is the word under the cursor, or,
on a segment of a dotted path, to the item [`dotted`](dotted.vlt.md) follows the path to.

```voltaic
pub(crate) declared : &Item -> Option (&'static str, String)
declared item =
  | item is Item.Fn decl                                                           = Some ("fn", decl.name.text.clone!)
  | item is Item.Data decl                                                         =
    keyword =
      | decl.is_newtype = "newtype"
      | decl.is_union   = "union"
      | _               = "data"
    Some (keyword, decl.name.text.clone!)
  | item is Item.Type decl                                                         = Some ("type", decl.name.text.clone!)
  | item is Item.Class decl                                                        = Some ("class", decl.name.text.clone!)
  | item is Item.Errors decl                                                       = Some ("errors", decl.name.text.clone!)
  | item is Item.Const decl                                                        = Some ("const", decl.name.text.clone!)
  | item is Item.Module decl                                                       = Some ("module", decl.name.text.clone!)
  | item is Item.Test decl                                                         = Some ("test", decl.description.clone!)
  | item is Item.PatternSynonym decl                                               = Some ("pattern", decl.name.text.clone!)
  | item is Item.OperatorDecl decl                                                 = Some ("infix", decl.spelling.text.clone!)
  | item is Item.UnitDecl decl                                                     = Some ("unit", decl.name.text.clone!)
  | item is Item.Import _ or Item.Instance _ or Item.InlineRust _ or Item.Extern _ = None

pub(crate) definition : &str -> &Uri -> Position -> Option GotoDefinitionResponse
definition source uri at =
  | voltaic_parser.parse_source source is Ok program =
    offset = offset_of source at
    | crate.dotted.dotted_definition (&program.items) source offset is Some named = Some $ GotoDefinitionResponse.Scalar (Location uri: uri.clone! range: (to_range source named))
    | _                                                                           =
      wanted = word_at source offset
      (program.items.iter!.find (item -> (declared item).is_some_and (pair -> pair.1 == wanted))).map (item -> GotoDefinitionResponse.Scalar (Location uri: uri.clone! range: (to_range source item.span!)))
  | _                                                = None
```

`word_at` is the identifier at or just before an offset, with the lexer's idea of an
identifier, and never a number.

```voltaic
pub(crate) word_at : &str -> usize -> Option String
word_at source offset =
  chars : Vec (usize, char) = source.char_indices!.collect!
  is_word : fn (char -> bool) = ch -> ch.is_ascii_alphanumeric! or ch == '_'
  index = chars.len!
  it = chars.iter!.enumerate!
  loop
    Some pair = it.next! else break
    entry = pair.1
    | entry.0 >= offset =
      index = pair.0
      break
  | index >= chars.len! or not is_word chars[index].1 =
    index = index.checked_sub 1

  | index >= chars.len! or not is_word chars[index].1 = None
  | _                                                 =
    lo = index
    loop
      | not (lo > 0 and is_word chars[lo - 1].1) =
        break
      lo -= 1
    hi = index
    loop
      | not (hi + 1 < chars.len! and is_word chars[hi + 1].1) =
        break
      hi += 1
    | chars[lo].1.is_ascii_digit! = None
    | _                           =
      start = chars[lo].0
      end   = chars[hi].0 + chars[hi].1.len_utf8!
      (source.get (start..end)).map (text -> text.to_string!)

test "the word boundary matches the lexer"
  source = "a_b1 + c"
  assert_eq (word_at source 2) (Some $ "a_b1".to_string!)
  @voltaic::allow unwrap
  toks = (voltaic_lexer.lex source).expect "the probe should lex"
  first = &toks[0]
  assert_eq first.span (0, 4) "`a_b1` should be one Ident token"
  assert_eq (word_at source 5) None

test "a cursor just past a word still reads it"
  assert_eq (word_at "merge a" 5) (Some $ "merge".to_string!)

test "a number is not an identifier"
  assert_eq (word_at "x = 42" 5) None

test "a path reads its last segment"
  assert_eq (word_at "BTreeSet::union" 12) (Some $ "union".to_string!)
```

`diagnostics` is the provisional pass over a document, with the `par` hints of
[`parallel`](parallel.vlt.md) after it. `labelled` turns a compiler
diagnostic into a protocol one, with its notes and help appended to the message, an
error or a warning by its severity, its code, and the given source label.

```voltaic
pub(crate) diagnostics : &Uri -> &str -> Vec Diagnostic
diagnostics uri source =
  pass = voltaic_driver.provisional (&path_of uri) source
  found : Vec Diagnostic = (pass.diagnostics.iter!.map (d -> labelled d source $ crate.checks.source_of d)).collect!
  found.extend (crate.parallel.hints uri source)
  found

pub(crate) labelled : &voltaic_diag.Diagnostic -> &str -> &str -> Diagnostic
labelled diagnostic source label =
  mut message = diagnostic.message.clone!
  it = diagnostic.notes.iter!
  loop
    Some note = it.next! else break
    message.push_str (&format "\n{note}")
  | &diagnostic.help is Some help = message.push_str (&format "\nhelp: {help}")
  severity =
    | diagnostic.severity.is_fatal! = DiagnosticSeverity.ERROR
    | _                             = DiagnosticSeverity.WARNING
  Diagnostic
    range: range_of source diagnostic.span
    severity: Some severity
    code: Some $ NumberOrString.String $ diagnostic.code.text!
    code_description: None
    source: Some $ label.to_string!
    message: message
    related_information: None
    tags: None
    r#data: None
```

`path_of` turns a `file://` URI into a path.

```voltaic
pub(crate) path_of : &Uri -> std.path.PathBuf
path_of uri =
  text = uri.as_str!
  (Path.new $ .unwrap_or text $ text.strip_prefix "file://").to_path_buf!
```

`Documents` holds the text of every open document. A literate `.vlt.md` is stored
twice: as written, and as the Voltaic text its code blocks translate to, which is what
every feature reads. `in_prose` is true for a line outside the code blocks, so a
diagnostic there is not shown. The translation is
[doc 110 §2](<../../../docs/110 - 112 - Literate Source Files.md#2-the-translation>).

```voltaic
@derive Debug Default
pub(crate) data Documents
  open (HashMap Uri String)
  raw  (HashMap Uri String)

  pub(crate) set : &mut Self -> Uri -> String -> ()
  set uri text =
    | voltaic_driver.is_literate $ &path_of (&uri) =
      raw.insert uri.clone! text.clone!
      shown = voltaic_driver.voltaic_text (&path_of (&uri)) text
      open.insert uri shown
      ()
    | _                                            =
      open.insert uri text
      ()

  pub(crate) close : &mut Self -> &Uri -> ()
  close uri =
    open.remove uri
    raw.remove uri

  pub(crate) in_prose : &Self -> &Uri -> u32 -> bool
  in_prose uri line =
    | raw.get uri is Some text =
      blocks = voltaic_driver.code_blocks $ text.as_str!
      not blocks.iter!.any (b -> (u32.try_from b.0).ok!.unwrap_or u32.MAX <= line and line < (u32.try_from b.1).ok!.unwrap_or u32.MAX)
    | _                             = false

  pub(crate) text : &Uri -> Option (&str)
  text uri = (open.get uri).map String.as_str

pub(crate) Documents.new : Self
Documents.new = Documents.default!
```

`folding` makes a region of every indented run, from the line before its `Indent`
token to the last line before its `Dedent`.

```voltaic
pub(crate) folding : &str -> Vec FoldingRange
folding source =
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok toks =
    found          = Vec.new!
    open : Vec u32 = Vec.new!
    last           = 0 : u32
    it = (&toks).into_iter!
    loop
      Some tok = it.next! else break
      line = (position_of source tok.span.0).line
      | &tok.kind is TokenKind.Indent                   = open.push last
      | &tok.kind is TokenKind.Dedent                   =
        | open.pop! is Some start and last > start = found.push (FoldingRange
          start_line: start
          start_character: None
          end_line: last
          end_character: None
          kind: Some FoldingRangeKind.Region
          collapsed_text: None)
      | &tok.kind is TokenKind.Newline or TokenKind.Eof = ()
      | _                                               =
        last = line
    found
  | _                                                                                                = Vec.new!
```

`formatting` replaces the whole document with `voltaic fmt`'s output, or answers no
edits when the document is already canonical.

```voltaic
pub(crate) formatting : &str -> Option (Vec TextEdit)
formatting source =
  program   = (voltaic_parser.parse_source source).ok!
  formatted = voltaic_fmt.format (&program) source
  | formatted == source = Some $ Vec.new!
  | _                   =
    edit = TextEdit
      range: Range start: (Position line: 0 character: 0) end: (to_position source source.len!)
      new_text: formatted
    Some $ vec edit
```

`hover` shows a local's inferred type when the cursor is on one, what a segment of a
dotted path names when it is on one of those ([`dotted`](dotted.vlt.md)), and otherwise the
innermost declaration around the cursor, by keyword and name with its first line.
`innermost` looks inside inline modules.

```voltaic
pub(crate) hover : &str -> Position -> Option Hover
hover source at =
  | voltaic_parser.parse_source source is Ok program =
    offset = offset_of source at
    | local_hover source offset is Some shown = Some shown
    | _                                       =
      | crate.dotted.dotted_hover (&program.items) source offset is Some shown = Some shown
      | _                                                                      =
        found   = innermost (&program.items) offset
        heading = found.0
        name    = found.1
        span    = found.2
        first   = (((source.get (span.0..source.len!)).unwrap_or "").lines!.next!.unwrap_or "").trim!
        body =
          | first.is_empty! = format "```voltaic\n{heading} {name}\n```"
          | _               = format "```voltaic\n{heading} {name}\n```\n\n```voltaic\n{first}\n```"
        Some (Hover
          contents: HoverContents.Markup (MarkupContent kind: MarkupKind.Markdown value: body)
          range: Some $ to_range source span)
  | _                                                = None

pub(crate) innermost : &[Item] -> usize -> Option (&'static str, String, (usize, usize))
innermost items offset =
  covering : Vec (&Item) = (items.iter!.filter (item -> covers item offset)).collect!
  | covering.iter!.find_map (item -> deeper_in item offset) is Some deeper = Some deeper
  | _                                                                      = covering.iter!.rev!.find_map (item -> (declared item).map (pair -> (pair.0, pair.1, item.span!)))

covers : &Item -> usize -> bool
covers item offset =
  span = item.span!
  not (offset < span.0 or offset > span.1)

deeper_in : &Item -> usize -> Option (&'static str, String, (usize, usize))
deeper_in item offset =
  | item is Item.Module decl and decl.items.as_ref! is Some inner = innermost inner offset
  | _                                                             = None
```

`offset_of`, `position_of` and `range_of` convert between byte offsets and protocol
positions, which count UTF-16 units within a line.

```voltaic
pub(crate) offset_of : &str -> Position -> usize
offset_of source at =
  lines : Vec (&str) = (source.split_inclusive '\n').collect!
  wanted : usize     = (usize.try_from at.line).unwrap_or usize.MAX
  | lines.get wanted is Some text =
    mut units  = 0 : u32
    mut within = 0 : usize
    it1 = text.chars!
    loop
      Some ch = it1.next! else break
      | units >= at.character =
        break

      | ch == '\n' =
        break
      units += (u32.try_from $ char.len_utf16 ch).ok!.unwrap_or u32.MAX
      within += ch.len_utf8!
    before : usize = (lines[0..wanted].iter!.map (line -> line.len!)).sum!
    before + within
  | _                             = source.len!

pub(crate) position_of : &str -> usize -> Position
position_of source offset =
  at = offset.min source.len!
  before = (source.get (0..at)).unwrap_or ""
  line = (before.matches '\n').count!
  line_start = (before.rfind '\n').map_or 0 (+ 1)
  character : usize = (((source.get (line_start..at)).unwrap_or "").chars!.map char.len_utf16).sum!
  Position
    line: (u32.try_from line).ok!.unwrap_or u32.MAX
    character: (u32.try_from character).ok!.unwrap_or u32.MAX

pub(crate) range_of : &str -> (usize, usize) -> Range
range_of source span = Range start: (position_of source span.0) end: (position_of source span.1)
```

`publish` sends the provisional diagnostics of a document, without those in prose.

```voltaic
pub(crate) publish : &Connection -> &Uri -> &Documents -> Result () String
publish connection uri documents =
  source = (documents.text uri).unwrap_or_default!
  kept : Vec Diagnostic = ((diagnostics uri source).into_iter!.filter (d -> not documents.in_prose uri d.range.start.line)).collect!
  params = PublishDiagnosticsParams uri: uri.clone! diagnostics: kept version: None
  encoded = (serde_json.to_value params).map_err (e -> e.to_string!)
  message = Message.Notification (Notification method: PublishDiagnostics.METHOD.to_string! params: encoded)
  ~(connection.sender.send message).map_err (e -> e.to_string!)
```

`reply` answers a request with its handler's result, or `null` when its parameters did
not parse.

```voltaic
pub(crate) reply : Serialize t => RequestId -> Result p (ExtractError Request) -> (impl FnOnce (p -> t)) -> Response
reply id params handle =
  | params is Ok got =
    Response
      id: id
      response_result: Ok $ (serde_json.to_value $ handle got).unwrap_or serde_json.Value.Null
  | params is Err _  = Response id: id response_result: (Ok serde_json.Value.Null)
```

`semantic_tokens` encodes the lexer's tokens relative to the one before, skipping a
token that spans lines, which the encoding cannot express
([doc 35 §10.6](<../../../docs/35 - 40 - LSP.md#106-a-multi-line-token-cannot-be-delta-encoded-so-it-is-skipped>)).
`token_index` maps a token kind to its place in the legend
[`capabilities`](capabilities.vlt.md) advertises. An identifier that a member reads as a
field by its bare name is a `property` instead, so a field and a local look different
([doc 140 §3.6](<../../../docs/140 - 141 - What Is Implicit.md#36-fixtures-and-gates>));
`field_spans` asks the driver where those reads are, and a file that does not parse has
none.

```voltaic
pub(crate) semantic_tokens : &str -> SemanticTokensResult
semantic_tokens source =
  | voltaic_lexer.lex source is Ok lexed =
    tokens = voltaic_parser.contextual_keywords $ &lexed
    fields = field_spans source
    collected : Vec SemanticToken = Vec.new!
    last_line : u32 = 0
    last_start : u32 = 0
    it = (&tokens).into_iter!
    loop
      Some token = it.next! else break
      picked =
        | fields.contains (&token.span) = Some FIELD
        | _                             = token_index $ &token.kind
      | picked is Some kind =
        start = to_position source token.span.0
        end   = to_position source token.span.1
        | end.line != start.line = ()
        | _                      =
          delta_line = start.line - last_line
          delta_start =
            | delta_line == 0 = start.character - last_start
            | _               = start.character
          collected.push (SemanticToken
            delta_line: delta_line
            delta_start: delta_start
            length: end.character - start.character
            token_type: kind
            token_modifiers_bitset: 0)
          last_line  = start.line
          last_start = start.character
    SemanticTokensResult.Tokens (SemanticTokens result_id: None r#data: collected)
  | _                                    = SemanticTokensResult.Tokens (SemanticTokens result_id: None r#data: Vec.new!)

FIELD : u32 = 8

field_spans : &str -> Vec (usize, usize)
field_spans source =
  | voltaic_parser.parse_source source is Ok parsed =
    program = parsed
    voltaic_driver.field_reads $ &mut program
  | _                                               = Vec.new!

pub(crate) token_index : &TokenKind -> Option u32
token_index (TokenKind.Kw _) = Some 0
token_index (TokenKind.Label _) = Some 1
token_index (TokenKind.Ident _) = Some 3
token_index (TokenKind.Int _ or TokenKind.Float _ or TokenKind.Byte _) = Some 4
token_index (TokenKind.Str { .. } or TokenKind.RawStr { .. } or TokenKind.ByteStr _ or TokenKind.CStr _ or TokenKind.Char _) = Some 5
token_index (TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof) = None
token_index _ = Some 6
```

`symbols` is the document outline, one symbol per top-level item, with the members of
an inline module and an `extern` block nested under it.

```voltaic
pub(crate) symbols : &str -> DocumentSymbolResponse
symbols source =
  | voltaic_parser.parse_source source is Ok program =
    found : Vec DocumentSymbol = (program.items.iter!.map (item -> symbol_of item source)).collect!
    DocumentSymbolResponse.Nested found
  | _                                                = DocumentSymbolResponse.Nested $ Vec.new!

@allow deprecated reason "the field is required by the struct literal"
pub(crate) symbol_of : &Item -> &str -> DocumentSymbol
symbol_of item source =
  range = to_range source item.span!
  described =
    | item is Item.Fn decl             = (decl.name.text.clone!, SymbolKind.FUNCTION, None)
    | item is Item.Data decl           =
      kind =
        | decl.constructors.len! > 1 = SymbolKind.ENUM
        | _                          = SymbolKind.STRUCT
      (decl.name.text.clone!, kind, None)
    | item is Item.Type decl           = (decl.name.text.clone!, SymbolKind.TYPE_PARAMETER, None)
    | item is Item.Class decl          = (decl.name.text.clone!, SymbolKind.INTERFACE, None)
    | item is Item.Instance decl       =
      name =
        | &decl.r#class is Some implemented = format "{implemented.head.text} {decl.target.head.text}"
        | &decl.r#class is None             = decl.target.head.text.clone!
      (name, SymbolKind.OBJECT, None)
    | item is Item.Errors decl         = (decl.name.text.clone!, SymbolKind.ENUM, None)
    | item is Item.Test decl           = (decl.description.clone!, SymbolKind.FUNCTION, None)
    | item is Item.Import decl         = (decl.path.clone!, SymbolKind.NAMESPACE, None)
    | item is Item.Module decl         =
      nested : Option (Vec DocumentSymbol) = decl.items.as_ref!.map (items -> (items.iter!.map (inner -> symbol_of inner source)).collect!)
      (decl.name.text.clone!, SymbolKind.MODULE, nested)
    | item is Item.Const decl          = (decl.name.text.clone!, SymbolKind.CONSTANT, None)
    | item is Item.InlineRust _        = ("rust".to_string!, SymbolKind.OBJECT, None)
    | item is Item.Extern decl         =
      declared : Vec DocumentSymbol = (decl.decls.iter!.map (d -> DocumentSymbol
        name: d.name.text.clone!
        detail: None
        kind: SymbolKind.FUNCTION
        tags: None
        deprecated: None
        range: to_range source d.span
        selection_range: to_range source d.span
        children: None)).collect!
      (format "extern {decl.abi}", SymbolKind.NAMESPACE, Some declared)
    | item is Item.PatternSynonym decl = (decl.name.text.clone!, SymbolKind.CONSTANT, None)
    | item is Item.OperatorDecl decl   = (decl.spelling.text.clone!, SymbolKind.OPERATOR, None)
    | item is Item.UnitDecl decl       = (decl.name.text.clone!, SymbolKind.STRUCT, None)
  name     = described.0
  kind     = described.1
  children = described.2
  DocumentSymbol
    name: name
    detail: None
    kind: kind
    tags: None
    deprecated: None
    range: range
    selection_range: range
    children: children
```

Formatting and semantic tokens are not answered for a literate page, whose text on
screen is not the Voltaic the features read.

```voltaic
pub(crate) formatting_of : &Documents -> &Uri -> Option (Vec TextEdit)
formatting_of documents uri =
  | voltaic_driver.is_literate $ &path_of uri = None
  | _                                         = formatting $ (documents.text uri).unwrap_or_default!

pub(crate) tokens_of : &Documents -> &Uri -> SemanticTokensResult
tokens_of documents uri =
  | voltaic_driver.is_literate $ &path_of uri = SemanticTokensResult.Tokens (SemanticTokens result_id: None r#data: Vec.new!)
  | _                                         = semantic_tokens $ (documents.text uri).unwrap_or_default!
```

`local_hover` shows `name : type` for a local or parameter under the cursor, once its
type has no holes left. `word_span` is the identifier around an offset.

```voltaic
local_hover : &str -> usize -> Option Hover
local_hover source offset =
  | voltaic_parser.parse_source source is Ok parsed =
    program = parsed
    voltaic_driver.settle_members $ &mut program
    query = voltaic_lattice.Query.of $ &program
    local = crate.rename.binder_of (&query) source offset
    | local.site == voltaic_lattice.Site.Defined or local.site == voltaic_lattice.Site.Reference = None
    | _                                                                                          =
      span = word_span source offset
      | &source[span.0..span.1] != local.name.as_str! = None
      | _                                             =
        ty = query.outcome.resolved $ &local.ty
        | not ty.holes!.is_empty! = None
        | _                       =
          name = &local.name
          Some (Hover
            contents: HoverContents.Markup (MarkupContent kind: MarkupKind.Markdown value: (format "```voltaic\n{name} : {ty}\n```"))
            range: Some $ to_range source span)
  | _                                               = None

word_span : &str -> usize -> Option (usize, usize)
word_span source offset =
  bytes = source.as_bytes!
  at    = offset.min $ bytes.len!
  | (at >= bytes.len! or not is_ident_byte bytes[at]) and at > 0 =
    at -= 1

  | at >= bytes.len! or not is_ident_byte bytes[at] = None
  | _                                               =
    lo = at
    loop
      | not (lo > 0 and is_ident_byte bytes[lo - 1]) =
        break
      lo -= 1
    hi = at + 1
    loop
      | not (hi < bytes.len! and is_ident_byte bytes[hi]) =
        break
      hi += 1
    Some (lo, hi)

is_ident_byte : u8 -> bool
is_ident_byte b = b.is_ascii_alphanumeric! or b == 95
```
