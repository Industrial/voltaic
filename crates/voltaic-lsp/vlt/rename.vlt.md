# References and rename

`references` and `rename` both start from `uses_at`, which finds the binder of the name
under the cursor and every place it is used. A rename that would miss a use, or change
what a name means, is refused with a coded reason instead of applied in part. The rules
and the codes are [doc 109 §8](<../../../docs/109 - 111 - The Query Layer.md#8-completion-references-and-rename-41>).

```voltaic
import std.path.{Path, PathBuf}
import std.str.FromStr

import lsp_server.{RequestId, Response, ResponseError}
import lsp_types.{Location, Position, TextEdit, Uri, WorkspaceEdit}
import voltaic_ast.{Item, Program, Span}
import voltaic_diag.Code
import voltaic_lattice.{Query, Site}
import voltaic_lexer.TokenKind

import crate.serve.{offset_of, range_of, word_at}
```

Names beginning `__vlt_` are the compiler's own and are never renamed.

```voltaic
pub(crate) GENERATED : &str = "__vlt_"
```

`Uses` is what a rename needs to know about a name: the spans that declare it and the
spans that use it, the names in scope at its binder, the spans where the name is
written but Lattice does not follow it, the specialised templates of the file, and the
other file that imports it, if any.

```voltaic
@derive Debug Clone PartialEq Eq
pub(crate) data Uses
  pub(crate) name      String
  pub(crate) declared  (Vec Span)
  pub(crate) used      (Vec Span)
  pub(crate) scope     (Vec String)
  pub(crate) unseen    (Vec Span)
  pub(crate) templates (Vec String)
  pub(crate) elsewhere (Option String)
  pub(crate) defined   bool
```

`uses_at` analyses the document as completion does, finds the binder, and gathers the
spans. A top-level definition's declarations include the head of each of its
equations. Every span is kept only where the source spells the name.

```voltaic
pub(crate) uses_at : &str -> &Uri -> Position -> Option Uses
uses_at source uri at =
  offset = offset_of source at
  analysed = crate.complete.analyse source offset offset uri
  program = analysed.0
  query = analysed.1
  binder = binder_of (&query) source offset
  declared : Vec Span = vec binder.span
  | binder.site == Site.Defined = declared.extend (heads (&program) source $ &binder.name)
  name            = binder.name.clone!
  used : Vec Span = ((query.uses_of (&binder)).into_iter!.filter (s -> not declared.contains s and spelled source s name)).collect!
  used.sort!
  used.dedup!
  declared.retain (s -> spelled source s $ name)
  declared.sort!
  declared.dedup!
  scope = ((query.scope_at binder.span.1).into_iter!.map (n -> n.name)).collect!
  recorded : Vec Span = ((query.report.store.locals!.iter!.filter (l -> l.name == name)).map (l -> l.span)).collect!
  unseen = unfollowed source name recorded.as_slice! $ declared.as_slice!
  templates = templates_of $ &program
  elsewhere =
    | binder.site == Site.Defined = ~used_elsewhere (&crate.serve.path_of uri) $ &name
    | _                           = None
  defined = binder.site == Site.Defined
  Some (Uses
    name: name
    declared: declared
    used: used
    scope: scope
    unseen: unseen
    templates: templates
    elsewhere: elsewhere
    defined: defined)
```

`templates_of` lists the top-level functions with a class bound, the ones that are
specialised into copies.

```voltaic
templates_of : &Program -> Vec String
templates_of program =
  found : Vec String = Vec.new!
  items = program.items.iter!
  loop
    Some declared = items.next! else break
    | declared is Item.Fn f and f.owner.is_none! and not f.sig.bounds.is_empty! = found.push f.name.text.clone!
  found
```

`used_elsewhere` answers the file that imports a definition, when the definition is
published in this file's sidecar. It looks through the other sources in this file's
directory and in the directories of the sidecars this file reads, and reports the first
that imports the name.

```voltaic
used_elsewhere : &Path -> &str -> Option String
used_elsewhere path name =
  sidecar = PathBuf.from $ format "{(path.display!)}.sig"
  | (std.fs.read_to_string $ &sidecar) is Ok published =
    head = format "{name} :"
    | not published.lines!.any (l -> l.starts_with head.as_str!) = None
    | _                                                          =
      own = path.canonicalize!.unwrap_or_else (_ -> path.to_path_buf!)
      dirs : Vec PathBuf = (own.parent!.map (p -> p.to_path_buf!)).into_iter!.collect!
      sidecars = (voltaic_driver.upstream_sidecars path).into_iter!
      loop
        Some other = sidecars.next! else break
        | other.parent! is Some dir and not dirs.iter!.any (d -> d == dir) = dirs.push dir.to_path_buf!
      dirs.iter!.find_map (dir -> importer_in dir (&own) name)
  | _                                                  = None

importer_in : &Path -> &PathBuf -> &str -> Option String
importer_in dir own name =
  | std.fs.read_dir dir is Ok entries =
    mut files : Vec PathBuf = (entries.flatten!.map (e -> e.path!)).collect!
    files.sort!
    files.iter!.find_map (source -> importer source own name)
  | _                                 = None

importer : &PathBuf -> &PathBuf -> &str -> Option String
importer source own name =
  | source == own or not voltaic_driver.is_voltaic source = None
  | std.fs.read_to_string source is Ok raw                =
    text = voltaic_driver.voltaic_text source raw
    | imports (&text) name = Some $ source.file_name!.map_or String.new! (n -> n.to_string_lossy!.to_string!)
    | _                    = None
  | _                                                     = None
```

`imports` is true when a line is an `import` naming the name, or a path ending in it.

```voltaic
imports : &str -> &str -> bool
imports text name = text.lines!.any (line -> line.trim_start!.starts_with "import " and mentions line name or (mentioned_at line name).iter!.any (at -> line[0..*at].ends_with "::"))
```

`unfollowed` lexes the document and collects the places Lattice does not see: the name
as a token that is neither a recorded local nor a declaration, the name inside an
interpolation hole of a string, and the name anywhere in a `rust` block or a verbatim
macro body.

```voltaic
unfollowed : &str -> &str -> &[Span] -> &[Span] -> Vec Span
unfollowed source name recorded declared =
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    found : Vec Span = Vec.new!
    dotted           = false
    each = tokens.iter!
    loop
      Some token = each.next! else break
      after_dot = dotted
      dotted    = token.kind == TokenKind.Dot
      | ident_of (&token.kind) == Some name =
        | not after_dot and not recorded.contains (&token.span) and not declared.contains (&token.span) = found.push token.span
        ()
      | _                                   =
        text = (source.get (token.span.0..token.span.1)).unwrap_or ""
        | is_text $ &token.kind                          =
          held = (mentioned_at text name).into_iter!
          loop
            Some at = held.next! else break
            span = (token.span.0 + at, token.span.0 + at + name.len!)
            | in_hole text at and not recorded.contains (&span) = found.push span
        | is_opaque (&token.kind) and mentions text name = found.push token.span
    found
  | _                                                                                                  = Vec.new!
```

`is_text` and `is_opaque` classify those tokens. `mentioned_at` finds the name as a
whole word in a text, and `in_hole` is true when an offset sits inside `{…}` and not
inside a doubled `{{`.

```voltaic
is_text : &TokenKind -> bool
is_text (TokenKind.Str { .. } or TokenKind.RawStr { .. }) = true
is_text _ = false

is_opaque : &TokenKind -> bool
is_opaque (TokenKind.RustBlock _ or TokenKind.MacroBody { .. }) = true
is_opaque _ = false

mentions : &str -> &str -> bool
mentions text name = not (mentioned_at text name).is_empty!

mentioned_at : &str -> &str -> Vec usize
mentioned_at text name =
  bytes = text.as_bytes!
  word  = (b : u8) -> b.is_ascii_alphanumeric! or b == b'_'
  found = Vec.new!
  each = text.match_indices name
  loop
    Some pair = each.next! else break
    start = pair.0
    end   = start + name.len!
    | (start == 0 or not word bytes[start - 1]) and (end >= bytes.len! or not word bytes[end]) = found.push start
  found

in_hole : &str -> usize -> bool
in_hole text at =
  bytes         = text.as_bytes!
  depth : usize = 0
  i             = 0
  loop
    | i >= at                                                                         =
      break
    | bytes[i] == b'{' and depth == 0 and i + 1 < bytes.len! and bytes[i + 1] == b'{' =
      i += 2
    | _                                                                               =
      | bytes[i] == b'{'               =
        depth += 1
      | bytes[i] == b'}' and depth > 0 =
        depth -= 1
      i += 1
  depth > 0

test "a name is mentioned only inside an interpolation hole"
  assert $ in_hole "a {{total}} b" 3
  assert $ not in_hole "total {{x}}" 0
  assert $ not in_hole "{{{{total}}}}" 2

test "a name is mentioned only as a whole word"
  assert $ mentions "(total x)" "total"
  assert $ not mentions "subtotal" "total"
  assert $ not mentions "totals" "total"
```

`binder_of` finds the binder at an offset, or one byte before it, or the definition of
the word there.

```voltaic
pub(crate) binder_of : &Query -> &str -> usize -> Option voltaic_lattice.Local
binder_of query source offset =
  | query.binder_at offset is Some found = Some found
  | _                                    =
    | offset > 0 and query.binder_at (offset - 1) is Some found = Some found
    | _                                                         =
      word    = word_at source offset
      defined = query.definition_of (&word)
      query.binder_at defined.0
```

`heads` finds where each equation of a top-level function spells its name.

```voltaic
heads : &Program -> &str -> &str -> Vec Span
heads program source name =
  found : Vec Span = Vec.new!
  items = program.items.iter!
  loop
    Some declared = items.next! else break
    | declared is Item.Fn f =
      | f.name.text != name or f.owner.is_some! = ()
      | _                                       =
        found.push f.name.span
        clauses = f.clauses.iter!
        loop
          Some clause = clauses.next! else break
          before = (source.get (0..clause.span.0)).unwrap_or ""
          line   = (before.rfind '\n').map_or 0 (+ 1)
          start  = line + ((source.get (line..clause.span.0)).unwrap_or "").len! - ((source.get (line..clause.span.0)).unwrap_or "").trim_start!.len!
          end    = start + name.len!
          | source.get (start..end) == Some name and not (source.get (end..end + 1)).is_some_and (c -> c.chars!.all (ch -> ch.is_ascii_alphanumeric! or ch == '_')) = found.push (start, end)
  found
```

`references` answers the uses, with the declarations when the client asks for them,
as locations in the document.

```voltaic
pub(crate) references : &str -> &Uri -> Position -> bool -> Vec Location
references source uri at declaration =
  | uses_at source uri at is Some found =
    spans = found.used
    | declaration = spans.extend found.declared
    spans.sort!
    (spans.into_iter!.map (s -> Location uri: uri.clone! range: (range_of source s))).collect!
  | _                                   = Vec.new!
```

`rename` refuses with the first reason that applies, or answers one edit per use and
declaration. `renaming_of` is that list of spans, sorted, which `voltaic refactor rename`
reads too.

```voltaic
@allow clippy::mutable_key_type reason "lsp_types' WorkspaceEdit keys its changes by Uri"
pub(crate) rename : &str -> &Uri -> Position -> &str -> Result WorkspaceEdit String
rename source uri at wanted =
  | uses_at source uri at is Some found =
    | refusal (&found) wanted is Some held = Err $ refused held.0 $ &held.1
    | _                                    =
      renaming             = renaming_of found
      edits : Vec TextEdit = (renaming.spans.into_iter!.map (s -> TextEdit range: (range_of source s) new_text: wanted.to_string!)).collect!
      mut changes          = HashMap.new!
      changes.insert uri.clone! edits
      Ok $ WorkspaceEdit.new changes
  | _                                   = Err $ "there is no name to rename here".to_string!

renaming_of : Uses -> Renaming
renaming_of found =
  spans = found.used.clone!
  spans.extend (found.declared.iter!.copied!)
  spans.sort!
  Renaming name: found.name spans: spans elsewhere: found.elsewhere defined: found.defined
```

`Renaming` is the rename the command line makes: the old name, the spans to edit, the
file that imports it when it is published, and whether it is a top-level definition.
`renaming_at` is `rename` for a path and a byte offset, with every refusal but the last
one: a published name imported by another file is the command's to edit, which a server
request cannot do ([doc 143 §4.1](<../../../docs/143 - The Workspace and the Freeze.md#41-the-refactorings-the-list-the-owner-approves>)).

```voltaic
@derive Debug Clone PartialEq Eq
pub data Renaming
  pub name      String
  pub spans     (Vec Span)
  pub elsewhere (Option String)
  pub defined   bool

pub renaming_at : &str -> &Path -> usize -> &str -> Result Renaming String
renaming_at source path offset wanted =
  shown = path.display!.to_string!
  | (Uri.from_str $ &format "file://{shown}") is Ok uri =
    at = (range_of source (offset, offset)).start
    | uses_at source (&uri) at is Some found =
      | refusal_here (&found) wanted is Some held = Err $ refused held.0 $ &held.1
      | _                                         = Ok $ renaming_of found
    | _                                      = Err $ "there is no name to rename here".to_string!
  | _                                                   = Err $ format "`{shown}` is not a path a URI can name"
```

`refusal` checks, in order: a generated name, a new name that is a keyword or not a
name at all, a new name already in scope, a specialised template whose copies' names
would meet another template's, a use Lattice does not follow, and an import from
another file. `refusal_here` is every check but the last. `copies_meet` is the test for
the template case.

```voltaic
pub(crate) refusal : &Uses -> &str -> Option (Code, String)
refusal found wanted =
  | refusal_here found wanted is Some held = Some held
  | _                                      = found.elsewhere.as_ref!.map (other -> (Code.RenameUnreachable, format "`{found.name}` is published in this file's `.vlt.sig` and imported by `{other}`, which this rename cannot edit"))

refusal_here : &Uses -> &str -> Option (Code, String)
refusal_here found wanted =
  | found.name.starts_with GENERATED or wanted.starts_with GENERATED = Some (Code.RenameGenerated, format "names beginning `{GENERATED}` are generated by the compiler and cannot be renamed to or from")
  | _                                                                =
    lexed = (voltaic_lexer.lex wanted).ok!.unwrap_or_default!
    words : Vec (&TokenKind) = ((lexed.iter!.map (t -> &t.kind)).filter (k -> is_word k)).collect!
    | words.len! == 1 and is_keyword words[0]                                                                               = Some (Code.RenameName, format "`{wanted}` is a keyword")
    | words.len! != 1 or ident_of words[0] != Some wanted                                                                   = Some (Code.RenameName, format "`{wanted}` is not a name")
    | wanted != found.name and found.scope.iter!.any (n -> n == wanted)                                                     = Some (Code.RenameCollision, format "`{wanted}` is already in scope here")
    | found.templates.contains (&found.name) and found.templates.iter!.any (t -> t != &found.name and copies_meet t wanted) = Some (Code.RenameGenerated, format "`{found.name}` is specialised, and its copies would be named `{GENERATED}{wanted}_…`, which another template's copies can also spell (doc 103 §3.3)")
    | not found.unseen.is_empty!                                                                                            = Some (Code.RenameUnreachable, format "`{found.name}` is also written where Lattice does not follow names (a verbatim macro body, a `rust` block or a format string it cannot read), so renaming it here would miss a use")
    | _                                                                                                                     = None

copies_meet : &str -> &str -> bool
copies_meet other wanted = wanted.starts_with (&format "{other}_") or other.starts_with (&format "{wanted}_")
```

`refused` formats a refusal with its code. The four helpers after it classify tokens
for `refusal` and `unfollowed`, and `spelled` compares a span's text with a name.

```voltaic
pub(crate) refused : Code -> &str -> String
refused code reason = format "error[{(code.text!)}]: {reason}"

is_word : &TokenKind -> bool
is_word (TokenKind.Newline or TokenKind.Eof or TokenKind.Indent or TokenKind.Dedent) = false
is_word _ = true

is_keyword : &TokenKind -> bool
is_keyword (TokenKind.Kw _) = true
is_keyword _ = false

ident_of : &TokenKind -> Option (&str)
ident_of (TokenKind.Ident text) = Some $ text.as_str!
ident_of _ = None

spelled : &str -> &Span -> &str -> bool
spelled source span name = source.get (span.0..span.1) == Some name
```

A refusal is answered as a failed request, with the reason as its message.

```voltaic
pub(crate) REQUEST_FAILED : i32 = -32803

pub(crate) answered : RequestId -> Result WorkspaceEdit String -> Response
answered id result =
  | result is Ok edit       = Response id: id response_result: (Ok $ (serde_json.to_value edit).unwrap_or serde_json.Value.Null)
  | result is Err complaint = Response
    id: id
    response_result: Err (ResponseError code: REQUEST_FAILED message: complaint r#data: None)
```
