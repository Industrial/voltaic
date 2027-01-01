# Trait implementations

A trait `impl` lifts to a class block under its type, or to a top-level instance.
`binder`, `where_text` and `type_vars` read its generics, and `rename_vars` writes its type
variables in Voltaic's lowercase. A `given` list and a `where` clause reach the Rust as
written, so a path in one would keep Rust's `::`, which Voltaic 4 refuses; such a bound has
no lifted form, and its item is kept as Rust.

```voltaic
import quote.ToTokens
import syn.spanned.Spanned
import syn.{GenericArgument, GenericParam, ImplItem, PathArguments, Type, TypeParamBound}

import crate.expr.lift_expr
import crate.item.{as_item, lift_attrs, lift_fn, past_member, visibility}
import crate.text.{Forced, Hatch, has_comment, one_line, rename_word, slice}
import crate.ty.{lift_type, type_path}

pub binder : &str -> &syn.Generics -> Result String String
binder source generics =
  | generics.params.is_empty! = Ok $ String.new!
  | _                         =
    | &generics.lt_token is Some lt =
      | &generics.gt_token is Some gt =
        text = slice source (lt.span!.byte_range!.start) (gt.span!.byte_range!.end)
        | has_comment $ &text = Err $ String.from "a comment inside a generic list has nowhere to go in the lifted form"
        | text.contains "::"  = Err $ String.from "a bound naming a path is written with `::` in a `given` list, which Voltaic 4 refuses"
        | _                   =
          shown = one_line $ &text
          Ok $ format "given {shown} "
      | _                             = Err $ String.from "a generic list with no `>`"
    | _                             = Err $ String.from "a generic list with no `<`"

pub where_text : &str -> &syn.Generics -> Result String String
where_text source generics =
  | &generics.where_clause is Some clause =
    range = clause.span!.byte_range!
    text  = slice source range.start range.end
    | has_comment $ &text = Err $ String.from "a comment inside a `where` clause has nowhere to go in the lifted form"
    | text.contains "::"  = Err $ String.from "a `where` clause naming a path is written with `::`, which Voltaic 4 refuses"
    | _                   =
      shown   = one_line $ &text
      trimmed = shown.trim_end_matches ','
      Ok $ format " {trimmed}"
  | _                                     = Ok $ String.new!

pub type_vars : &syn.Generics -> Result (Vec (String, String)) String
type_vars generics =
  | generics.where_clause.is_some! = Err $ String.from "a type with a `where` clause has no lifted form yet"
  | _                              =
    out : Vec (String, String) = Vec.new!
    it = generics.params.iter!
    loop
      Some param = it.next! else break
      pair = type_var param
      out.push pair
    Ok out

type_var : &syn.GenericParam -> Result (String, String) String
type_var param =
  | param is GenericParam.Type t =
    | not t.attrs.is_empty! or t.colon_token.is_some! or t.default.is_some! = Err $ String.from "a type parameter with a bound or a default has no lifted form yet"
    | _                                                                     =
      name = t.ident.to_string!
      | not name.chars!.all (c -> c.is_ascii_uppercase!) = Err $ String.from "a type parameter that is not written in capitals has no lifted form yet"
      | _                                                = Ok (name.clone!, name.to_lowercase!)
  | _                            = Err $ String.from "a type with a lifetime or a const parameter has no lifted form yet"

pub rename_vars : &str -> &[(String, String)] -> String
rename_vars text vars =
  out = text.to_string!
  it = vars.iter!
  loop
    Some pair = it.next! else break
    out = rename_word out (&pair.0) (&pair.1)
  out
```

`simple_args` and `head_path` read the trait and type of the head, and `impl_header` keeps
the head as text for a message.

```voltaic
simple_args : &syn.PathSegment -> Result (Vec String) String
simple_args segment =
  out : Vec String = Vec.new!
  | segment.arguments.is_empty! = Ok out
  | _                           =
    | &segment.arguments is PathArguments.AngleBracketed a =
      it = a.args.iter!
      loop
        Some arg = it.next! else break
        shown = simple_arg arg
        out.push shown
      Ok out
    | _                                                    = Err $ String.from "an impl whose head names a function trait has no lifted form yet"

simple_arg : &syn.GenericArgument -> Result String String
simple_arg arg =
  | arg is GenericArgument.Lifetime l                                                             = Ok $ format "'{l.ident}"
  | arg is GenericArgument.Type (Type.Path p) and p.qself.is_none! and p.path.get_ident!.is_some! = Ok $ p.path.to_token_stream!.to_string!
  | _                                                                                             = Err $ String.from "an impl whose head has a type argument that is not a single name has no lifted form yet"

head_path : &syn.Path -> Result (String, Vec String) String
head_path path =
  count = path.segments.len!
  | path.leading_colon.is_some!                                                                        = Err $ String.from "an impl whose head begins `::` has no lifted form yet"
  | path.segments.iter!.enumerate!.any (pair -> pair.0 + 1 < count and not pair.1.arguments.is_empty!) = Err $ String.from "an impl whose head has type arguments inside its path has no lifted form yet"
  | _                                                                                                  =
    name = String.new!
    args : Vec String = Vec.new!
    it = path.segments.iter!.enumerate!
    loop
      Some pair = it.next! else break
      | pair.0 > 0 = name.push '.'

      name.push_str (&pair.1.ident.to_string!)
      | pair.0 + 1 == count =
        args = simple_args pair.1
    Ok (name, args)

pub impl_header : &syn.ItemImpl -> String
impl_header i =
  generics = i.generics.to_token_stream!.to_string!
  target   = i.self_ty.to_token_stream!.to_string!
  named =
    | &i.trait_ is Some pair = pair.0.to_token_stream!.to_string!
    | _                      = String.new!
  format "{generics} | {named} | {target}"
```

`lift_instance` writes a top-level instance and its members, which `instance_members`
lifts: `member_fn` a method, `member_type` an associated type and `member_const` an
associated constant. `with_it` names the receiver `it` in a method's equation. A top-level
instance of a class for a type this file does not declare, with no `given`, is written with
no `instance` word, as Voltaic 4 spells it
([#530](<../../../docs/MIGRATION.md#instance-and-given-retired-523-and-where-an-instance-goes-530>));
the word stays where the window still needs it, on a `given` instance and on one for a type
the file declares that was not lifted as a `data`.

`lift_class` writes an `impl` as a class block under the `data` it belongs to, which is how
Voltaic 4 writes an instance for a type the file declares: the class and its arguments,
less the type, with `Self` for an inherent block, and the `given` bounds as a clause,
`Display a => Display` for `impl<T: Display> Display for Maybe<T>` (`constraints`). Its type
variables are written in the `data`'s lowercase. An `impl` whose type arguments are not its
type's parameters in order has no such block, and nor has one with no members or an inherent
one with bounds, which the parser does not read under a type: each stays a top-level
instance.

```voltaic
pub lift_instance : &str -> &Forced -> &syn.ItemImpl -> &[String] -> &mut Vec Hatch -> Result (Vec String) String
lift_instance source forced i types hatches =
  | i.modifiers.defaultness.is_some! or i.modifiers.polarity.is_some! = Err $ String.from "a `default` or negative impl has no lifted form yet"
  | i.unsafety.is_some!                                               = Err $ String.from "an `unsafe impl` is written in a `rust` block in Voltaic 4"
  | i.generics.where_clause.is_some!                                  = Err $ String.from "an impl with a `where` clause has no lifted form yet"
  | _                                                                 =
    bound = (~binder source $ &i.generics)?
    | i.self_ty.as_ref! is Type.Path target =
      | target.qself.is_some! = Err $ String.from "an impl for a qualified path has no lifted form yet"
      | _                     =
        found  = head_path $ &target.path
        joined = found.1.join " "
        shown_target =
          | found.1.is_empty! and not found.0.contains '.' = found.0.clone!
          | found.1.is_empty!                              = format "({found.0})"
          | _                                              = format "({found.0} {joined})"
        | i.trait_.is_none! and bound.is_empty! and i.attrs.is_empty! = Err $ String.from "an inherent impl of this shape has no lifted form yet"
        | _                                                           =
          named =
            | &i.trait_ is Some pair =
              held  = head_path $ &pair.0
              words = held.1.join " "
              | held.1.is_empty! = format "{held.0} "
              | _                = format "{held.0} {words} "
            | _                      = String.new!
          word =
            | i.trait_.is_some! and bound.is_empty! and not types.contains (&found.0) = ""
            | _                                                                       = "instance "
          out = lift_attrs source (&i.attrs) 0
          out.push (format "{word}{bound}{named}{shown_target}")
          members = instance_members source forced i true hatches
          out.extend members
          Ok out
    | _                                     = Err $ String.from "an impl for a type that is not a path has no lifted form yet"

pub lift_class : &str -> &Forced -> &syn.ItemImpl -> &[(String, String)] -> &mut Vec Hatch -> Result (Vec String) String
lift_class source forced i vars hatches =
  | i.modifiers.defaultness.is_some! or i.modifiers.polarity.is_some! or i.unsafety.is_some! or i.generics.where_clause.is_some! = Err $ String.from "this impl has no class block under its type"
  | _                                                                                                                            =
    | i.self_ty.as_ref! is Type.Path target =
      found = head_path $ &target.path
      wanted : Vec String = (vars.iter!.map (v -> v.0.clone!)).collect!
      entries = (~constraints (&i.generics) vars)?
      | found.1 != wanted or type_params (&i.generics) != wanted = Err $ String.from "an impl whose type arguments are not its type's parameters has no class block under it"
      | i.items.is_empty!                                        = Err $ String.from "a class block with no members has no spelling under its type"
      | i.trait_.is_none! and not entries.is_empty!              = Err $ String.from "a `Self` block takes no clause"
      | _                                                        =
        header =
          | &i.trait_ is Some pair =
            held = head_path $ &pair.0
            | held.1.is_empty! = held.0.clone!
            | _                = format "{held.0} {(held.1.join " ")}"
          | _                      = String.from "Self"
        lead =
          | entries.is_empty! = String.new!
          | _                 = format "{(entries.join ", ")} => "
        members = instance_members source forced i i.trait_.is_some! hatches
        out     = lift_attrs source (&i.attrs) 2
        out.push (rename_vars (&format "  {lead}{header}") vars)
        it = members.into_iter!
        loop
          Some line = it.next! else break
          | line.is_empty! = out.push line
          | _              = out.push (format "  {(rename_vars (&line) vars)}")
        Ok out
    | _                                     = Err $ String.from "an impl for a type that is not a path has no class block"

type_params : &syn.Generics -> Vec String
type_params generics = (generics.params.iter!.map param_name).collect!

param_name : &syn.GenericParam -> String
param_name (GenericParam.Type t) = t.ident.to_string!
param_name (GenericParam.Const c) = c.ident.to_string!
param_name _ = String.from "'"

constraints : &syn.Generics -> &[(String, String)] -> Result (Vec String) String
constraints generics vars =
  out : Vec String = Vec.new!
  it = generics.params.iter!
  loop
    Some param = it.next! else break
    entries = param_entries param vars
    out.extend entries
  Ok out

param_entries : &syn.GenericParam -> &[(String, String)] -> Result (Vec String) String
param_entries param vars =
  | param is GenericParam.Type t =
    | not t.attrs.is_empty! or t.default.is_some! = Err $ String.from "an attributed or defaulted parameter has no clause entry"
    | _                                           =
      low = t.ident.to_string!.to_lowercase!
      out : Vec String = Vec.new!
      each = t.bounds.iter!
      loop
        Some bound = each.next! else break
        entry = bound_entry bound (&low) vars
        out.push entry
      Ok out
  | _                            = Err $ String.from "a lifetime or const parameter has no clause entry"

bound_entry : &syn.TypeParamBound -> &str -> &[(String, String)] -> Result String String
bound_entry bound low vars =
  | bound is TypeParamBound.Trait b =
    | b.paren_token.is_some! or b.lifetimes.is_some! = Err $ String.from "a bracketed or higher-ranked bound has no clause entry"
    | _                                              =
      shown = type_path $ &b.path
      | shown.contains '<' = Err $ String.from "a bound with an associated type has no clause entry yet"
      | _                  =
        marked =
          | b.maybe.is_some! = "?"
          | _                = ""
        Ok $ format "{marked}{(rename_vars (&shown) vars)} {low}"
  | _                               = Err $ String.from "a lifetime bound has no clause entry"

instance_members : &str -> &Forced -> &syn.ItemImpl -> bool -> &mut Vec Hatch -> Result (Vec String) String
instance_members source forced i receiver hatches =
  out : Vec String = Vec.new!
  from             = i.brace_token.span.open!.byte_range!.end
  first            = true
  it = i.items.iter!
  loop
    Some held = it.next! else break
    next  = past_member source from (held.span!.byte_range!)
    lines = member_lines source forced held receiver hatches
    from  = next
    | not first = out.push String.new!

    first = false
    out.extend lines
  | has_comment $ &slice source from (i.brace_token.span.close!.byte_range!.start) = Err $ String.from "a comment between members has nowhere to go in the lifted form"
  | _                                                                              = Ok out

member_lines : &str -> &Forced -> &syn.ImplItem -> bool -> &mut Vec Hatch -> Result (Vec String) String
member_lines source forced (ImplItem.Fn f) receiver hatches = member_fn source forced f receiver hatches
member_lines source _ (ImplItem.Type t) _ _ = member_type source t
member_lines source _ (ImplItem.Const c) _ _ = member_const source c
member_lines _ _ _ _ _ = Err $ String.from "an impl holding a macro has no lifted form yet"

member_fn : &str -> &Forced -> &syn.ImplItemFn -> bool -> &mut Vec Hatch -> Result (Vec String) String
member_fn source forced f receiver hatches =
  | f.modifiers.defaultness.is_some! = Err $ String.from "a `default` member has no lifted form yet"
  | _                                =
    lines = lift_fn source forced (&as_item f) f.sig.ident.to_string! 2 true hatches
    | receiver and f.sig.receiver!.is_some! = Ok $ with_it lines
    | _                                     = Ok lines

member_type : &str -> &syn.ImplItemType -> Result (Vec String) String
member_type source t =
  | not t.generics.params.is_empty! or t.generics.where_clause.is_some! or t.modifiers.defaultness.is_some! = Err $ String.from "a generic or `default` associated type has no lifted form yet"
  | _                                                                                                       =
    out       = lift_attrs source (&t.attrs) 2
    shown_vis = visibility $ &t.vis
    shown     = lift_type $ &t.ty
    out.push (format "  {shown_vis}type {t.ident} = {shown}")
    Ok out

member_const : &str -> &syn.ImplItemConst -> Result (Vec String) String
member_const source c =
  | not c.generics.params.is_empty! or c.generics.where_clause.is_some! or c.modifiers.defaultness.is_some! = Err $ String.from "a generic or `default` associated constant has no lifted form yet"
  | _                                                                                                       =
    out       = lift_attrs source (&c.attrs) 2
    shown_vis = visibility $ &c.vis
    shown     = lift_type $ &c.ty
    value     = lift_expr $ &c.expr
    out.push (format "  {shown_vis}const {c.ident} : {shown} = {value}")
    Ok out

with_it : Vec String -> Vec String
with_it lines =
  out : Vec String = Vec.new!
  seen             = 0
  it = lines.into_iter!
  loop
    Some line = it.next! else break
    body = ((line.get (2..line.len!)).unwrap_or "").to_string!
    head = line.starts_with "  " and not body.starts_with ' ' and not body.starts_with "--" and not body.starts_with '@'
    | head =
      seen += 1

    | head and seen == 2 =
      space = (body.find ' ').unwrap_or body.len!
      name  = (body.get (0..space)).unwrap_or ""
      rest  = (body.get (space..body.len!)).unwrap_or ""
      out.push (format "  {name} it{rest}")
      ()
    | _                  = out.push line
  out
```
