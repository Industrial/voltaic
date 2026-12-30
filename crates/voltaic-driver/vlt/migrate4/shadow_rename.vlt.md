# Renaming a binder that reuses a field's name

[#516](<../../../../docs/140 - 141 - What Is Implicit.md#34-the-migrator>) refuses a
binder in a member that takes the name of a field of the receiver, or the receiver's own
name `it`, with `VLT0302`. This page is the field-shadow half of the `shadow_rename`
rewrite, the first in [doc 142 §3](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md>)'s
order: it renames each such binder, and every use it reaches, so a 3.x program becomes one
4.0 accepts. #511's inner-scope half, below, runs on its result.

A binder named like a field becomes the field's name with `_local` appended, and `it`
becomes `each`, which is what #320 wrote by hand. A name already taken in the member gets
a number, `count_local2`. The rewrite answers the new text with its rename map, so the
gate can check the claim it makes: the Rust before, with the map applied to its locals,
equals the Rust after (`AlphaIdentical`, doc 142 §2.3).

`SHADOW_RENAME` is the entry [`page`](page.vlt.md)'s registry takes, gated
`AlphaIdentical`. The file before the rewrite is exactly what `VLT0302` refuses, so the
gate reads that side with `VLT0302` admitted: the rule only refuses and adds no Rust, so
the original's Rust is the program the compiler builds. #511 has landed, so the compiler
already reads an inner-scope `=` over an outer name, or a bare field's name, as an
assignment, and `shadow_rename` decides shadow or assignment the same way: both halves read
the file as 4.0 does, the field half over the program after `scope`'s `Flip` and the inner
half keeping only the shadows that still bind (`binding_only`), and the gate compares the
Rust the compiler really builds on both sides (#775). Renaming an assignment made it a
fresh binding, which changed the program while a gate that read the side before as 3.x
passed it. `rewrite` is its run, which sees Voltaic text only and refuses a file
that does not parse, since a binder it cannot see is one it cannot rename. A file with
nothing to rename comes back unchanged with no renames, and a name is renamed the same
way everywhere in a file, so the map is one to one.

`SHADOW_RENAME` runs both halves, the field shadows first, and its map is the two maps
together, which must not give one name two new names. `INNER_SHADOW_RENAME` is the
inner-shadow half alone, for a corpus whose field shadows are its point, such as the
`VLT0302` fixtures, and for a file an older generation's pass has just written, which still
means what 3.x meant: it renames every inner shadow and admits `VLT1003`, the 3.x shadow,
which reads the side before with every `=` binding. It is the entry #511's corpus rename was
run with, and is not registered.

`shadow_rename` does the work on a file's text, literate or not, and answers `None` when
nothing in it needs renaming or it does not parse. The spans it finds are in the code the
page translates to, whose code lines are the page's own lines unchanged, so each edit is
placed by line and column and the prose is never touched.

```voltaic
import voltaic_ast.Span
import voltaic_lexer.TokenKind

import crate.migrate4.page.{GateShape, Reads, Refusal, Rewrite, Rewritten}

pub SHADOW_RENAME : Rewrite = Rewrite
  name: "shadow_rename"
  ticket: 516
  reads: Reads.Resolver
  gate: GateShape.AlphaIdentical
  admits: &[voltaic_diag.Code.FieldShadow]
  run: rewrite

pub INNER_SHADOW_RENAME : Rewrite = Rewrite
  name: "inner_shadow_rename"
  ticket: 511
  reads: Reads.Resolver
  gate: GateShape.AlphaIdentical
  admits: &[voltaic_diag.Code.ShadowedBinding]
  run: inner_only

inner_only : &Path -> &str -> Result Rewritten Refusal
inner_only _path text =
  found = inner_rename (Path.new "rewrite.vlt") text false
  | found is Some done = Ok done
  | _                  = Ok (Rewritten text: text.to_string! renames: Vec.new! dropped: Vec.new! manual: Vec.new!)

rewrite : &Path -> &str -> Result Rewritten Refusal
rewrite _path text =
  | (voltaic_parser.parse_source text).is_err! = Err (Refusal
    line: None
    reason: "the file does not parse, so the binders a member's fields would reach cannot be found".to_string!)
  | _                                          =
    fields =
      | shadow_rename (Path.new "rewrite.vlt") text is Some done = done
      | _                                                        = (text.to_string!, Vec.new!)
    inner   = (~inner_rename (Path.new "rewrite.vlt") (&fields.0) true)?
    renames = fields.1
    | &inner is Some done and done.renames.iter!.any (pair -> renames.iter!.any (held -> held.0 == pair.0)) = Err (Refusal
      line: None
      reason: "a name is both a field shadow and an inner-scope shadow, and the two halves would give it two new names".to_string!)
    | inner.is_none!                                                                                        = Ok (Rewritten text: fields.0 renames: renames dropped: Vec.new! manual: Vec.new!)
    | _                                                                                                     =
      | inner is Some done =
        renames.extend done.renames
        Ok (Rewritten text: done.text renames: renames dropped: done.dropped manual: done.manual)
      | _                  = Ok $ Rewritten.default!

pub(crate) shadow_rename : &Path -> &str -> Option (String, Vec (String, String))
shadow_rename path text =
  code = crate.literate.voltaic_text path $ text.to_string!
  | (voltaic_parser.parse_source $ &code) is Ok parsed =
    mut program = parsed
    _           = crate.scope.scopes_of (&mut program) crate.scope.Reading.Flip
    planned     = renames (&mut program.items) $ code.as_str!
    | planned.0.is_empty! = None
    | _                   = Some (placed text code.as_str! $ planned.0, planned.1)
  | _                                                  = None
```

`renames` walks the items as [`scope`](../scope.vlt.md)'s `field_shadows` does, keeping
the last record it passed, and plans every member with a receiver that follows it.
`member_renames` plans one member: for each offending name, a fresh name and the spans of
its binders and of its uses. A field's name is never a bare identifier in a member unless
a binder hides it, because the parser turns every other bare field read into a read of the
receiver, so every identifier spelled like an offending name is one of its uses.
`binder_edit` keeps a punned field of a record pattern as its field and binds the new name,
`Point { x = x_local }`, and spells a record shorthand that read the old name the same
way. A loop cursor's one use is the `.next ()` the parser folded into the loop, which the
syntax tree no longer holds, so `cursor_use` finds it in the text.
The parser folds a run of guard rows testing one name into a single match, which keeps
only the first row's spelling, so `token_uses` also takes every token of the name from
the binder to the end of the member that is not a field label or a path segment. The
gate is what checks that reading: a token it should not have renamed changes the Rust.

```voltaic
type Planned = (Vec (Span, String), Vec (String, String))

renames : &mut [Item] -> &str -> Planned
renames items code =
  edits = Vec.new!
  map : Vec (String, String) = Vec.new!
  owner : Vec String = Vec.new!
  it = items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Data d                                       =
      owner = ((crate.scope.record_fields d).into_iter!.map (field -> field.text)).collect!
    | item is Item.Fn f and f.member and crate.scope.receives f =
      planned = member_renames f owner.as_slice! code $ map.as_slice!
      edits.extend planned.0
      it1 = planned.1.into_iter!
      loop
        Some pair = it1.next! else break
        | not map.contains (&pair) = map.push pair
      ()
    | item is Item.Module m                                     =
      | &mut m.items is Some nested =
        planned = renames nested code
        edits.extend planned.0
        map.extend planned.1
      ()
    | _                                                         = ()
  (edits, map)

member_renames : &mut FnDecl -> &[String] -> &str -> &[(String, String)] -> Planned
member_renames f fields code chosen =
  sites    = crate.scope.member_names f
  mentions = RefCell.new $ Vec.new!
  crate.visit.rewrite_fn f (Pass.Mentions $ &mentions)
  used = mentions.into_inner!
  taken : Vec String = fields.to_vec!
  taken.extend (sites.iter!.map (site -> site.0.clone!))
  taken.extend (used.iter!.map (mention -> mention.0.clone!))
  taken.extend (chosen.iter!.map (pair -> pair.1.clone!))
  edits = Vec.new!
  map : Vec (String, String) = Vec.new!
  it = sites.iter!
  loop
    Some site = it.next! else break
    offending = site.0 == "it" or fields.contains (&site.0)
    | site.2 == "field read" or site.2 == "field shorthand" or not offending or map.iter!.any (pair -> pair.0 == site.0) = ()
    | _                                                                                                                  =
      fresh =
        | chosen.iter!.find (pair -> pair.0 == site.0) is Some pair = pair.1.clone!
        | _                                                         = fresh_name (&site.0) $ taken.as_slice!
      taken.push fresh.clone!
      map.push (site.0.clone!, fresh.clone!)
      it1 = sites.iter!
      loop
        Some other = it1.next! else break
        | other.0 != site.0 or other.2 == "field read" = ()
        | _                                            =
          edits.push (binder_edit other $ fresh.as_str!)
          | other.2 == "loop cursor" and cursor_use code other is Some at = edits.push (at, fresh.clone!)
      it1 = used.iter!
      loop
        Some mention = it1.next! else break
        | mention.0 == site.0 = edits.push (mention.1, fresh.clone!)
      it1 = (token_uses code (&site.0) (site.1.0, f.span.1)).into_iter!
      loop
        Some at = it1.next! else break
        | not edits.iter!.any (edit -> edit.0 == at) = edits.push (at, fresh.clone!)
  (edits, map)

binder_edit : &(String, Span, &'static str) -> &str -> (Span, String)
binder_edit site fresh =
  | site.2 == "punned field" or site.2 == "field shorthand" = (site.1, format "{site.0} = {fresh}")
  | _                                                       = (site.1, fresh.to_string!)

cursor_use : &str -> &(String, Span, &'static str) -> Option Span
cursor_use code site =
  wanted = format "{site.0}.next"
  after  = (code.split_at site.1.1).1
  found  = after.find wanted.as_str!
  start  = site.1.1 + found
  Some (start, start + site.0.len!)

token_uses : &str -> &str -> Span -> Vec Span
token_uses code name within =
  | voltaic_lexer.lex code is Ok tokens =
    found          = Vec.new!
    braces : usize = 0
    at             = 0
    loop
      Some t = tokens.get at else break
      at += 1
      | t.kind == TokenKind.LBrace =
        braces += 1
      | t.kind == TokenKind.RBrace =
        braces = braces.saturating_sub 1

      | &t.kind is TokenKind.Ident text =
        | text != name or t.span.0 < within.0 or t.span.1 > within.1 = ()
        | _                                                          =
          stepped  = at > 1 and (tokens[at - 2].kind == TokenKind.Dot or tokens[at - 2].kind == TokenKind.ColonColon or tokens[at - 2].kind == TokenKind.At)
          labelled = braces > 0 and (tokens.get at).is_some_and (n -> n.kind == TokenKind.Eq)
          | not stepped and not labelled = found.push t.span
    found
  | _                                   = Vec.new!

fresh_name : &str -> &[String] -> String
fresh_name name taken = 'done
  base =
    | name == "it" = "each".to_string!
    | _            = format "{name}_local"
  | not taken.contains (&base) = base
  | _                          =
    n = 2
    loop
      numbered = format "{base}{n}"
      | not taken.contains (&numbered) =
        break 'done numbered
      n += 1
```

## The inner-shadow half

[#511](<../../../../docs/140 - 141 - What Is Implicit.md#54-the-migrator>) makes an
inner-scope `x = e` over an outer `x` assign where 3.x shadowed. Before that meaning
changes, `inner_rename` renames every such binding, with every use it reaches, so no 3.x
program has the shape any more. [`scope`](../scope.vlt.md)'s walk under `Shadows` finds
them and resolves each use to its binding, which is the whole of the work: the binder gets
`_inner` appended, a number when that is taken anywhere in the file, and so does every use
the walk resolved to it, a record shorthand `S { x }` spelled out as `S { x = x_inner }`.
A name is renamed the same way everywhere in a file, so the map stays one to one. A shadow
whose own outer binding is a shadow, an inner block rebinding a name an enclosing inner
block already shadowed, would take the same new name and still assign, so the file is
refused at that line and left to its author. With `binding_only`, the registered rewrite's
reading, only the shadows 4.0 still binds are renamed, a `mut` shape and a same-depth
rebinding of one, and a shadow is refused as nested only when the shadow it rebinds is
renamed too.

```voltaic
pub(crate) inner_rename : &Path -> &str -> bool -> Result (Option Rewritten) Refusal
inner_rename path text binding_only =
  code = crate.literate.voltaic_text path $ text.to_string!
  | (voltaic_parser.parse_source $ &code) is Ok parsed =
    program  = parsed
    mut walk = crate.scope.scopes_of (&mut program) crate.scope.Reading.Shadows
    every    = walk.found.clone!
    walk.found.retain (shadow -> not binding_only or shadow.binds)
    | walk.found.is_empty! = Ok None
    | _                    =
      starts = line_starts $ &code
      | walk.found.iter!.find (shadow -> shadow.nested and (not binding_only or shadow.over.is_some_and (at -> every[at].binds))) is Some deep = Err (Refusal
        line: Some $ line_of starts.as_slice! deep.binder.0 + 1
        reason: format "manual: `{deep.name}` is rebound in an inner block inside another inner block that already rebinds it, so one new name cannot keep both: rename one of them by hand (#511)")
      | _                                                                                                                                      =
        taken : Vec String = Vec.new!
        | voltaic_lexer.lex (&code) is Ok tokens =
          it = tokens.iter!
          loop
            Some t = it.next! else break
            | &t.kind is TokenKind.Ident name and not taken.contains name = taken.push name.clone!
          ()
        map : Vec (String, String) = Vec.new!
        edits : Vec (Span, String) = Vec.new!
        it = walk.found.iter!
        loop
          Some shadow = it.next! else break
          fresh =
            | map.iter!.find (pair -> pair.0 == shadow.name) is Some pair = pair.1.clone!
            | _                                                           =
              chosen = inner_name (&shadow.name) $ taken.as_slice!
              taken.push chosen.clone!
              map.push (shadow.name.clone!, chosen.clone!)
              chosen
          edits.push (shadow.binder, fresh.clone!)
          it1 = shadow.uses.iter!
          loop
            Some at = it1.next! else break
            edits.push (*at, fresh.clone!)
          it1 = shadow.shorthand.iter!
          loop
            Some at = it1.next! else break
            edits.push (*at, format "{shadow.name} = {fresh}")
        Ok $ Some (Rewritten
          text: placed text code.as_str! edits
          renames: map
          dropped: Vec.new!
          manual: Vec.new!)
  | _                                                  = Ok None

inner_name : &str -> &[String] -> String
inner_name name taken = 'done
  base = format "{name}_inner"
  | not taken.contains (&base) = base
  | _                          =
    n = 2
    loop
      numbered = format "{base}{n}"
      | not taken.contains (&numbered) =
        break 'done numbered
      n += 1
```

`placed` applies the edits to the original text, latest first so no edit moves another.
`line_starts` and `line_of` turn an offset in the translated code into a line and column,
and the same line and column in the original.

```voltaic
placed : &str -> &str -> Vec (Span, String) -> String
placed text code edits =
  sorted = edits
  sorted.sort_by_key (edit -> std.cmp.Reverse edit.0.0)
  sorted.dedup_by (a b -> a.0 == b.0)
  from = line_starts code
  into = line_starts text
  out  = text.to_string!
  it = sorted.into_iter!
  loop
    Some edit = it.next! else break
    at     = line_of from.as_slice! edit.0.0
    column = edit.0.0 - from[at]
    start  = into[at] + column
    out.replace_range (start..start + (edit.0.1 - edit.0.0)) edit.1.as_str!
  out

line_starts : &str -> Vec usize
line_starts text =
  starts = vec 0
  it = text.match_indices '\n'
  loop
    Some found = it.next! else break
    starts.push (found.0 + 1)
  starts

line_of : &[usize] -> usize -> usize
line_of starts offset = (starts.partition_point (s -> *s <= offset)).saturating_sub 1
```

`assigning_bindings` counts the bindings of a Voltaic text that the 4.0 reading takes for
assignments, the shadows that do not bind. A rewrite that moves statements one scope deeper,
`continue` and `return`, holds each of its edits to it: a same-depth rebinding moved under a
row would assign to the outer name instead, and no gate that only builds the file sees that
(#775).

```voltaic
pub(crate) assigning_bindings : &str -> usize
assigning_bindings text =
  | voltaic_parser.parse_source_accepting_self text is Ok parsed =
    program = parsed
    walk    = crate.scope.scopes_of (&mut program) crate.scope.Reading.Shadows
    (walk.found.iter!.filter (shadow -> not shadow.binds)).count!
  | _                                                            = 0
```

