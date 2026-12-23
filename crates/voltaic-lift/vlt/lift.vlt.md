# The round trip

`Lifted` is the result: the Voltaic text, the hatches (the places kept as Rust, each with a
reason), how many items there were and how many were kept, whether the round trip was
verified, a note when it was not, and the Rust the lifted text builds to. `Rendered` is one
attempt at rendering, with the byte regions each item occupies so a build error can be
traced back to the item that caused it.

```voltaic
import quote::ToTokens
import syn::Item
import syn::spanned::Spanned

import crate::item::{Members, impl_type, lift_alias, lift_const, lift_data, lift_fn, lift_impl, lift_use}
import crate::text::{Forced, Hatch, escalate, gap_comments, gap_is_plain, hatch_at, item_hatch, plain_range, slice, spanned, unmark}
import crate::verify::{build, canonical, compare, tokens}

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
([doc 129 §4](<../../../docs/129 - 131 - Voltaic Lift.md#4-the-round-trip>)).

```voltaic
pub lift : &str -> &Path -> Result Lifted String
lift source path = lift_as source path true false

pub lift_with : &str -> &Path -> bool -> Result Lifted String
lift_with source path verify = lift_as source path verify false

pub lift_as : &str -> &Path -> bool -> bool -> Result Lifted String
lift_as source path verify idiomatic =
  file = ((syn::parse_file source).map_err (\e -> format! \-> "the input does not parse as Rust: {e}"))?
  count = file.items.len ()
  mut forced : Vec (Option String) = ((0..count).map (\_ -> None)).collect ()
  mut round = 0
  mut state = Forced {
    idiomatic,
    literal = Vec::new (),
    plain = Vec::new (),
    differ = Vec::new (),
    broken = Vec::new (),
  }
  loop
    rendered = (render source (&file) (forced.as_slice ()) $ &state)?
    round += 1
    | !verify =
      return Ok $ finish rendered count false (Some $ String::from "the round trip was not checked") ""

    | round > 4000 =
      return Ok $ finish rendered count false (Some $ String::from "the round trip did not settle") ""
    built = build (&rendered.text) path
    | built is Err offset =
      | narrow (&rendered.marks) offset $ &mut state =
        continue
      Some index = owner (&rendered.regions) offset $ forced.as_slice () else return Ok $ finish rendered count false (Some $ String::from "the lifted file does not build") ""
      range = file.items[index].span ().byte_range ()
      | plain_range (&mut state) range.start range.end =
        continue
      forced[index] := Some $ String::from "its lifted form does not build"
      continue

    Ok generated = built else return Ok $ finish rendered count false None ""
    Ok emitted = syn::parse_file $ &generated else return Ok $ finish rendered count false (Some $ String::from "the generated Rust does not parse") ""
    found       = compare (&file) (&emitted)
    mut changed = false
    mut it = found.0.iter ()
    loop
      Some index = it.next () else break
      | forced[*index].is_some () = continue

      mut moved = false
      mut each = (crate::verify::refine (&file.items[*index]) (&emitted)).into_iter ()
      loop
        Some start = each.next () else break
        | escalate (&mut state) start false =
          moved := true

      range = file.items[*index].span ().byte_range ()
      | !moved && !plain_range (&mut state) range.start range.end =
        forced[*index] := Some $ String::from "its lifted form does not build to the same Rust"
      changed := true

    | !changed =
      verified = found.0.is_empty () && found.1 == 0
      note =
        | verified = None
        | _        = Some $ format! \-> "{(found.0.len ())} item(s) differ and {found.1} item(s) were added by the build"
      mut done = rendered
      | verified && canonical (&done.text) (&generated) path is Some pretty =
        done.text := pretty

      return Ok $ finish done count verified note $ &generated
```

`finish` sorts the hatches into source order and builds the `Lifted`. `narrow` and `owner`
find which marked rewrite or which item a build error's offset falls in, and `describe`
and `type_name` name an item for a message.

```voltaic
finish : Rendered -> usize -> bool -> Option String -> &str -> Lifted
finish rendered count verified note generated =
  mut hatches = rendered.hatches
  hatches.sort_by_key (\h -> (h.line, h.column))
  Lifted {
    text = rendered.text,
    hatches,
    items = count,
    kept = rendered.kept,
    verified,
    note,
    generated = generated.to_string (),
  }

narrow : &[(usize, usize, usize)] -> usize -> &mut Forced -> bool
narrow marks offset state =
  mut it = marks.iter ()
  loop
    Some held = it.next () else break
    | offset >= held.0 && offset <= held.1 && escalate state held.2 true =
      return true

  false

owner : &[(usize, usize, usize)] -> usize -> &[Option String] -> Option usize
owner regions offset forced =
  mut it = regions.iter ()
  loop
    Some region = it.next () else break
    | offset >= region.1 && offset < region.2 && forced[region.0].is_none () =
      return Some region.0

  None

describe : &syn::Item -> String
describe item =
  | item is Item::Fn f     = format! \-> "fn {f.sig.ident}"
  | item is Item::Struct s = format! \-> "struct {s.ident}"
  | item is Item::Enum e   = format! \-> "enum {e.ident}"
  | item is Item::Impl i   = format! \-> "impl {(i.self_ty.to_token_stream ())}"
  | item is Item::Use _    = String::from "use"
  | item is Item::Const c  = format! \-> "const {c.ident}"
  | item is Item::Type t   = format! \-> "type {t.ident}"
  | item is Item::Mod m    = format! \-> "mod {m.ident}"
  | item is Item::Trait t  = format! \-> "trait {t.ident}"
  | item is Item::Macro _  = String::from "macro"
  | _                      = String::from "item"

type_name : &syn::Item -> Option String
type_name (Item::Struct s) = Some $ s.ident.to_string ()
type_name (Item::Enum e) = Some $ e.ident.to_string ()
type_name _ = None
```

`render` writes every item in order, lifting each `impl` beside the type it belongs to and
keeping the forced ones and the comments between items. `lift_item` dispatches one item to
its lifter, and `gap_text` keeps the text between two items: its comments when it holds
only comments, otherwise inline Rust.

```voltaic
render : &str -> &syn::File -> &[Option String] -> &Forced -> Result Rendered String
render source file forced stmts =
  count = file.items.len ()
  mut lifted_impls : Vec (Option (Members, Vec Hatch)) = ((0..count).map (\_ -> None)).collect ()
  mut impl_reasons : Vec (Option String) = ((0..count).map (\_ -> None)).collect ()
  mut it = file.items.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | forced[pair.0].is_none () && pair.1 is Item::Impl i && (impl_type i).is_some () =
      mut local : Vec Hatch = Vec::new ()
      outcome = lift_impl source stmts i (&mut local)
      | outcome is Ok held = lifted_impls[pair.0] := Some (held, local)
      | outcome is Err why = impl_reasons[pair.0] := Some why

  mut absorbed : Vec bool = ((0..count).map (\_ -> false)).collect ()
  mut data_text : Vec (Option (Vec String)) = ((0..count).map (\_ -> None)).collect ()
  mut data_reasons : Vec (Option String)    = ((0..count).map (\_ -> None)).collect ()
  mut data_impl : Vec (Option usize)        = ((0..count).map (\_ -> None)).collect ()
  mut lifted_types : Vec String             = Vec::new ()
  mut each = file.items.iter ().enumerate ()
  loop
    Some pair = each.next () else break
    Some name = type_name pair.1 else continue
    | forced[pair.0].is_some () = continue
    partner = first_impl file $ &name
    held =
      | partner is Some index = lifted_impls[index].as_ref ()
      | _                     = None
    with_members =
      | held is Some found = lift_data source pair.1 (Some $ &found.0)
      | _                  = lift_data source pair.1 None
    | with_members is Ok lines && held.is_some () =
      data_text[pair.0] := Some lines
      lifted_types.push name
      Some index = partner else continue
      absorbed[index] := true
      data_impl[pair.0] := Some index
    | with_members is Ok lines                    =
      data_text[pair.0] := Some lines
      lifted_types.push name
    | _                                           =
      alone = lift_data source pair.1 None
      | alone is Ok lines =
        data_text[pair.0] := Some lines
        lifted_types.push name
        | partner is Some index && impl_reasons[index].is_none () =
          impl_reasons[index] := Some $ String::from "its members do not lift together with their type"
      | alone is Err why  = data_reasons[pair.0] := Some why

  mut out = String::new ()
  mut hatches : Vec Hatch = Vec::new ()
  mut regions : Vec (usize, usize, usize) = Vec::new ()
  mut marks : Vec (usize, usize, usize) = Vec::new ()
  mut kept = 0
  mut from = 0
  | file.attrs.last () is Some last =
    end   = last.span ().byte_range ().end
    block = item_hatch $ &slice source 0 end
    out.push_str (&block)
    out.push_str "\n\n"
    from := end

  mut walk = file.items.iter ().enumerate ()
  loop
    Some pair = walk.next () else break
    index = pair.0
    item  = pair.1
    range = item.span ().byte_range ()
    gap   = slice source from range.start
    from := range.end
    out.push_str (&(gap_text $ &gap)?)
    | absorbed[index] =
      continue

    | constructor_import item $ lifted_types.as_slice () =
      continue

    start = out.len ()
    mut local : Vec Hatch = Vec::new ()
    outcome =
      | &forced[index] is Some why       = Err $ why.clone ()
      | &data_text[index] is Some lines  = Ok $ lines.clone ()
      | &data_reasons[index] is Some why = Err $ why.clone ()
      | &impl_reasons[index] is Some why = Err $ why.clone ()
      | lifted_impls[index].is_some ()   = Err $ String::from "its type is kept in a `rust` block"
      | _                                = lift_item source stmts item $ &mut local
    | outcome is Ok lines =
      clean = unmark (&lines) (out.len ())
      out.push_str (&clean.0)
      marks.extend clean.1
      hatches.extend local
    | outcome is Err why  =
      text  = spanned source (item.span ())
      block = item_hatch $ &text
      out.push_str (&block)
      hatches.push (hatch_at (item.span ()) (&describe item) (&why))
      kept += 1

    | data_impl[index] is Some partner =
      regions.push (partner, start, out.len ())
      hatches.extend (impl_hatches $ &lifted_impls[partner])

    regions.push (index, start, out.len ())
    out.push_str "\n\n"

  tail = slice source from (source.len ())
  comments = gap_comments (&tail) 0
  | !comments.is_empty () =
    out.push_str (&comments.join "\n")
    out.push '\n'

  monadic = out.lines ().any (\l -> l.ends_with " = do")
  lead =
    | monadic = crate::idiom::PRELUDE
    | _       = ""
  shift = lead.len ()
  text  = format! \-> "{lead}{(out.trim_end ())}\n"
  regions := (regions.into_iter ().map (\r -> (r.0, r.1 + shift, r.2 + shift))).collect ()
  marks := (marks.into_iter ().map (\m -> (m.0 + shift, m.1 + shift, m.2))).collect ()
  Ok (Rendered {
    text,
    hatches,
    marks,
    regions,
    kept,
  })

first_impl : &syn::File -> &str -> Option usize
first_impl file name =
  mut it = file.items.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | pair.1 is Item::Impl i && impl_type i == Some (name.to_string ()) =
      return Some pair.0

  None

constructor_import : &syn::Item -> &[String] -> bool
constructor_import item types =
  shown = (tokens item).replace " " ""
  mut it = types.iter ()
  loop
    Some name = it.next () else break
    | shown == (format! \-> "#[allow(unused_imports)]use{name}::*;") =
      return true

  false

lift_item : &str -> &Forced -> &syn::Item -> &mut Vec Hatch -> Result (Vec String) String
lift_item source stmts item hatches =
  | item is Item::Fn f && f.modifiers.defaultness.is_none () = lift_fn source stmts f (f.sig.ident.to_string ()) 0 false hatches
  | item is Item::Impl i                                     = crate::impls::lift_instance source stmts i hatches
  | item is Item::Use u                                      = lift_use u
  | item is Item::Const c                                    = lift_const source c
  | item is Item::Type t                                     = lift_alias source t
  | _                                                        = Err $ format! \-> "`{(describe item)}` has no lifted form yet"

impl_hatches : &Option (Members, Vec Hatch) -> Vec Hatch
impl_hatches (Some found) = found.1.clone ()
impl_hatches _            = Vec::new ()

gap_text : &str -> Result String String
gap_text gap =
  | gap_is_plain gap =
    comments = gap_comments gap 0
    | comments.is_empty () = Ok $ String::new ()
    | _                    = Ok $ format! \-> "{(comments.join "\n")}\n"
  | _                =
    block = item_hatch $ gap.trim ()
    Ok $ format! \-> "{block}\n\n"
```
