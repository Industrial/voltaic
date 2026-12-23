# Types

`lift_type` lifts a Rust type to Voltaic's spelling, with application by juxtaposition:
paths, references, tuples, slices, arrays, `!`, `_`, and `impl` and `dyn` types with their
bounds.

```voltaic
import quote::ToTokens
import syn::{GenericArgument, PathArguments, ReturnType, Type, TypeParamBound}

pub lift_type : &syn::Type -> Result String String
lift_type ty =
  | ty is Type::Path p && p.qself.is_none () = type_path $ &p.path
  | ty is Type::Reference r                  =
    inner = (lift_type $ &r.elem)?
    lifetime =
      | &r.lifetime is Some l = format! \-> "'{l.ident} "
      | _                     = String::new ()
    shown = inner
    | r.mutability.is_some () = Ok $ format! \-> "&{lifetime}mut {shown}"
    | _                       = Ok $ format! \-> "&{lifetime}{shown}"
  | ty is Type::Slice s                      =
    inner = (lift_type $ &s.elem)?
    Ok $ format! \-> "[{inner}]"
  | ty is Type::Array a                      =
    inner = (lift_type $ &a.elem)?
    size  = (crate::expr::lift_expr $ &a.len)?
    Ok $ format! \-> "[{inner}; {size}]"
  | ty is Type::Tuple t                      =
    mut parts : Vec String = Vec::new ()
    mut it = t.elems.iter ()
    loop
      Some one = it.next () else break
      shown = (lift_type one)?
      parts.push shown
    | parts.len () == 1 = Ok $ format! \-> "({parts[0]},)"
    | _                 = Ok $ format! \-> "({(parts.join ", ")})"
  | ty is Type::Paren p                      = lift_type $ &p.elem
  | ty is Type::Infer _                      = Ok $ String::from "_"
  | ty is Type::Never _                      = Ok $ String::from "!"
  | ty is Type::ImplTrait i                  =
    shown = (bounds $ i.bounds.iter ().collect ())?
    Ok $ format! \-> "impl {shown}"
  | ty is Type::TraitObject o                =
    shown = (bounds $ o.bounds.iter ().collect ())?
    | o.dyn_token.is_some () = Ok $ format! \-> "dyn {shown}"
    | _                      = Err $ String::from "a trait object written without `dyn` has no lifted form"
  | _                                        = Err $ format! \-> "the type `{(crate::text::shorten (&ty.to_token_stream ()))}` has no lifted form yet"
```

`bounds` lifts a list of bounds and `type_path` a path with its generic arguments. `spine`
and `atom` add the parentheses a type needs in a signature and in argument position.

```voltaic
bounds : Vec (&syn::TypeParamBound) -> Result String String
bounds items =
  mut out : Vec String = Vec::new ()
  mut it = items.into_iter ()
  loop
    Some one = it.next () else break
    | one is TypeParamBound::Trait t && t.paren_token.is_none () && t.lifetimes.is_none () && t.maybe.is_none () =
      shown = (type_path $ &t.path)?
      out.push shown
    | one is TypeParamBound::Lifetime l                                                                          = out.push (format! \-> "'{l.ident}")
    | _                                                                                                          =
      return Err $ format! \-> "the bound `{(crate::text::shorten (&one.to_token_stream ()))}` has no lifted form yet"
  Ok $ out.join " + "

pub type_path : &syn::Path -> Result String String
type_path path =
  mut out = String::new ()
  | path.leading_colon.is_some () = out.push_str "::"

  mut args : Vec String = Vec::new ()
  mut named : Vec String = Vec::new ()
  mut called = String::new ()
  count = path.segments.len ()
  mut it = path.segments.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    segment = pair.1
    | pair.0 > 0 = out.push_str "::"

    out.push_str (&segment.ident.to_string ())
    | &segment.arguments is PathArguments::None                                    = ()
    | &segment.arguments is PathArguments::AngleBracketed a && pair.0 + 1 == count =
      mut each = a.args.iter ()
      loop
        Some arg = each.next () else break
        | arg is GenericArgument::Type t                               =
          shown = (lift_type t)?
          args.push (atom $ &shown)
        | arg is GenericArgument::Lifetime l                           = args.push (format! \-> "'{l.ident}")
        | arg is GenericArgument::AssocType a && a.generics.is_none () =
          shown = (lift_type $ &a.ty)?
          named.push (format! \-> "{a.ident} = {shown}")
        | _                                                            =
          return Err $ format! \-> "the type argument `{(crate::text::shorten (&arg.to_token_stream ()))}` has no lifted form yet"
    | &segment.arguments is PathArguments::Parenthesized p && pair.0 + 1 == count  =
      mut inputs : Vec String = Vec::new ()
      mut each = p.inputs.iter ()
      loop
        Some input = each.next () else break
        | input.name.is_some () || !input.attrs.is_empty () =
          return Err $ String::from "a named or attributed argument in a function trait has no lifted form yet"
        shown = (lift_type $ &input.ty)?
        inputs.push shown
      called := format! \-> "({(inputs.join ", ")})"
      | &p.output is ReturnType::Type _ result =
        shown = (lift_type result)?
        called.push_str (&format! \-> " -> {shown}")
    | _                                                                            =
      return Err $ format! \-> "the path `{(crate::text::shorten (&path.to_token_stream ()))}` has no lifted form yet"
  | !called.is_empty ()                     = Ok $ format! \-> "{out}{called}"
  | !named.is_empty () && !args.is_empty () = Err $ format! \-> "the path `{(crate::text::shorten (&path.to_token_stream ()))}` mixes type arguments and associated types, which has no lifted form yet"
  | !named.is_empty ()                      = Ok $ format! \-> "{out}<{(named.join ", ")}>"
  | args.is_empty ()                        = Ok out
  | _                                       = Ok $ format! \-> "{out} {(args.join " ")}"

pub spine : &str -> String
spine text =
  mut depth : i32 = 0
  mut last        = ' '
  mut arrow       = false
  mut it = text.chars ()
  loop
    Some c = it.next () else break
    | c == '(' || c == '[' || c == '<'      =
      depth += 1
    | c == ')' || c == ']'                  =
      depth -= 1
    | c == '>' && last == '-' && depth == 0 =
      arrow := true
    | c == '>' && last != '-'               =
      depth -= 1
    | _                                     = ()
    last := c
  | arrow = format! \-> "({text})"
  | _     = text.to_string ()

pub atom : &str -> String
atom text =
  wrapped = text.starts_with '(' && text.ends_with ')' || text.starts_with '[' && text.ends_with ']'
  | text.contains ' ' && !wrapped = format! \-> "({text})"
  | _                             = text.to_string ()
```
