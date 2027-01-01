# Types

`lift_type` lifts a Rust type to Voltaic's spelling, with application by juxtaposition:
paths, references, tuples, slices, arrays, `!`, `_`, and `impl` and `dyn` types with their
bounds.

```voltaic
import quote.ToTokens
import syn.{GenericArgument, PathArguments, ReturnType, Type, TypeParamBound}

pub lift_type : &syn.Type -> Result String String
lift_type ty =
  | ty is Type.Path p and p.qself.is_none! = type_path $ &p.path
  | ty is Type.Reference r                 =
    inner = lift_type $ &r.elem
    lifetime =
      | &r.lifetime is Some l = format "'{l.ident} "
      | _                     = String.new!
    shown = inner
    | r.mutability.is_some! = Ok $ format "&{lifetime}mut {shown}"
    | _                     = Ok $ format "&{lifetime}{shown}"
  | ty is Type.Slice s                     =
    inner = lift_type $ &s.elem
    Ok $ format "[{inner}]"
  | ty is Type.Array a                     =
    inner = lift_type $ &a.elem
    size  = crate.expr.lift_expr $ &a.len
    Ok $ format "[{inner}; {size}]"
  | ty is Type.Tuple t                     =
    parts : Vec String = Vec.new!
    it = t.elems.iter!
    loop
      Some one = it.next! else break
      shown = lift_type one
      parts.push shown
    | parts.len! == 1 = Ok $ format "({parts[0]},)"
    | _               = Ok $ format "({(parts.join ", ")})"
  | ty is Type.Paren p                     = lift_type $ &p.elem
  | ty is Type.Infer _                     = Ok $ String.from "_"
  | ty is Type.Never _                     = Ok $ String.from "!"
  | ty is Type.ImplTrait i                 =
    shown = bounds $ i.bounds.iter!.collect!
    Ok $ format "impl {shown}"
  | ty is Type.TraitObject o               =
    shown = bounds $ o.bounds.iter!.collect!
    | o.dyn_token.is_some! = Ok $ format "dyn {shown}"
    | _                    = Err $ String.from "a trait object written without `dyn` has no lifted form"
  | _                                      = Err $ format "the type `{(crate.text.shorten (&ty.to_token_stream!))}` has no lifted form yet"
```

`bounds` lifts a list of bounds and `type_path` a path with its generic arguments, its
segments joined by `.`, the only path separator in Voltaic 4
([#512](<../../../docs/MIGRATION.md#dotted-paths-512>)); a path from the crate root, `::std`,
has no 4.0 spelling. A function trait's arguments are an arrow after the trait's name,
`impl Fn (u32 -> u32)` for `impl Fn(u32) -> u32`, curried when it takes several
([#525](<../../../docs/MIGRATION.md#function-types-are-arrows-525>)). `spine` and `atom` add
the parentheses a type needs in a signature and in argument position.

```voltaic
bounds : Vec (&syn.TypeParamBound) -> Result String String
bounds items =
  out : Vec String = Vec.new!
  it = items.into_iter!
  loop
    Some one = it.next! else break
    shown = lift_bound one
    out.push shown
  Ok $ out.join " + "

lift_bound : &syn.TypeParamBound -> Result String String
lift_bound one =
  | one is TypeParamBound.Trait t and t.paren_token.is_none! and t.lifetimes.is_none! and t.maybe.is_none! = type_path $ &t.path
  | one is TypeParamBound.Lifetime l                                                                       = Ok $ format "'{l.ident}"
  | _                                                                                                      = Err $ format "the bound `{(crate.text.shorten (&one.to_token_stream!))}` has no lifted form yet"

pub type_path : &syn.Path -> Result String String
type_path path =
  out = String.new!
  | path.leading_colon.is_some! = Err $ String.from "a path from the crate root, `::name`, has no Voltaic 4 spelling"
  | _                           =
    args : Vec String = Vec.new!
    named : Vec String = Vec.new!
    called = String.new!
    count = path.segments.len!
    it = path.segments.iter!.enumerate!
    loop
      Some pair = it.next! else break
      segment = pair.1
      | pair.0 > 0 = out.push '.'

      out.push_str (&segment.ident.to_string!)
      step : Result () String =
        | &segment.arguments is PathArguments.None                                     = Ok ()
        | &segment.arguments is PathArguments.AngleBracketed a and pair.0 + 1 == count =
          each = a.args.iter!
          loop
            Some arg = each.next! else break
            lifted = generic_argument arg
            | lifted.0 = named.push lifted.1
            | _        = args.push lifted.1
          Ok ()
        | &segment.arguments is PathArguments.Parenthesized p and pair.0 + 1 == count  =
          mut inputs : Vec String = Vec.new!
          each = p.inputs.iter!
          loop
            Some input = each.next! else break
            shown : Result String String =
              | input.name.is_some! or not input.attrs.is_empty! = Err $ String.from "a named or attributed argument in a function trait has no lifted form yet"
              | _                                                = ~lift_type $ &input.ty
            inputs.push shown?
          result =
            | &p.output is ReturnType.Type _ result = lift_type result
            | _                                     = String.from "()"
          | inputs.is_empty! = inputs.push (String.from "()")
          inputs.push result
          called = format " ({(inputs.join " -> ")})"
          Ok ()
        | _                                                                            = Err $ format "the path `{(crate.text.shorten (&path.to_token_stream!))}` has no lifted form yet"
      step?
    | not called.is_empty!                       = Ok $ format "{out}{called}"
    | not named.is_empty! and not args.is_empty! = Err $ format "the path `{(crate.text.shorten (&path.to_token_stream!))}` mixes type arguments and associated types, which has no lifted form yet"
    | not named.is_empty!                        = Ok $ format "{out}<{(named.join ", ")}>"
    | args.is_empty!                             = Ok out
    | _                                          = Ok $ format "{out} {(args.join " ")}"

generic_argument : &GenericArgument -> Result (bool, String) String
generic_argument arg =
  | arg is GenericArgument.Type t                              =
    shown = lift_type t
    Ok (false, atom $ &shown)
  | arg is GenericArgument.Lifetime l                          = Ok (false, format "'{l.ident}")
  | arg is GenericArgument.AssocType a and a.generics.is_none! =
    shown = lift_type $ &a.ty
    Ok (true, format "{a.ident} = {shown}")
  | _                                                          = Err $ format "the type argument `{(crate.text.shorten (&arg.to_token_stream!))}` has no lifted form yet"

pub spine : &str -> String
spine text =
  depth : i32 = 0
  last        = ' '
  arrow       = false
  it = text.chars!
  loop
    Some c = it.next! else break
    | c == '(' or c == '[' or c == '<'        =
      depth += 1
    | c == ')' or c == ']'                    =
      depth -= 1
    | c == '>' and last == '-' and depth == 0 =
      arrow = true
    | c == '>' and last != '-'                =
      depth -= 1
    | _                                       = ()
    last = c
  bound = (text.starts_with "impl " or text.starts_with "dyn ") and text.contains " ("
  | arrow or bound = format "({text})"
  | _              = text.to_string!

pub atom : &str -> String
atom text =
  wrapped = text.starts_with '(' and text.ends_with ')' or text.starts_with '[' and text.ends_with ']'
  | text.contains ' ' and not wrapped = format "({text})"
  | _                                 = text.to_string!
```
