# Patterns

`pattern_text` prints a pattern. `binding_pattern_text` prints the left side of a binding,
`beside_a_keyword` a pattern after a keyword, `joined` a comma-separated list,
`pattern_argument` a pattern in argument position with parentheses when it needs them,
`stands_alone` whether it does, and `record_field_text` one field of a record pattern.

```voltaic
import voltaic_ast::{Pattern, RecordPatternField}

import crate::format::dotted

pub pattern_text : &Pattern -> String
pattern_text pattern =
  | pattern is Pattern::Binding ident                       = dotted (&ident.text) ident.span
  | pattern is Pattern::Literal { text, .. }                = text.clone ()
  | pattern is Pattern::Wildcard _                          = String::from "_"
  | pattern is Pattern::Range { lo, hi, inclusive, .. }     =
    dots =
      | *inclusive = "..="
      | _          = ".."
    format! \-> "{lo}{dots}{hi}"
  | pattern is Pattern::Apply { path, args, span }          =
    mut out = dotted path (*span)
    mut it = args.into_iter ()
    loop
      Some arg = it.next () else break
      out.push ' '
      out.push_str (&pattern_argument arg)
    out
  | pattern is Pattern::Tuple { items, .. }                 =
    inner = joined items
    | items.len () == 1 = format! \-> "({inner},)"
    | _                 = format! \-> "({inner})"
  | pattern is Pattern::Slice { items, .. }                 = format! \-> "[{(joined items)}]"
  | pattern is Pattern::Record { path, fields, rest, span } =
    mut parts : Vec String = (fields.iter ().map record_field_text).collect ()
    | *rest = parts.push (String::from "..")

    | parts.is_empty () = format! \-> "{(dotted path (*span))} {{}}"
    | _                 = format! \-> "{(dotted path (*span))} {{ {(.join ", " parts)} }}"
  | pattern is Pattern::As { name, inner, .. }              = format! \-> "{name.text} @ {(beside_a_keyword inner)}"
  | pattern is Pattern::Rest _                              = String::from ".."
  | pattern is Pattern::NamedRest { name, .. }              = format! \-> "{name.text} @ .."
  | pattern is Pattern::RefBinding { name, mutable, .. }    =
    | *mutable = format! \-> "ref mut {name.text}"
    | _        = format! \-> "ref {name.text}"
  | pattern is Pattern::Or alts                             =
    printed : Vec String = (alts.iter ().map beside_a_keyword).collect ()
    printed.join " or "
  | pattern is Pattern::Receiver { binder, ty, .. }         = format! \-> "({binder.text} {(voltaic_parser::juxtaposed (&ty.text))})"
  | pattern is Pattern::Binary { fields, tail, .. }         =
    mut parts : Vec String = (fields.iter ().map (\f -> format! \-> "{(pattern_text (&f.value))}:{f.width}{(f.order.suffix ())}")).collect ()
    | tail is Some rest = parts.push (pattern_text rest)
    format! \-> "<<{(.join ", " parts)}>>"

pub(crate) binding_pattern_text : &Pattern -> usize -> String
binding_pattern_text pattern indent =
  Pattern::Record {
    path,
    fields,
    rest,
    ..
  } = pattern else return pattern_text pattern
  | fields.is_empty () =
    return pattern_text pattern
  pad = "  ".repeat $ indent + 1
  mut lines : Vec String = (fields.iter ().map (\field -> format! \-> "{pad}{(record_field_text field)},")).collect ()
  | *rest = lines.push (format! \-> "{pad}..")
  format! \-> "{path} {{\n{(.join "\n" lines)}\n{("  ".repeat indent)}}}"

pub(crate) beside_a_keyword : &Pattern -> String
beside_a_keyword pattern =
  | pattern is Pattern::Or _ = format! \-> "({(pattern_text pattern)})"
  | pattern is other         = pattern_text other

pub(crate) joined : &[Pattern] -> String
joined items =
  parts : Vec String = (items.iter ().map pattern_text).collect ()
  parts.join ", "

pub(crate) pattern_argument : &Pattern -> String
pattern_argument pattern =
  | stands_alone pattern = pattern_text pattern
  | _                    = format! \-> "({(pattern_text pattern)})"

pub(crate) stands_alone : &Pattern -> bool
stands_alone pattern =
  | pattern is Pattern::Apply { path, args, .. }                                                                                                                                                                                                    = args.is_empty () && !path.contains "::"
  | pattern is Pattern::Binding ident                                                                                                                                                                                                               = !ident.text.contains "::"
  | pattern is Pattern::Literal { .. } or Pattern::Wildcard _ or Pattern::Tuple { .. } or Pattern::Slice { .. } or Pattern::Rest _ or Pattern::NamedRest { .. } or Pattern::RefBinding { .. } or Pattern::Receiver { .. } or Pattern::Binary { .. } = true
  | pattern is Pattern::Range { .. } or Pattern::Record { .. } or Pattern::As { .. } or Pattern::Or _                                                                                                                                               = false

pub(crate) record_field_text : &RecordPatternField -> String
record_field_text field =
  | &field.pattern is Some pattern = format! \-> "{field.name.text} = {(pattern_text pattern)}"
  | &field.pattern is None         = field.name.text.clone ()
```
