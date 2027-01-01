# The round trip

`Lifted` is the result: the Voltaic text, the hatches (the places kept as Rust, each with a
reason), how many items there were and how many were kept, whether the round trip was
verified, a note when it was not, and the Rust the lifted text builds to. `Rendered` is one
attempt at rendering, with the byte regions each item occupies so a build error can be
traced back to the item that caused it.

```voltaic
import quote.ToTokens
import syn.spanned.Spanned
import syn.{Item, Type}

import crate.impls.lift_class
import crate.item.{Members, impl_type, lift_alias, lift_const, lift_data, lift_fn, lift_impl, lift_use}
import crate.text.{Forced, Hatch, escalate, gap_comments, gap_is_plain, hatch_at, item_hatch, plain_range, slice, spanned, unmark}
import crate.verify.{build, canonical, compare, respelled, tokens}

@derive Debug Clone PartialEq Eq
pub data Lifted
  pub text      String
  pub hatches   (Vec Hatch)
  pub items     usize
  pub kept      usize
  pub verified  bool
  pub note      (Option String)
  pub generated String

@derive Debug Clone PartialEq Eq
pub(crate) data Rendered
  pub(crate) text    String
  pub(crate) hatches (Vec Hatch)
  pub(crate) regions (Vec (usize, usize, usize))
  pub(crate) marks   (Vec (usize, usize, usize))
  pub(crate) kept    usize
```

`lift` lifts and verifies, `lift_with` chooses whether to verify, and `lift_as` also
chooses idiomatic output. `lift_as` renders, builds the result, and on failure narrows the
cause: a build error is traced to an idiomatic rewrite, which is withdrawn, or to an item,
which is kept as Rust; an item whose lifted form builds to different Rust is treated the
same way. It repeats until the build succeeds and every item matches, then formats the
text canonically when the formatted text still builds to the same Rust
([doc 129 §4](<../../../docs/129 - 131 - Voltaic Lift.md#4-the-round-trip>)), and runs the
post-pass, [`respelled`](verify.vlt.md), which writes the Voltaic 4 spellings that depend on
inference. The text is Voltaic 4 throughout: the build refuses a retired spelling.

```voltaic
pub lift : &str -> &Path -> Result Lifted String
lift source path = lift_as source path true false

pub lift_with : &str -> &Path -> bool -> Result Lifted String
lift_with source path verify = lift_as source path verify false

pub lift_as : &str -> &Path -> bool -> bool -> Result Lifted String
lift_as source path verify idiomatic =
  file = (syn.parse_file source).map_err (e -> format "the input does not parse as Rust: {e}")
  count = file.items.len!
  forced : Vec (Option String) = ((0..count).map (_ -> None)).collect!
  state = Forced
    idiomatic: idiomatic
    literal: Vec.new!
    plain: Vec.new!
    differ: Vec.new!
    broken: Vec.new!
    apart: Vec.new!
  settle source path verify (&file) (&mut forced) (&mut state) 1

settle : &str -> &Path -> bool -> &syn.File -> &mut Vec (Option String) -> &mut Forced -> usize -> Result Lifted String
settle source path verify file forced state round =
  outcome = attempt source path verify file forced state round
  | outcome is Some lifted = Ok lifted
  | _                      = settle source path verify file forced state $ round + 1

attempt : &str -> &Path -> bool -> &syn.File -> &mut Vec (Option String) -> &mut Forced -> usize -> Result (Option Lifted) String
attempt source path verify file forced state round =
  count    = file.items.len!
  rendered = (~render source file forced.as_slice! state)?
  | not verify   = Ok $ Some $ finish rendered count false (Some $ String.from "the round trip was not checked") ""
  | round > 4000 = Ok $ Some $ finish rendered count false (Some $ String.from "the round trip did not settle") ""
  | _            =
    built = ~build (&rendered.text) path
    | built is Err offset   =
      | narrow (&rendered.marks) offset state                           = Ok None
      | owner (&rendered.regions) offset forced.as_slice! is Some index =
        range = file.items[index].span!.byte_range!
        | not plain_range state range.start range.end and not set_apart file index state =
          forced[index] = Some $ String.from "its lifted form does not build"
          ()
        Ok None
      | _                                                               = Ok $ Some $ finish rendered count false (Some $ String.from "the lifted file does not build") ""
    | built is Ok generated =
      | syn.parse_file (&generated) is Ok emitted =
        found       = compare file (&emitted)
        mut changed = false
        it = found.0.iter!
        loop
          Some index = it.next! else break
          | forced[*index].is_some! = ()
          | _                       =
            mut moved = false
            each = (crate.verify.refine (&file.items[*index]) (&emitted)).into_iter!
            loop
              Some start = each.next! else break
              | escalate state start false =
                moved = true

            range = file.items[*index].span!.byte_range!
            | not moved and not plain_range state range.start range.end and not set_apart file (*index) state =
              forced[*index] = Some $ String.from "its lifted form does not build to the same Rust"
            changed = true

        | not changed =
          verified = found.0.is_empty! and found.1 == 0
          note =
            | verified = None
            | _        = Some $ format "{(found.0.len!)} item(s) differ and {found.1} item(s) were added by the build"
          mut done = rendered
          | verified and canonical (&done.text) (&generated) path is Some pretty =
            done.text = pretty

          | verified =
            done.text = ~respelled (&done.text) (&generated) path

          Ok $ Some $ finish done count verified note $ &generated
        | _           = Ok None
      | _                                         = Ok $ Some $ finish rendered count false (Some $ String.from "the generated Rust does not parse") ""
```

`finish` sorts the hatches into source order and builds the `Lifted`. `narrow` and `owner`
find which marked rewrite or which item a build error's offset falls in, `set_apart` takes a
trait `impl` out of its type's `data` before the round trip keeps it as Rust, and `describe`
and `type_name` name an item for a message.

```voltaic
finish : Rendered -> usize -> bool -> Option String -> &str -> Lifted
finish rendered count verified note generated =
  hatches = rendered.hatches
  hatches.sort_by_key (h -> (h.line, h.column))
  Lifted
    text: rendered.text
    hatches: hatches
    items: count
    kept: rendered.kept
    verified: verified
    note: note
    generated: generated.to_string!

narrow : &[(usize, usize, usize)] -> usize -> &mut Forced -> bool
narrow marks offset state = marks.iter!.any (held -> offset >= held.0 and offset <= held.1 and escalate state held.2 true)

owner : &[(usize, usize, usize)] -> usize -> &[Option String] -> Option usize
owner regions offset forced = (regions.iter!.find (region -> offset >= region.1 and offset < region.2 and forced[region.0].is_none!)).map (region -> region.0)

set_apart : &syn.File -> usize -> &mut Forced -> bool
set_apart file index state =
  | &file.items[index] is Item.Impl i and (impl_type i).is_none! and not state.apart.contains (&index) =
    state.apart.push index
    true
  | _                                                                                                  = false

describe : &syn.Item -> String
describe item =
  | item is Item.Fn f     = format "fn {f.sig.ident}"
  | item is Item.Struct s = format "struct {s.ident}"
  | item is Item.Enum e   = format "enum {e.ident}"
  | item is Item.Impl i   = format "impl {(i.self_ty.to_token_stream!)}"
  | item is Item.Use _    = String.from "use"
  | item is Item.Const c  = format "const {c.ident}"
  | item is Item.Type t   = format "type {t.ident}"
  | item is Item.Mod m    = format "mod {m.ident}"
  | item is Item.Trait t  = format "trait {t.ident}"
  | item is Item.Macro _  = String.from "macro"
  | _                     = String.from "item"

type_name : &syn.Item -> Option String
type_name (Item.Struct s) = Some $ s.ident.to_string!
type_name (Item.Enum e) = Some $ e.ident.to_string!
type_name _ = None
```

`render` writes every item in order, lifting each `impl` beside the type it belongs to and
keeping the forced ones and the comments between items: an inherent `impl`'s members with
its `data`, and every other `impl` of a type lifted as a `data` as a class block under it
([`lift_class`](impls.vlt.md)), unless the round trip has set it apart. `class_home` names
the `data` an `impl` belongs to with its type parameters, and `homed` the class blocks under
one. `lift_item` dispatches one item to its lifter, and `gap_text` keeps the text between two
items: its comments when it holds only comments, otherwise inline Rust.

```voltaic
render : &str -> &syn.File -> &[Option String] -> &Forced -> Result Rendered String
render source file forced stmts =
  count = file.items.len!
  lifted_impls : Vec (Option (Members, Vec Hatch)) = ((0..count).map (_ -> None)).collect!
  impl_reasons : Vec (Option String) = ((0..count).map (_ -> None)).collect!
  it = file.items.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | forced[pair.0].is_none! and pair.1 is Item.Impl i and (impl_type i).is_some! =
      mut local : Vec Hatch = Vec.new!
      outcome = ~lift_impl source stmts i (&mut local)
      | outcome is Ok held =
        lifted_impls[pair.0] = Some (held, local)
      | outcome is Err why =
        impl_reasons[pair.0] = Some why
  types : Vec String       = (file.items.iter!.filter_map type_name).collect!
  classes : Vec ClassBlock = ((0..count).map (_ -> None)).collect!
  pass = file.items.iter!.enumerate!
  loop
    Some pair = pass.next! else break
    | forced[pair.0].is_none! and not stmts.apart.contains (&pair.0) and pair.1 is Item.Impl i and (impl_type i).is_none! and class_home file i is Some home =
      mut local : Vec Hatch = Vec.new!
      outcome = ~lift_class source stmts i home.1.as_slice! (&mut local)
      | outcome is Ok lines =
        classes[pair.0] = Some (home.0, lines, local)
  absorbed : Vec bool = ((0..count).map (_ -> false)).collect!
  data_text : Vec (Option (Vec String)) = ((0..count).map (_ -> None)).collect!
  data_reasons : Vec (Option String) = ((0..count).map (_ -> None)).collect!
  data_impl : Vec (Option usize) = ((0..count).map (_ -> None)).collect!
  data_classes : Vec (Vec usize) = ((0..count).map (_ -> Vec.new!)).collect!
  lifted_types : Vec String = Vec.new!
  each = file.items.iter!.enumerate!
  loop
    Some pair = each.next! else break
    | type_name pair.1 is Some name =
      | forced[pair.0].is_some! = ()
      | _                       =
        partner = first_impl file $ &name
        homes   = homed classes.as_slice! $ &name
        blocks  = class_lines classes.as_slice! homes.as_slice!
        held =
          | partner is Some index = lifted_impls[index].as_ref!
          | _                     = None
        with_members =
          | held is Some found = ~lift_data source pair.1 (Some $ &found.0) blocks.as_slice!
          | _                  = ~lift_data source pair.1 None blocks.as_slice!
        | with_members is Ok lines and held.is_some! =
          data_text[pair.0] = Some lines
          lifted_types.push name
          | partner is Some index =
            absorbed[index] = true
            data_impl[pair.0] = Some index
        | with_members is Ok lines                   =
          data_text[pair.0] = Some lines
          lifted_types.push name
        | _                                          =
          alone = ~lift_data source pair.1 None blocks.as_slice!
          | alone is Ok lines =
            data_text[pair.0] = Some lines
            lifted_types.push name
            | partner is Some index and impl_reasons[index].is_none! =
              impl_reasons[index] = Some $ String.from "its members do not lift together with their type"
          | alone is Err why  =
            data_reasons[pair.0] = Some why

        | data_text[pair.0].is_some! =
          marked = homes.iter!
          loop
            Some at = marked.next! else break
            absorbed[*at] = true
          data_classes[pair.0] = homes

  mut out = String.new!
  hatches : Vec Hatch = Vec.new!
  regions : Vec (usize, usize, usize) = Vec.new!
  marks : Vec (usize, usize, usize) = Vec.new!
  kept = 0
  from = 0
  | file.attrs.last! is Some last =
    end   = last.span!.byte_range!.end
    block = item_hatch $ &slice source 0 end
    out.push_str (&block)
    out.push_str "\n\n"
    from = end

  walk = file.items.iter!.enumerate!
  loop
    Some pair = walk.next! else break
    index = pair.0
    item  = pair.1
    range = item.span!.byte_range!
    gap   = slice source from range.start
    from  = range.end
    out.push_str $ &gap_text (&gap)
    | absorbed[index] or constructor_import item lifted_types.as_slice! = ()
    | _                                                                 =
      start = out.len!
      mut local : Vec Hatch = Vec.new!
      outcome =
        | &forced[index] is Some why       = Err $ why.clone!
        | &data_text[index] is Some lines  = Ok $ lines.clone!
        | &data_reasons[index] is Some why = Err $ why.clone!
        | &impl_reasons[index] is Some why = Err $ why.clone!
        | lifted_impls[index].is_some!     = Err $ String.from "its type is kept in a `rust` block"
        | _                                = ~lift_item source stmts item types.as_slice! $ &mut local
      | outcome is Ok lines =
        clean = unmark (&lines) out.len!
        out.push_str (&clean.0)
        marks.extend clean.1
        hatches.extend local
      | outcome is Err why  =
        text  = spanned source item.span!
        block = item_hatch $ &text
        out.push_str (&block)
        hatches.push (hatch_at item.span! (&describe item) (&why))
        kept += 1

      | data_impl[index] is Some partner =
        regions.push (partner, start, out.len!)
        hatches.extend (impl_hatches $ &lifted_impls[partner])

      homed_here = data_classes[index].iter!
      loop
        Some at = homed_here.next! else break
        regions.push (*at, start, out.len!)
        hatches.extend (class_hatches $ &classes[*at])

      regions.push (index, start, out.len!)
      out.push_str "\n\n"

  tail = slice source from source.len!
  comments = gap_comments (&tail) 0
  | not comments.is_empty! =
    out.push_str (&comments.join "\n")
    out.push '\n'

  monadic = out.lines!.any (l -> l.ends_with " = do")
  lead =
    | monadic = crate.idiom.PRELUDE
    | _       = ""
  shift   = lead.len!
  text    = format "{lead}{(out.trim_end!)}\n"
  regions = (regions.into_iter!.map (r -> (r.0, r.1 + shift, r.2 + shift))).collect!
  marks   = (marks.into_iter!.map (m -> (m.0 + shift, m.1 + shift, m.2))).collect!
  Ok (Rendered text: text hatches: hatches marks: marks regions: regions kept: kept)

first_impl : &syn.File -> &str -> Option usize
first_impl file name = file.items.iter!.position (item -> impl_named item name)

impl_named : &syn.Item -> &str -> bool
impl_named (Item.Impl i) name = impl_type i == Some name.to_string!
impl_named _ _ = false

constructor_import : &syn.Item -> &[String] -> bool
constructor_import item types =
  shown = (tokens item).replace " " ""
  types.iter!.any (name -> shown == format "#[allow(unused_imports)]use{name}::*;")

class_home : &syn.File -> &syn.ItemImpl -> Option (String, Vec (String, String))
class_home file i =
  | i.self_ty.as_ref! is Type.Path target =
    | target.qself.is_some! or target.path.segments.len! != 1 = None
    | _                                                       =
      name  = target.path.segments[0].ident.to_string!
      found = file.items.iter!.find (item -> declares item $ &name)
      | found is Item.Struct s = (crate.impls.type_vars (&s.generics)).ok!.map (vars -> (name.clone!, vars))
      | found is Item.Enum e   = (crate.impls.type_vars (&e.generics)).ok!.map (vars -> (name.clone!, vars))
      | _                      = None
  | _                                     = None

declares : &syn.Item -> &str -> bool
declares (Item.Struct s) name = s.ident == name
declares (Item.Enum e) name = e.ident == name
declares _ _ = false

type ClassBlock = Option (String, Vec String, Vec Hatch)

homed : &[ClassBlock] -> &str -> Vec usize
homed classes name = ((0..classes.len!).filter (at -> classes[*at].as_ref!.is_some_and (held -> held.0 == name))).collect!

class_lines : &[ClassBlock] -> &[usize] -> Vec String
class_lines classes homes =
  out : Vec String = Vec.new!
  it = homes.iter!
  loop
    Some at = it.next! else break
    | &classes[*at] is Some held =
      | not out.is_empty! = out.push String.new!

      out.extend (held.1.iter!.cloned!)
  out

class_hatches : &ClassBlock -> Vec Hatch
class_hatches (Some found) = found.2.clone!
class_hatches _            = Vec.new!

lift_item : &str -> &Forced -> &syn.Item -> &[String] -> &mut Vec Hatch -> Result (Vec String) String
lift_item source stmts item types hatches =
  | item is Item.Fn f and f.modifiers.defaultness.is_none! = lift_fn source stmts f f.sig.ident.to_string! 0 false hatches
  | item is Item.Impl i                                    = crate.impls.lift_instance source stmts i types hatches
  | item is Item.Use u                                     = lift_use u
  | item is Item.Const c                                   = lift_const source c
  | item is Item.Type t                                    = lift_alias source t
  | _                                                      = Err $ format "`{(describe item)}` has no lifted form yet"

impl_hatches : &Option (Members, Vec Hatch) -> Vec Hatch
impl_hatches (Some found) = found.1.clone!
impl_hatches _            = Vec.new!

gap_text : &str -> Result String String
gap_text gap =
  | gap_is_plain gap =
    comments = gap_comments gap 0
    | comments.is_empty! = Ok $ String.new!
    | _                  = Ok $ format "{(comments.join "\n")}\n"
  | _                =
    block = item_hatch $ gap.trim!
    Ok $ format "{block}\n\n"
```
