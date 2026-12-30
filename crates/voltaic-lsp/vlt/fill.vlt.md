# Hole filling

A typed hole is a name written `?name` where an expression goes. Lattice gives it the
type the context expects, and this module ranks what in scope could stand there. The
search and its ranking are [doc 126 §3](<../../../docs/126 - 128 - Hole Filling.md#3-the-search>);
the code action that offers the result is [§4](<../../../docs/126 - 128 - Hole Filling.md#4-the-code-action>).

```voltaic
import lsp_types.{CodeAction, CodeActionKind, CodeActionOrCommand, Range, TextEdit, Uri, WorkspaceEdit}
import voltaic_lattice.{Named, Query, Site, Ty}

import crate.serve.{offset_of, position_of}
```

`BUDGET_MS` bounds the time the ranking spends, and `OFFERED` is how many candidates the
code action shows.

```voltaic
pub BUDGET_MS : u128 = 50
pub OFFERED : usize = 5
```

A `Candidate` is one way to fill a hole: its text, its tier (a local before a parameter,
then a definition of the crate, then an export of a dependency), the number of new holes
it leaves for arguments it could not supply, and how far before the hole the thing it
names was bound. A `Hole` is a hole's name, its byte span and its expected type.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Candidate
  pub text  String
  pub tier  usize
  pub holes usize
  pub near  usize

@derive Debug Clone PartialEq Eq
pub data Hole
  pub name String
  pub span (usize, usize)
  pub ty   String
```

`holes_in` and `holes_in_at` list every hole in a document, the second resolving
imports from the document's path.

```voltaic
pub holes_in : &str -> Vec Hole
holes_in source = holes_in_at source $ std.path.Path.new ""

pub holes_in_at : &str -> &std.path.Path -> Vec Hole
holes_in_at source path =
  | query_of source path is Some query = holes_of source $ &query
  | _                                  = Vec.new!
```

`query_of` parses a document, settles its members and builds a `Query` that sees the
signatures of the document's dependencies.

```voltaic
query_of : &str -> &std.path.Path -> Option Query
query_of source path =
  | voltaic_parser.parse_source source is Ok parsed =
    program = parsed
    voltaic_driver.settle_members_at (&mut program) path
    imported = voltaic_driver.dependency_signatures (&program) path
    Some $ Query.importing (&program) (&imported)
  | _                                               = None
```

`holes_of` scans for a `?` that starts a name and is not inside one, and keeps it when
Lattice typed a name beginning `?` at that offset.

```voltaic
holes_of : &str -> &Query -> Vec Hole
holes_of source query =
  found : Vec Hole = Vec.new!
  bytes = source.as_bytes!
  at = 0
  loop
    | at >= bytes.len!                                                                                                          =
      break
    | bytes[at] == b'?' and at + 1 < bytes.len! and is_name_start bytes[at + 1] and (at == 0 or not is_name_byte bytes[at - 1]) =
      mut end = at + 1
      loop
        | end >= bytes.len! or not is_name_byte bytes[end] =
          break
        end += 1
      | query.type_at at is Some typing and typing.name.starts_with '?' = found.push (Hole name: typing.name.clone! span: (at, end) ty: typing.ty.to_string!)
      at = end
      ()
    | _                                                                                                                         =
      at += 1
  found

is_name_start : u8 -> bool
is_name_start b = b.is_ascii_alphabetic! or b == b'_'

is_name_byte : u8 -> bool
is_name_byte b = b.is_ascii_alphanumeric! or b == b'_'
```

`candidates` and `candidates_at` rank the fillers for the hole at an offset.

```voltaic
pub candidates : &str -> usize -> Vec Candidate
candidates source offset = candidates_at source offset $ std.path.Path.new ""

pub candidates_at : &str -> usize -> &std.path.Path -> Vec Candidate
candidates_at source offset path =
  | query_of source path is Some query =
    | (holes_of source $ &query).into_iter!.find (h -> h.span.0 <= offset and offset <= h.span.1) is Some hole = ranked (&query) $ &hole
    | _                                                                                                        = Vec.new!
  | _                                  = Vec.new!
```

`ranked` collects candidates from the names in scope at the hole, skipping other holes,
the definition the hole sits in and anything bound after it, and then from the
functions the dependencies export, preferring the shortest path for each. It stops
when the budget runs out, sorts by tier, then the holes left, then distance and text,
and drops duplicates.

```voltaic
ranked : &Query -> &Hole -> Vec Candidate
ranked query hole =
  started = std.time.Instant.now!
  found : Vec Candidate = Vec.new!
  scope = query.scope_at hole.span.0
  atoms : Vec Named = (scope.iter!.filter (n -> is_atom n hole)).cloned!.collect!
  around = (((scope.iter!.filter (n -> n.site == Site.Defined and n.span.0 < hole.span.0)).max_by_key (n -> n.span.0)).map (n -> n.span)).unwrap_or (usize.MAX, usize.MAX)
  each = scope.into_iter!
  loop
    Some named = each.next! else break
    | started.elapsed!.as_millis! > BUDGET_MS                                                                          =
      break
    | named.name.starts_with '?' or named.span == around or named.span.0 >= hole.span.0 and named.site != Site.Defined = ()
    | fits named hole atoms.as_slice! is Some one                                                                      = found.push one
  outside = shortest $ query.report.known.external.as_slice!
  each = outside.iter!
  loop
    Some item = each.next! else break
    | started.elapsed!.as_millis! > BUDGET_MS                                           =
      break
    | not item.2.is_empty!                                                              = ()
    | applied (&item.0) (&item.1) DEPENDENCY usize.MAX hole atoms.as_slice! is Some one = found.push one
  found.sort_by_key (c -> (c.tier, c.holes, c.near, c.text.clone!))
  found.dedup_by (a b -> a.text == b.text)
  found
```

The tiers of a crate definition and a dependency's export.

```voltaic
CRATE : usize = 2
DEPENDENCY : usize = 3
```

An atom is a value that can be passed as an argument: a monomorphic local or parameter
bound before the hole. `nearest` picks the closest atom of a wanted type, and
`shortest` drops an exported path that only lengthens another one.

```voltaic
is_atom : &Named -> &Hole -> bool
is_atom named hole = named.site != Site.Defined and not named.name.starts_with '?' and named.span.0 < hole.span.0 and not named.scheme.is_polymorphic!

nearest : &[Named] -> &str -> Option String
nearest atoms wanted = ((atoms.iter!.filter (a -> a.scheme.body.to_string! == wanted)).max_by_key (a -> a.span.0)).map (a -> a.name.clone!)

shortest : &[(String, Ty, Vec String)] -> Vec (String, Ty, Vec String)
shortest all = (all.iter!.filter (one -> not all.iter!.any (other -> other.0 != one.0 and one.0.ends_with (&format "::{other.0}")))).cloned!.collect!
```

`fits` tries one name. A name whose type is the hole's is a candidate as it stands. A
crate definition whose type is a function is tried applied, by `applied`.

```voltaic
fits : Named -> &Hole -> &[Named] -> Option Candidate
fits named hole atoms =
  near = hole.span.0.saturating_sub named.span.0
  | named.scheme.is_polymorphic! = None
  | _                            =
    body = named.scheme.body.clone!
    | body.to_string! == hole.ty =
      tier =
        | named.site == Site.Parameter = 1
        | named.site == Site.Defined   = CRATE
        | _                            = 0
      Some (Candidate text: named.name.clone! tier: tier holes: 0 near: near)
    | named.site != Site.Defined = None
    | _                          = applied (&named.name) (&body) CRATE near hole atoms
```

`applied` walks a function type's arrows. Each argument becomes `()` for a unit, the
nearest atom of the argument's type when there is one, or a fresh numbered hole. The
result is a candidate when at least one argument was taken and what remains is the
hole's type.

```voltaic
applied : &str -> &Ty -> usize -> usize -> &Hole -> &[Named] -> Option Candidate
applied name body tier near hole atoms =
  | body.to_string! == hole.ty = Some (Candidate text: name.to_string! tier: tier holes: 0 near: near)
  | _                          =
    count    = 0
    holes    = 0
    mut text = name.to_string!
    rest     = body.clone!
    loop
      Some pair = arrow_parts $ &rest else break
      count += 1
      wanted = pair.0.to_string!
      | wanted == "()"                       = text.push_str " ()"
      | nearest atoms (&wanted) is Some atom = text.push_str (&format " {atom}")
      | _                                    =
        holes += 1
        text.push_str (&format " {hole.name}{count}")
      rest = pair.1
    | count == 0 or rest.to_string! != hole.ty = None
    | _                                        = Some (Candidate text: (format "({text})") tier: tier holes: holes near: near)
```

`arrow_parts` splits a function type into its argument and its result.

```voltaic
arrow_parts : &Ty -> Option (Ty, Ty)
arrow_parts ty =
  | ty.is_arrow! and ty is Ty.Con { args, .. } = Some (args[0].clone!, args[1].clone!)
  | _                                          = None
```

`actions` offers, for each hole the requested range touches, a rewrite code action per
ranked candidate, up to `OFFERED`, replacing the hole with the candidate's text.

```voltaic
@allow(clippy::mutable_key_type, reason = "WorkspaceEdit's changes are keyed by Uri, the type lsp-types itself uses for that map")
pub(crate) actions : &str -> &Uri -> Range -> Vec CodeActionOrCommand
actions source uri within =
  path  = crate.serve.path_of uri
  low   = offset_of source within.start
  high  = offset_of source within.end
  found = Vec.new!
  each = (holes_in_at source $ &path).into_iter!
  loop
    Some hole = each.next! else break
    | high < hole.span.0 or low > hole.span.1 = ()
    | _                                       =
      offered = candidates_at source hole.span.0 $ &path
      it = offered.into_iter!.take OFFERED
      loop
        Some one = it.next! else break
        edit = TextEdit
          range: Range
            start: position_of source hole.span.0
            end: position_of source hole.span.1
          new_text: one.text.clone!
        mut changes = HashMap.new!
        changes.insert uri.clone! (vec edit)
        found.push (CodeActionOrCommand.CodeAction (CodeAction
          title: format "Fill `{hole.name}` with `{one.text}`"
          kind: Some CodeActionKind.REFACTOR_REWRITE
          diagnostics: None
          edit: Some (WorkspaceEdit changes: (Some changes) document_changes: None change_annotations: None)
          command: None
          is_preferred: None
          disabled: None
          r#data: None))
  found
```
