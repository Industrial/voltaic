# State-indexed types

A record may be indexed by a state type, with members written under each state
([doc 03](<../../../docs/03 - Voltaic Surface Design.md>)). `owner_args` gives the type
arguments of the record a member belongs to, and `state_args` reads them from a state
block's header.

```voltaic
import crate.ParseError

pub(crate) owner_args : &Parser -> &[String] -> Vec String
owner_args p vars =
  out = p.member_params.clone!
  walk = vars.iter!
  loop
    Some v = walk.next! else break
    | not out.contains v = out.push v.clone!
  out

pub(crate) state_args : &Parser -> &str -> &[String] -> Option (Vec String)
state_args p header vars =
  | &p.member_owner is Some owner =
    | p.member_params.is_empty! = None
    | _                         =
      words : Vec String = (((header.split ([' ', '<', '>', ','])).filter (w -> not w.is_empty!)).map (w -> w.to_string!)).collect!
      | words.first! != Some owner = None
      | _                          =
        out : Vec String = (words.iter!.skip 1).cloned!.collect!
        walk = vars.iter!
        loop
          Some v = walk.next! else break
          | not p.member_params.contains v and not out.contains v = out.push v.clone!
        Some out
  | _                             = None
```

`refuse_state_field` refuses a field written under one state, since a field exists in every
state. `state_shape` checks the declarations: a `@states` declaration is a `data` of
nullary constructors, and a state-indexed type is one record.

```voltaic
pub(crate) refuse_state_field : &mut Parser -> &str -> ()
refuse_state_field p named =
  at = p.peek_span!
  p.r#errors.push $ ParseError.with_help Code.StateShape (format "a field under `{(crate.juxtapose.juxtaposed named)}` would exist in one state only, and a state-indexed type's fields exist in every state") "declare the field with the others, above the state blocks: a field that exists only in some states is not supported (#142)" at

pub(crate) state_shape : &mut Parser -> &DataDecl -> ()
state_shape p decl =
  carrying = decl.constructors.iter!.find (c -> c.fields != ConstructorFields.Unit)
  one_record =
    | decl.constructors.as_slice! is [only] = only.name.text == decl.name.text and record_shaped (&only.fields)
    | _                                     = decl.constructors.is_empty!
  | decl.is_states! and carrying is Some found                                          = p.r#errors.push $ ParseError.with_help Code.StateShape "a constructor of a `@states` declaration carries no fields" "each constructor is one state, lowered to a zero-sized struct, as in `@states data DoorState = Open | Closed`" found.span
  | decl.is_states! and (decl.is_newtype or decl.is_union or not decl.params.is_empty!) = p.r#errors.push $ ParseError.with_help Code.StateShape "a `@states` declaration is a `data` of nullary constructors" "write it as `@states data DoorState = Open | Closed`" decl.span
  | not decl.phantoms!.is_empty! and not one_record                                     = p.r#errors.push $ ParseError.with_help Code.StateShape "a state-indexed type is one record" "write its fields one per line under `data DoorState s => Door s`: a choice between constructors, or a tuple, has nowhere to carry the state (#142)" decl.span
  | _                                                                                   = ()

record_shaped : &ConstructorFields -> bool
record_shaped (ConstructorFields.Record _) = true
record_shaped _ = false
```
