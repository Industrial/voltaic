# Inferred error unions

A function with no written return type whose body can fail with more than one error type
gets an error enum generated for it, named after the function, with one variant per member
([doc 105 §2](<../../../docs/105 - 107 - Inferred Error Unions.md#2-when-a-function-gets-one>),
[§3](<../../../docs/105 - 107 - Inferred Error Unions.md#3-naming>)). This page decides
which functions get one, names it and its variants, and binds the function's open error to
it.

```voltaic
import voltaic_ast.{Item, Program}

import crate.effect.Effect
import crate.row.Row
import crate.ty.Ty
```

An `ErrorUnion` is the answer for one function: its name, the error type its result
carries, and the members when the union is generated. A single failure needs no enum, so
`members` is empty and `is_generated` false. `presented` replaces every failure in a row with
one failure of the union's type.

```voltaic
@derive Debug Clone PartialEq Eq
pub data ErrorUnion
  pub function String
  pub name     String
  pub error    Ty
  pub members  (Vec (String, Ty))
  pub span     voltaic_ast.Span

  pub is_generated : bool
  is_generated = not members.is_empty!

  pub presented : &Self -> &Row -> Row
  presented row =
    found = row.clone!
    it1 = row.effects!.into_iter!
    loop
      Some effect = it1.next! else break
      | effect.error_type!.is_some! =
        found = found.without effect
    found.join (&Row.single (Effect.Fails $ error.clone!))
```

`error_unions` looks at each top-level function with no written signature, no effect
variables and an open error in its judged result. If its row fails with one resolved error
type, that type is the union; with several, `variants_of` names a variant for each, and the
enum is named by `union_name`.

```voltaic
pub error_unions : &[crate.generate.Inferred] -> &Program -> &crate.driver.Outcome -> Vec ErrorUnion
error_unions definitions program outcome =
  found = Vec.new!
  it = definitions.iter!
  loop
    Some definition = it.next! else break
    | definition.written.is_some! or definition.owner.is_some! or not definition.row.variables!.is_empty! or not program.items.iter!.any (item -> unsigned item $ &definition.name) or (open_error $ &definition.judged outcome).is_none! = ()
    | _                                                                                                                                                                                                                                   =
      fails : Vec Ty = (definition.row.effects!.into_iter!.filter_map (e -> e.error_type!)).cloned!.collect!
      | fails.is_empty! or fails.iter!.any (t -> not t.is_resolved!) = ()
      | fails.len! == 1                                              =
        found.push (ErrorUnion
          function: definition.name.clone!
          name: fails[0].to_string!
          error: fails[0].clone!
          members: Vec.new!
          span: definition.span)
        ()
      | _                                                            =
        name = union_name $ &definition.name
        | variants_of fails.as_slice! (&name) program is Some members = found.push (ErrorUnion
          function: definition.name.clone!
          name: name.clone!
          error: Ty.named $ &name
          members: members
          span: definition.span)
  found
```

`open_error` follows a type through its arrows to the result and returns the error parameter
of a `Result` when it is still a hole.

```voltaic
pub open_error : &Ty -> Option Ty
open_error whole =
  ret = whole.clone!
  loop
    | not ret.is_arrow! =
      break
    Ty::Con {
      args,
      ..
    } = ret.clone! else break
    ret = args[1].clone!
  | ret is Ty.Con { name, args } =
    | name != "Result" or args.len! != 2 = None
    | &args[1] is Ty.Hole _              = Some $ args[1].clone!
    | _                                  = None
  | _                            = None
```

`union_name` turns `read_config` into `ReadConfigError`. `variant_name` names a member
after the last segment of its type, less an `Error` suffix, and refuses a type that is not a
plain capitalised name. `variants_of` refuses when the file already declares the union's
name, when two members would share a variant, or when a member is the union itself.

```voltaic
pub union_name : &str -> String
union_name function =
  found = String.new!
  it = function.split '_'
  loop
    Some part = it.next! else break
    mut chars = part.chars!
    | chars.next! is Some first =
      found.push first.to_ascii_uppercase!
      found.push_str chars.as_str!
  found.push_str "Error"
  found

pub variant_name : &Ty -> Option String
variant_name held =
  | held is Ty.Con { name, .. } =
    last  = (name.rsplit "::").next!
    first = last.chars!.next!
    | not first.is_ascii_uppercase! or not last.chars!.all (c -> c.is_ascii_alphanumeric! or c == '_') = None
    | last.strip_suffix "Error" is Some stem and not stem.is_empty!                                    = Some $ stem.to_string!
    | _                                                                                                = Some $ last.to_string!
  | _                           = None

variants_of : &[Ty] -> &str -> &Program -> Option (Vec (String, Ty))
variants_of fails name program =
  | declares program name = None
  | _                     =
    found : Vec (String, Ty) = Vec.new!
    'done
      it = fails.iter!
      loop
        Some held = it.next! else break
        variant = variant_name held
        | found.iter!.any (f -> f.0 == variant) or (held.to_string!.rsplit "::").next! == Some name =
          break 'done None
        found.push (variant, held.clone!)
      Some found
```

`unsigned` finds a function item with no return type, and `declares` and `declared_name`
check whether the file declares a type of a given name.

```voltaic
unsigned : &Item -> &str -> bool
unsigned (Item.Fn f) name = f.name.text == name and f.sig.ret.is_none!
unsigned _ _ = false

declares : &Program -> &str -> bool
declares program name = program.items.iter!.any (item -> declared_name item == Some name)

declared_name : &Item -> Option (&str)
declared_name (Item.Data d) = Some $ d.name.text.as_str!
declared_name (Item.Errors e) = Some $ e.name.text.as_str!
declared_name (Item.Type t) = Some $ t.name.text.as_str!
declared_name (Item.Class c) = Some $ c.name.text.as_str!
declared_name _ = None
```

`unite` reaches a fixed point: it raises rows with the unions found so far, recomputes the
unions, and stops when they no longer change, resetting the rows between rounds. A round
bound of one per definition keeps it finite.

```voltaic
pub(crate) unite : &mut [crate.generate.Inferred] -> &Program -> &crate.driver.Outcome -> &[(voltaic_ast.Span, String)] -> Vec ErrorUnion
unite definitions program solved receivers =
  initial : Vec crate.row.Row = (definitions.iter!.map (d -> d.row.clone!)).collect!
  unions = Vec.new!
  rounds = 0
  'done
    loop
      crate.raise.raise_rows definitions program solved unions.as_slice! receivers
      next = error_unions definitions program solved
      rounds += 1
      | next == unions or rounds > definitions.len! =
        break 'done next
      unions = next
      it = definitions.iter_mut!.zip initial.iter!
      loop
        Some pair = it.next! else break
        pair.0.row = pair.1.clone!
```

`bind_unions` adds a constraint unifying each function's open error with its union's type,
so the next solve writes it into the signature. The tests check the naming and which errors
are open.

```voltaic
pub(crate) bind_unions : &mut crate.store.Store -> &[crate.generate.Inferred] -> &[ErrorUnion] -> &crate.driver.Outcome -> ()
bind_unions store definitions unions solved =
  it = unions.iter!
  loop
    Some held = it.next! else break
    | definitions.iter!.find (d -> d.name == held.function and d.owner.is_none!) is Some definition and (open_error $ &definition.judged solved) is Some open = store.require (crate.constraint.Obligation.Unify left: open right: held.error.clone!) held.span crate.reason.Reason.ReturnPosition

test "a function's union is named after it"
  assert_eq (union_name "load") "LoadError"
  assert_eq (union_name "read_config") "ReadConfigError"

test "a variant is named after its member's type, less the Error suffix"
  assert_eq (variant_name $ &Ty.named "ParseError") (Some $ "Parse".to_string!)
  assert_eq (variant_name $ &Ty.named "std::num::ParseIntError") (Some $ "ParseInt".to_string!)
  assert_eq (variant_name $ &Ty.named "String") (Some $ "String".to_string!)
  assert_eq (variant_name $ &Ty.named "Error") (Some $ "Error".to_string!)
  assert_eq (variant_name $ &Ty.applied "&" (vec $ Ty.named "str")) None

test "only an unconstrained error is open"
  open = Ty.applied "Result" (vec (Ty.named "u8") (Ty.hole $ crate.variable.Variable.new 3))
  assert (open_error $ &Ty.arrow (Ty.named "u8") open).is_some!
  assert (open_error $ &Ty.applied "Result" (vec (Ty.named "u8") (Ty.named "String"))).is_none!
  assert (open_error $ &Ty.named "u8").is_none!
```
