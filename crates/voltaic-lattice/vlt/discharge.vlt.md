# Discharge

A discharge removes effects from a row. Four forms do it: an `else` fallback, a handler, `!`
(which turns failure into a panic) and reification into a value. This page says which
effects each form removes, what row is left, and which Rust shape the emitter writes for it
([doc 93 §1.3](<../../../docs/93 - 95 - Effect Rows.md#13-propagation-up-discharge-down>),
[§1.4](<../../../docs/93 - 95 - Effect Rows.md#14-else-is-not-catch-and-the-difference-is-the-whole-reversal>)).

```voltaic
import crate.effect.Effect
import crate.row.Row
```

`Discharge` names the four forms. `removes` says whether a form takes an effect away: a
handler removes only a failure that carries an error type, and every other form removes any
fallible effect. `applied` is the row left after the discharge: the effects it does not
remove, `panic` added for `Must`, and the subject's effect variables joined back in.
`lowering` picks the Rust shape: none when nothing is removed, `unwrap` for `Must`, the
reified value for `Reify`, and for a fallback or a handler a `match` when more than one
layer is removed or the fallback diverges. Otherwise a fallback with an empty row becomes
`unwrap_or`, and one with effects, like a handler, `unwrap_or_else`.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Discharge
  = Fallback
  | Handler
  | Must
  | Reify

  pub removes : &Effect -> bool
  removes effect =
    | it is Discharge.Handler = effect.error_type!.is_some!
    | _                         = effect.is_fallible!

  pub applied : &Self -> &Row -> Row
  applied subject =
    mut kept = Vec.new!
    each = subject.effects!.into_iter!
    loop
      Some e = each.next! else break
      | not it.removes e = kept.push e.clone!
    | *it == Discharge.Must = kept.push Effect.Panics
    found = Row.from_effects kept
    each = subject.variables!.into_iter!
    loop
      Some v = each.next! else break
      found = found.join (&Row.variable v.clone!)
    found

  pub lowering : &Row -> &Row -> Option Lowering
  lowering subject fallback =
    layers = (subject.effects!.iter!.filter (e -> it.removes e)).count!
    | layers == 0 = None
    | _           =
      | it is Discharge.Must     = Some Lowering.Unwrap
      | it is Discharge.Reify    = Some Lowering.Reified
      | it is Discharge.Fallback =
        | layers > 1 or fallback.holds (&Effect.Diverges) = Some Lowering.Match
        | fallback.is_empty!                              = Some Lowering.UnwrapOr
        | _                                               = Some Lowering.UnwrapOrElse
      | it is Discharge.Handler  =
        | layers > 1 or fallback.holds (&Effect.Diverges) = Some Lowering.Match
        | _                                               = Some Lowering.UnwrapOrElse
```

`Lowering` is the shape the emitter writes.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Lowering
  = UnwrapOr
  | UnwrapOrElse
  | Match
  | Unwrap
  | Reified
```
