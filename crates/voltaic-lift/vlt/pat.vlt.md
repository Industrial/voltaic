# Patterns

`lift_pat` lifts a Rust pattern: bindings, literals, wildcards, paths, tuples, structs,
tuple structs, references, ranges, typed patterns, parentheses and alternatives. Anything
else is an error.

```voltaic
import quote::ToTokens
import syn::{Member, Pat, RangeLimits}

import crate::ty::{atom, lift_type, type_path}

pub lift_pat : &syn::Pat -> Result String String
lift_pat pat =
  | pat is Pat::Ident p && p.ident.to_string ().starts_with "__vlt_"  = Err $ String::from crate::text::RESERVED
  | pat is Pat::Ident p && p.by_ref.is_none () && p.subpat.is_none () =
    | p.mutability.is_some () = Ok $ format! \-> "mut {p.ident}"
    | _                       = Ok $ p.ident.to_string ()
  | pat is Pat::Wild _                                                = Ok $ String::from "_"
  | pat is Pat::Lit l                                                 = crate::expr::lift_lit $ &l.lit
  | pat is Pat::Path p && p.qself.is_none ()                          = type_path $ &p.path
  | pat is Pat::Paren p                                               =
    inner = (lift_pat $ &p.pat)?
    Ok $ format! \-> "({inner})"
  | pat is Pat::Reference r && r.mutability.is_none ()                =
    inner = (lift_pat $ &r.pat)?
    Ok $ format! \-> "&{(atom (&inner))}"
  | pat is Pat::Tuple t                                               =
    parts = (pats $ t.elems.iter ().collect ())?
    | parts.len () == 1 = Ok $ format! \-> "({parts[0]},)"
    | _                 = Ok $ format! \-> "({(parts.join ", ")})"
  | pat is Pat::TupleStruct t && t.qself.is_none ()                   =
    head    = (type_path $ &t.path)?
    parts   = (pats $ t.elems.iter ().collect ())?
    mut out = head
    mut it = parts.iter ()
    loop
      Some one = it.next () else break
      out.push ' '
      out.push_str (&atom one)
    Ok out
  | pat is Pat::Struct s && s.qself.is_none ()                        =
    head = (type_path $ &s.path)?
    mut fields : Vec String = Vec::new ()
    mut it = s.fields.iter ()
    loop
      Some field = it.next () else break
      name = (member $ &field.member)?
      | field.colon_token.is_none () = fields.push name
      | _                            =
        inner = (lift_pat $ &field.pat)?
        fields.push (format! \-> "{name} = {inner}")
    | s.rest.is_some () = fields.push (String::from "..")

    | fields.is_empty () = Ok $ format! \-> "{head} {{}}"
    | _                  = Ok $ format! \-> "{head} {{ {(fields.join ", ")} }}"
  | pat is Pat::Or o && o.leading_vert.is_none ()                     =
    parts = (pats $ o.cases.iter ().collect ())?
    Ok $ parts.join " or "
  | pat is Pat::Range r                                               =
    low =
      | &r.start is Some e = (crate::expr::lift_expr e)?
      | _                  = String::new ()
    high =
      | &r.end is Some e = (crate::expr::lift_expr e)?
      | _                = String::new ()
    dots =
      | &r.limits is RangeLimits::Closed _ = "..="
      | _                                  = ".."
    Ok $ format! \-> "{low}{dots}{high}"
  | pat is Pat::Type t                                                =
    inner = (lift_pat $ &t.pat)?
    shown = (lift_type $ &t.ty)?
    Ok $ format! \-> "{inner} : {shown}"
  | _                                                                 = Err $ format! \-> "the pattern `{(crate::text::shorten (&pat.to_token_stream ()))}` has no lifted form yet"
```

`pats` lifts a list and `member` a field name or position.

```voltaic
pats : Vec (&syn::Pat) -> Result (Vec String) String
pats items =
  mut out : Vec String = Vec::new ()
  mut it = items.into_iter ()
  loop
    Some one = it.next () else break
    shown = (lift_pat one)?
    out.push shown
  Ok out

pub member : &syn::Member -> Result String String
member m =
  | m is Member::Named n   = Ok $ n.to_string ()
  | m is Member::Unnamed u = Ok $ u.index.to_string ()
```
