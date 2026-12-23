# Argument labels

A call may label its arguments, as in `transfer from: a to: b`. A label is checked against
the parameter names of the function it calls and then erased; it never reorders anything.
`LabelUse` records one label: the callee's name when it is a plain name, the argument's
position, the label and the argument's span.

```voltaic
@!voltaic::propagate

import voltaic_ast::{ArgLabel, Expr, FnDecl, Ident, Item, Pattern}
import voltaic_diag::Code
import voltaic_lexer::{Span, TokenKind}

import crate::ParseError

@derive Debug Clone
pub(crate) data LabelUse
  pub(crate) callee   (Option String)
  pub(crate) position usize
  pub(crate) label    Ident
  pub(crate) arg      Span
```

`argument_label` reads `name:` before an argument, outside braces and with no space before
the colon. `record_labels` collects the labels of one call, and `arg_labels` turns them into
the `ArgLabel`s the program keeps.

```voltaic
pub(crate) argument_label : &mut Parser -> Option Ident
argument_label p =
  | p.in_braces =
    return None
  TokenKind::Ident text = &p.peek ().kind else return None
  colon = (p.peek_at 1)?
  | colon.kind != TokenKind::Colon || colon.ws_before =
    return None
  label = Ident {
    text = text.clone (),
    span = p.peek_span (),
  }
  p.advance ()
  p.advance ()
  Some label

pub(crate) record_labels : &mut Parser -> &Expr -> Vec (usize, Ident, Span) -> ()
record_labels p built labelled =
  callee =
    | built is Expr::Call { callee, .. } && callee.as_ref () is Expr::Ident named = Some $ named.text.clone ()
    | _                                                                           = None
  mut it = labelled.into_iter ()
  loop
    Some one = it.next () else break
    p.labels.push (LabelUse {
      callee = callee.clone (),
      position = one.0,
      label = one.1,
      arg = one.2,
    })
  ()

pub(crate) arg_labels : &[LabelUse] -> Vec ArgLabel
arg_labels uses =
  mut found : Vec ArgLabel = (uses.iter ().map (\one -> ArgLabel {
    name = one.label.clone (),
    span = one.arg,
  })).collect ()
  found.sort_by_key (\one -> one.name.span)
  found.dedup ()
  found
```

`check_labels` runs after the whole file is parsed. `label_error` refuses a label whose
callee is not a single function defined in the file, whose parameter at that position has
no single name across the equations, or whose name differs, saying when the label names
another parameter and is merely out of order. `functions_named`, `parameter_name` and
`position_named` look the names up.

```voltaic
pub(crate) check_labels : &[Item] -> &[LabelUse] -> Vec ParseError
check_labels items uses =
  mut found           = Vec::new ()
  mut seen : Vec Span = Vec::new ()
  mut it = uses.iter ()
  loop
    Some one = it.next () else break
    | seen.contains (&one.label.span) =
      continue
    seen.push one.label.span
    | label_error items one is Some refused = found.push refused
  found

label_error : &[Item] -> &LabelUse -> Option ParseError
label_error items one =
  label = &one.label.text
  at    = (one.label.span.0, one.label.span.1 + 1)
  Some name = &one.callee else return Some $ ParseError::with_help Code::ArgumentLabel (format! \-> "`{label}:` labels an argument of a callee with no parameter names to check") "a label is checked against the parameter names of a function defined in this file and called by its name, as in `transfer from: a to: b`, and then erased. A method, a macro, a path or a computed callee has no names Voltaic can see, so drop the label" at
  mut candidates = Vec::new ()
  functions_named items name $ &mut candidates
  | candidates.len () != 1 =
    placed =
      | candidates.is_empty () = "is not defined in this file"
      | _                      = "is defined more than once in this file"
    return Some $ ParseError::with_help Code::ArgumentLabel (format! \-> "`{name}` {placed}, so the label `{label}:` cannot be checked") "a label is checked against the callee's parameter names and then erased, and Voltaic sees those names only for one function of that name defined in the same file. A label it cannot check would be a silent claim, so drop it" at
  f = candidates[0]
  Some expected = parameter_name f one.position else return Some $ ParseError::with_help Code::ArgumentLabel (format! \-> "parameter {(one.position + 1)} of `{name}` has no name, so it cannot be labelled `{label}:`") (format! \-> "a position has a name only when every equation of `{name}` binds it with the same plain identifier. A pattern, a receiver, equations that bind it differently, or an argument past the parameters the equations take cannot be labelled, so drop the label") at
  | &expected == label =
    return None

  | position_named f label is Some declared =
    return Some $ ParseError::with_help Code::ArgumentLabel (format! \-> "`{label}:` is out of order: this argument is `{name}`'s `{expected}`") (format! \-> "labels follow the declared order and never move an argument: `{label}` is parameter {(declared + 1)} of `{name}`, and parameter {(one.position + 1)} is `{expected}`. Write the arguments in the order `{name}` declares them, and label this one `{expected}:`") at
  Some $ ParseError::with_help Code::ArgumentLabel (format! \-> "`{name}` has no parameter `{label}`: this argument is `{expected}`") (format! \-> "a label is checked against the name `{name}` binds at that position and then erased. Write `{expected}:`, or drop the label") at

functions_named : &'a [Item] -> &str -> &mut Vec (&'a FnDecl) -> ()
functions_named items name found =
  mut it = items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && f.name.text == name && f.owner.is_none () && !f.member = found.push f
    | item is Item::Module m                                                       =
      | &m.items is Some inner = functions_named inner name found
    | _                                                                            = ()
  ()

parameter_name : &FnDecl -> usize -> Option String
parameter_name f position =
  mut named : Option String = None
  mut it = f.clauses.iter ()
  loop
    Some clause = it.next () else break
    held = (clause.patterns.get position)?
    Pattern::Binding id = held else return None
    | !is_plain (&id.text) =
      return None

    | &named is Some before && before != &id.text =
      return None
    named := Some $ id.text.clone ()
  named

position_named : &FnDecl -> &str -> Option usize
position_named f label =
  first = f.clauses.first ()?
  mut it = (0..first.patterns.len ()).into_iter ()
  loop
    Some at = it.next () else break
    | parameter_name f at is Some named && named == label =
      return Some at
  None

is_plain : &str -> bool
is_plain text =
  Some first = text.chars ().next () else return false
  (first.is_lowercase () || first == '_') && text != "_" && text != "self"
```
