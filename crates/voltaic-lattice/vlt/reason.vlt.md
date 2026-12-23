# Why a constraint exists

Every constraint in the store carries a `Reason`: the syntactic fact that produced it.
When unification fails, the reasons along the chain are what the diagnostic prints, so a
user sees the use that forced a type rather than only the clash
([doc 92 §1.3](<../../../docs/92 - 94 - The Lattice Crate.md#13-provenance-is-a-correctness-requirement-not-a-debug-feature>)).

```voltaic
import std::string::String
```

A reason is one of a closed set of sites: a parameter's use, a field read, a callee or a
numbered argument, a literal, an equation's body, a guard, a return, an ascription, a
class requirement, a discharge, a collection's element, a constructor's payload, a
record field's value, or a dependency's method call. `label` is the phrase each prints
as; `phrasing` refines a call argument's to name the argument counting from one; and
`argument_index` reads the index back out of `CallArgument`.

```voltaic
@derive Debug Clone Copy PartialEq Eq Hash
pub data Reason
  = ParameterUse
  | FieldAccess
  | CallCallee
  | CallArgument u32
  | LiteralKind
  | EquationBody
  | GuardCondition
  | ReturnPosition
  | Ascribed
  | ClassRequirement
  | Discharged
  | ElementOf
  | PayloadOf
  | FieldValue
  | MethodCall

  pub label : Self -> &'static str
  label =
    | it is ParameterUse     = "a parameter is used here"
    | it is FieldAccess      = "a field is read here"
    | it is CallCallee       = "this is called"
    | it is CallArgument _   = "passed as an argument here"
    | it is LiteralKind      = "this literal fixes the type"
    | it is EquationBody     = "an equation's body returns this"
    | it is GuardCondition   = "a guard must be a bool"
    | it is ReturnPosition   = "returned from here"
    | it is Ascribed         = "pinned by an ascription"
    | it is ClassRequirement = "required by a class"
    | it is Discharged       = "an effect is discharged here"
    | it is ElementOf        = "an element of this collection"
    | it is PayloadOf        = "a constructor pattern binds its payload here"
    | it is FieldValue       = "a record's field is given here"
    | it is MethodCall       = "a dependency's method is called here"

  pub phrasing : Self -> String
  phrasing =
    | it is CallArgument n = format! \-> "passed as argument {n + 1} here"
    | _                      = it.label ().to_string ()

  pub argument_index : Self -> Option u32
  argument_index =
    | it is CallArgument n = Some n
    | _                      = None

test "every reason has a label"
  reasons = [ParameterUse, FieldAccess, CallCallee, CallArgument 0, LiteralKind, EquationBody, GuardCondition, ReturnPosition, Ascribed, ClassRequirement, Discharged, ElementOf, PayloadOf, FieldValue, MethodCall]
  mut it = reasons.into_iter ()
  loop
    Some r = it.next () else break
    assert! \-> !r.label ().is_empty () \-> "{r | ?} has no label"

test "a call argument's phrasing names which argument, counting from one"
  assert_eq! \-> (CallArgument 0).phrasing () \-> "passed as argument 1 here"
  assert_eq! \-> (CallArgument 2).phrasing () \-> "passed as argument 3 here"

test "every other reason's phrasing is its label"
  mut it = [ParameterUse, FieldAccess, CallCallee, LiteralKind, EquationBody, GuardCondition, ReturnPosition, Ascribed, ClassRequirement, Discharged, ElementOf, PayloadOf, FieldValue, MethodCall].into_iter ()
  loop
    Some r = it.next () else break
    assert_eq! \-> r.phrasing () \-> r.label () \-> "{r | ?}"

test "only a call argument carries an index"
  assert_eq! \-> (CallArgument 2).argument_index () \-> Some 2
  assert_eq! \-> ParameterUse.argument_index () \-> None
```

