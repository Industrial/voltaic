# Trait implementations

A trait `impl` lifts to an `instance`. `binder`, `where_text` and `type_vars` read its
generics, and `rename_vars` writes its type variables in Voltaic's lowercase.

```voltaic
import quote::ToTokens
import syn::spanned::Spanned
import syn::{GenericArgument, GenericParam, ImplItem, PathArguments, Type}

import crate::expr::lift_expr
import crate::item::{as_item, lift_attrs, lift_fn, visibility}
import crate::text::{Forced, Hatch, has_comment, one_line, rename_word, slice}
import crate::ty::lift_type

pub binder : &str -> &syn::Generics -> Result String String
binder source generics =
  | generics.params.is_empty () =
    return Ok $ String::new ()
  Some lt = &generics.lt_token else return Err $ String::from "a generic list with no `<`"
  Some gt = &generics.gt_token else return Err $ String::from "a generic list with no `>`"
  text = slice source (lt.span ().byte_range ().start) (gt.span ().byte_range ().end)
  | has_comment $ &text =
    return Err $ String::from "a comment inside a generic list has nowhere to go in the lifted form"
  shown = one_line $ &text
  Ok $ format! \-> "given {shown} "

pub where_text : &str -> &syn::Generics -> Result String String
where_text source generics =
  Some clause = &generics.where_clause else return Ok $ String::new ()
  range = clause.span ().byte_range ()
  text  = slice source range.start range.end
  | has_comment $ &text =
    return Err $ String::from "a comment inside a `where` clause has nowhere to go in the lifted form"
  shown   = one_line $ &text
  trimmed = shown.trim_end_matches ','
  Ok $ format! \-> " {trimmed}"

pub type_vars : &syn::Generics -> Result (Vec (String, String)) String
type_vars generics =
  | generics.where_clause.is_some () =
    return Err $ String::from "a type with a `where` clause has no lifted form yet"
  mut out : Vec (String, String) = Vec::new ()
  mut it = generics.params.iter ()
  loop
    Some param = it.next () else break
    GenericParam::Type t = param else return Err $ String::from "a type with a lifetime or a const parameter has no lifted form yet"
    | !t.attrs.is_empty () || t.colon_token.is_some () || t.default.is_some () =
      return Err $ String::from "a type parameter with a bound or a default has no lifted form yet"
    name = t.ident.to_string ()
    | !name.chars ().all (\c -> c.is_ascii_uppercase ()) =
      return Err $ String::from "a type parameter that is not written in capitals has no lifted form yet"
    out.push (name.clone (), name.to_lowercase ())
  Ok out

pub rename_vars : &str -> &[(String, String)] -> String
rename_vars text vars =
  mut out = text.to_string ()
  mut it = vars.iter ()
  loop
    Some pair = it.next () else break
    out := rename_word (&out) (&pair.0) (&pair.1)
  out
```

`simple_args` and `head_path` read the trait and type of the head, and `impl_header` keeps
the head as text for a message.

```voltaic
simple_args : &syn::PathSegment -> Result (Vec String) String
simple_args segment =
  mut out : Vec String = Vec::new ()
  | segment.arguments.is_empty () =
    return Ok out
  PathArguments::AngleBracketed a = &segment.arguments else return Err $ String::from "an impl whose head names a function trait has no lifted form yet"
  mut it = a.args.iter ()
  loop
    Some arg = it.next () else break
    | arg is GenericArgument::Lifetime l                                                                  = out.push (format! \-> "'{l.ident}")
    | arg is GenericArgument::Type (Type::Path p) && p.qself.is_none () && p.path.get_ident ().is_some () = out.push (p.path.to_token_stream ().to_string ())
    | _                                                                                                   =
      return Err $ String::from "an impl whose head has a type argument that is not a single name has no lifted form yet"
  Ok out

head_path : &syn::Path -> Result (String, Vec String) String
head_path path =
  | path.leading_colon.is_some () =
    return Err $ String::from "an impl whose head begins `::` has no lifted form yet"
  mut name = String::new ()
  mut args : Vec String = Vec::new ()
  count = path.segments.len ()
  mut it = path.segments.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | pair.0 > 0 = name.push_str "::"

    name.push_str (&pair.1.ident.to_string ())
    | pair.0 + 1 == count           =
      args := (simple_args pair.1)?
    | !pair.1.arguments.is_empty () =
      return Err $ String::from "an impl whose head has type arguments inside its path has no lifted form yet"
  Ok (name, args)

pub impl_header : &syn::ItemImpl -> String
impl_header i =
  generics = i.generics.to_token_stream ().to_string ()
  target   = i.self_ty.to_token_stream ().to_string ()
  named =
    | &i.trait_ is Some pair = pair.0.to_token_stream ().to_string ()
    | _                      = String::new ()
  format! \-> "{generics} | {named} | {target}"
```

`lift_instance` writes the instance and its members: `member_fn` a method,
`member_type` an associated type and `member_const` an associated constant. `with_it`
names the receiver `it` in a method's equation.

```voltaic
pub lift_instance : &str -> &Forced -> &syn::ItemImpl -> &mut Vec Hatch -> Result (Vec String) String
lift_instance source forced i hatches =
  | i.modifiers.defaultness.is_some () || i.modifiers.polarity.is_some () =
    return Err $ String::from "a `default` or negative impl has no lifted form yet"

  | i.generics.where_clause.is_some () =
    return Err $ String::from "an impl with a `where` clause has no lifted form yet"
  bound = (binder source $ &i.generics)?
  Type::Path target = i.self_ty.as_ref () else return Err $ String::from "an impl for a type that is not a path has no lifted form yet"
  | target.qself.is_some () =
    return Err $ String::from "an impl for a qualified path has no lifted form yet"
  found  = (head_path $ &target.path)?
  joined = found.1.join " "
  shown_target =
    | found.1.is_empty () && !found.0.contains "::" = found.0.clone ()
    | found.1.is_empty ()                           = format! \-> "({found.0})"
    | _                                             = format! \-> "({found.0} {joined})"
  named =
    | &i.trait_ is Some pair =
      held  = (head_path $ &pair.0)?
      words = held.1.join " "
      | held.1.is_empty () = format! \-> "{held.0} "
      | _                  = format! \-> "{held.0} {words} "
    | _                      =
      | bound.is_empty () && i.attrs.is_empty () =
        return Err $ String::from "an inherent impl of this shape has no lifted form yet"
      String::new ()
  mut out = (lift_attrs source (&i.attrs) 0)?
  word =
    | i.unsafety.is_some () = "unsafe instance"
    | _                     = "instance"
  out.push (format! \-> "{word} {bound}{named}{shown_target}")
  mut from  = i.brace_token.span.open ().byte_range ().end
  mut first = true
  mut it = i.items.iter ()
  loop
    Some held = it.next () else break
    range = held.span ().byte_range ()
    | has_comment $ &slice source from range.start =
      return Err $ String::from "a comment between members has nowhere to go in the lifted form"
    lines =
      | held is ImplItem::Fn f    = (member_fn source forced f hatches)?
      | held is ImplItem::Type t  = (member_type source t)?
      | held is ImplItem::Const c = (member_const source c)?
      | _                         =
        return Err $ String::from "an impl holding a macro has no lifted form yet"
    from := range.end
    | !first = out.push (String::new ())

    first := false
    out.extend lines
  | has_comment $ &slice source from (i.brace_token.span.close ().byte_range ().start) =
    return Err $ String::from "a comment between members has nowhere to go in the lifted form"
  Ok out

member_fn : &str -> &Forced -> &syn::ImplItemFn -> &mut Vec Hatch -> Result (Vec String) String
member_fn source forced f hatches =
  | f.modifiers.defaultness.is_some () =
    return Err $ String::from "a `default` member has no lifted form yet"
  lines = (lift_fn source forced (&as_item f) (f.sig.ident.to_string ()) 2 true hatches)?
  | f.sig.receiver ().is_some () = Ok $ with_it lines
  | _                            = Ok lines

member_type : &str -> &syn::ImplItemType -> Result (Vec String) String
member_type source t =
  | !t.generics.params.is_empty () || t.generics.where_clause.is_some () || t.modifiers.defaultness.is_some () =
    return Err $ String::from "a generic or `default` associated type has no lifted form yet"
  mut out   = (lift_attrs source (&t.attrs) 2)?
  shown_vis = (visibility $ &t.vis)?
  shown     = (lift_type $ &t.ty)?
  out.push (format! \-> "  {shown_vis}type {t.ident} = {shown}")
  Ok out

member_const : &str -> &syn::ImplItemConst -> Result (Vec String) String
member_const source c =
  | !c.generics.params.is_empty () || c.generics.where_clause.is_some () || c.modifiers.defaultness.is_some () =
    return Err $ String::from "a generic or `default` associated constant has no lifted form yet"
  mut out   = (lift_attrs source (&c.attrs) 2)?
  shown_vis = (visibility $ &c.vis)?
  shown     = (lift_type $ &c.ty)?
  value     = (lift_expr $ &c.expr)?
  out.push (format! \-> "  {shown_vis}const {c.ident} : {shown} = {value}")
  Ok out

with_it : Vec String -> Vec String
with_it lines =
  mut out : Vec String = Vec::new ()
  mut seen             = 0
  mut it = lines.into_iter ()
  loop
    Some line = it.next () else break
    body = ((line.get (2..line.len ())).unwrap_or "").to_string ()
    head = line.starts_with "  " && !body.starts_with ' ' && !body.starts_with "--" && !body.starts_with '@'
    | head =
      seen += 1

    | head && seen == 2 =
      space = (body.find ' ').unwrap_or (body.len ())
      name  = (body.get (0..space)).unwrap_or ""
      rest  = (body.get (space..body.len ())).unwrap_or ""
      out.push (format! \-> "  {name} it{rest}")
      continue
    out.push line
  out
```
