# Argument labels, and records built with them

A call may label its arguments, as in `transfer from: a to: b`. A label is checked against
the parameter names of the function it calls and then erased; it never reorders anything.
`LabelUse` records one label: the callee's name when it is a plain name, the argument's
position, the label and the argument's span. `follows` names the unlabelled constructor
the argument before it is, when there is one, and `constructs` marks the first label of a
record construction, whose callee is the constructor.

```voltaic
import voltaic_ast.{ArgLabel, ConstructorFields, Expr, FieldInit, FnDecl, Ident, Item, Pattern}
import voltaic_diag.Code
import voltaic_lexer.{Span, TokenKind}

import crate.ParseError
import crate.expr.{postfix, prefix, starts_an_argument, unary_op}

@derive Debug Clone
pub(crate) data LabelUse
  pub(crate) callee     (Option String)
  pub(crate) position   usize
  pub(crate) label      Ident
  pub(crate) arg        Span
  pub(crate) follows    (Option String)
  pub(crate) constructs bool
```

`argument_label` reads `name:` before an argument, outside braces and with no space before
the colon. `record_labels` collects the labels of one call, and `arg_labels` turns them into
the `ArgLabel`s the program keeps; a construction's labels are field names, not argument
labels, so they are left out.

```voltaic
pub(crate) argument_label : &mut Parser -> Option Ident
argument_label p =
  | p.in_braces = None
  | _           =
    | &p.peek!.kind is TokenKind.Ident text =
      colon = p.peek_at 1
      | colon.kind != TokenKind.Colon or colon.ws_before = None
      | _                                                =
        label = Ident text: text.clone! span: p.peek_span!
        p.advance!
        p.advance!
        Some label
    | _                                     = None

pub(crate) record_labels : &mut Parser -> &Expr -> Vec (usize, Ident, Span) -> ()
record_labels p built labelled =
  callee =
    | built is Expr.Call { callee, .. } and callee.as_ref! is Expr.Ident named = Some $ named.text.clone!
    | _                                                                        = None
  args : &[Expr] =
    | built is Expr.Call { args, .. } = args.as_slice!
    | _                               = &[]
  positions : Vec usize = (labelled.iter!.map (one -> one.0)).collect!
  it = labelled.into_iter!
  loop
    Some one = it.next! else break
    follows = constructor_before args positions.as_slice! one.0
    p.labels.push (LabelUse
      callee: callee.clone!
      position: one.0
      label: one.1
      arg: one.2
      follows: follows
      constructs: false)

constructor_before : &[Expr] -> &[usize] -> usize -> Option String
constructor_before args labelled position =
  at = position
  'done
    loop
      | at == 0 =
        break 'done None
      at -= 1
      | labelled.contains (&at) = ()
      | _                       =
        built = (args.get at).and_then constructor_name
        | at + 1 == position = break 'done built
        break 'done ~built.map (_ -> String.new!)

pub(crate) arg_labels : &[LabelUse] -> Vec ArgLabel
arg_labels uses =
  found : Vec ArgLabel = ((uses.iter!.filter (one -> not one.constructs)).map (one -> ArgLabel name: one.label.clone! span: one.arg)).collect!
  found.sort_by_key (one -> one.name.span)
  found.dedup!
  found
```

A record is built like a labelled call
([doc 141 §2](<../../../docs/141 - Names, Records and Declarations.md#2-515--a-record-is-built-like-a-labelled-call>)):
a constructor, then `label: value` for every field, on one line or one per line beneath
it, with `...base` last. `Point x: 10 y: 20` is the same `Expr::Record` the braced
`Point { x = 10, y = 20 }` is, so everything after the parser reads the two alike and the
Rust is the same. `x: x` is the shorthand, as `Point { x }` is, so the Rust keeps Rust's
own shorthand.

`opens_a_labelled_record` decides it, after the head of an application: a constructor, an
`UpperCamel` name or a path ending in one, followed by a glued `name:` or the spread `...`
on the same line, or by a line break and an indented block whose first line starts with
one. A labelled
application to a capitalised head was refused before, since a constructor has no parameter
names to check a label against, so no program that built changes meaning.
`constructor_name` is the constructor's own name, the last segment of a path.

```voltaic
pub(crate) opens_a_labelled_record : &Parser -> &Expr -> bool
opens_a_labelled_record p head =
  | p.in_braces or (constructor_name head).is_none! = false
  | glued_label_at p 0                              = true
  | _                                               = p.check (&TokenKind.Newline) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Indent) and glued_label_at p 2

glued_label_at : &Parser -> usize -> bool
glued_label_at p at =
  | p.peek_at at is Some name =
    | name.kind == TokenKind.DotDotDot = true
    | _                                =
      | p.peek_at (at + 1) is Some colon =
        | name.kind is TokenKind.Ident _ = colon.kind == TokenKind.Colon and not colon.ws_before
        | _                              = false
      | _                                = false
  | _                         = false

pub(crate) constructor_name : &Expr -> Option String
constructor_name e =
  named =
    | e is Expr.Ident one                                         = one.text.clone!
    | e is Expr.Field { recv, name, .. } and is_path recv.as_ref! = name.text.clone!
    | e is Expr.Path { text, .. }                                 = ((text.rsplit "::").next!.unwrap_or "").to_string!
    | e is Expr.SelfType { .. }                                   = "Self".to_string!
    | _                                                           = String.new!
  | named.chars!.next!.is_some_and char.is_uppercase = Some named
  | _                                                = None

is_path : &Expr -> bool
is_path (Expr.Ident _) = true
is_path (Expr.Path { .. }) = true
is_path (Expr.Field { recv, .. }) = is_path $ recv.as_ref!
is_path _ = false
```

`labelled_record` reads the fields after the head. On one line each value is one operand,
as an argument is: a name, a literal, a path, a bracketed expression, a list or a call
with `!`, so anything larger takes brackets or the form below. Beneath the head, each line
is one field and its value runs to the end of the line, so a value may be a whole
expression or a construction with a block of its own. The spread `...base` comes last in
either form. A value where a label belongs, a positional field, is `VLT0146`; the word `and`
after the last field is the operator, as `&&` is, and ends the construction. The first
label is recorded so `check_labels` can refuse labels on a tuple constructor.

```voltaic
pub(crate) labelled_record : &mut Parser -> Expr -> Result Expr ParseError
labelled_record p head =
  start = head.span!.0
  mut fields = Vec.new!
  base : Option (Box Expr) = None
  'done
    | p.check (&TokenKind.Newline) =
      p.advance!
      p.advance!
      loop
        p.skip_separators!
        | p.check (&TokenKind.Dedent) or p.at_eof! =
          break

        | p.check (&TokenKind.DotDotDot) =
          p.advance!
          spread = p.value_or_ladder!
          base   = Some $ Box.new spread
          p.skip_separators!
          | not p.check (&TokenKind.Dedent) =
            break 'done Err $ spread_not_last p
          break
        Some label = argument_label p else break 'done Err $ positional_field p $ head
        value = p.value_or_ladder!
        fields.push (field_init label value)
      p.expect (&TokenKind.Dedent) "expected the record's fields to end"
    | _                            =
      loop
        | p.check (&TokenKind.DotDotDot) =
          p.advance!
          spread = label_value p
          base   = Some $ Box.new spread
          break
        Some label = argument_label p else break
        value = label_value p
        fields.push (field_init label value)
      | not p.at_statement_end! and starts_an_argument p =
        break 'done Err $ positional_field p $ head

    | fields.first! is Some first = p.labels.push (LabelUse
      callee: constructor_name $ head
      position: 0
      label: first.name.clone!
      arg: first.span
      follows: None
      constructs: true)
    Ok (Expr.Record head: (Box.new head) fields: fields base: base span: (start, p.prev_span!.1))

label_value : &mut Parser -> Result Expr ParseError
label_value p = 'done
  start = p.peek_span!.0
  | unary_op p is Some op =
    operand = label_value p
    Ok (Expr.Unary op: op operand: (Box.new operand) span: (start, p.prev_span!.1))
  | _                     =
    expr = prefix p
    loop
      | p.check (&TokenKind.Dot) and p.peek!.fresh_line =
        break 'done Ok expr

      | (postfix p expr)? is Ok grown      =
        expr = grown
      | (postfix p expr)? is Err unchanged =
        break 'done Ok unchanged

field_init : Ident -> Expr -> FieldInit
field_init label value =
  span = (label.span.0, value.span!.1)
  kept =
    | &value is Expr.Ident named and named.text == label.text = None
    | _                                                       = Some value
  FieldInit name: label value: kept span: span

positional_field : &Parser -> &Expr -> ParseError
positional_field p head =
  name = (constructor_name head).unwrap_or_default!
  ParseError.with_help Code.ConstructionShape (format "`{name}` is built with labels, so every field is written `name: value`") (format "a construction names each field: `{name} x: 1 y: 2`. On one line a field's value is one operand, so a call or an operator in it takes brackets, `x: (f a)`; or write one field per line beneath `{name}`, where a value runs to the end of its line") p.peek_span!

spread_not_last : &Parser -> ParseError
spread_not_last p = ParseError.with_help Code.ExpectedToken "a record's spread entry must be last" "`...base` supplies every field not written before it, so it closes the record: `Point x: 99 ...p`" p.peek_span!
```

`check_labels` runs after the whole file is parsed. `label_error` refuses a label whose
callee is not a single function defined in the file, whose parameter at that position has
no single name across the equations, or whose name differs, saying when the label names
another parameter and is merely out of order. A label that follows an unlabelled
constructor is `VLT0146` instead, since it was meant for that constructor and wanted
brackets, reported once for the run of labels after it (`constructor_before` finds the
constructor, and names it only for the first of the run), and so is a label on a call to
a constructor with a positional argument. `construction_error` refuses labels on a tuple
constructor defined in this file. `functions_named`, `parameter_name` and
`position_named` look the names up.

```voltaic
pub(crate) check_labels : &[Item] -> &[LabelUse] -> Vec ParseError
check_labels items uses =
  found           = Vec.new!
  seen : Vec Span = Vec.new!
  it = uses.iter!
  loop
    Some one = it.next! else break
    | seen.contains (&one.label.span) = ()
    | _                               =
      seen.push one.label.span
      | one.constructs                        =
        | construction_error items one is Some refused = found.push refused
      | label_error items one is Some refused = found.push refused
  found

construction_error : &[Item] -> &LabelUse -> Option ParseError
construction_error items one =
  name   = one.callee.clone!?
  shapes = Vec.new!
  constructors_named items (&name) $ &mut shapes
  | shapes.len! == 1 and shapes[0] is ConstructorFields.Tuple _ =
    at = (one.label.span.0, one.label.span.1 + 1)
    Some $ ParseError.with_help Code.ConstructionShape (format "`{name}` has positional fields, so it takes no labels") (format "labels name the fields of a record constructor. `{name}` is a tuple constructor, whose fields have no names: pass its fields by position, with no labels") at
  | _                                                           = None

label_error : &[Item] -> &LabelUse -> Option ParseError
label_error items one =
  refused = labelled_wrongly items one
  label   = &one.label.text
  at      = (one.label.span.0, one.label.span.1 + 1)
  | one.follows.as_deref! == Some "" = None
  | _                                =
    | &one.follows is Some built =
      callee = one.callee.clone!.unwrap_or_else (-> "the call".to_string!)
      Some $ ParseError.with_help Code.ConstructionShape (format "`{label}:` labels an argument of `{callee}`, not a field of `{built}`") (format "a label belongs to the head of its application, so an unbracketed construction gives its labels to the call around it. Bracket the construction: `{callee} ({built} {label}: …)`") at
    | _                          =
      | one.callee.as_deref!.is_some_and (name -> name.chars!.next!.is_some_and char.is_uppercase) =
        name = one.callee.clone!.unwrap_or_default!
        Some $ ParseError.with_help Code.ConstructionShape (format "`{name}` is built with labels, so every field is written `name: value`") (format "a construction names each field and has no positional ones: `{name} x: 1 y: 2`") at
      | _                                                                                          = Some refused

labelled_wrongly : &[Item] -> &LabelUse -> Option ParseError
labelled_wrongly items one =
  label = &one.label.text
  at    = (one.label.span.0, one.label.span.1 + 1)
  | &one.callee is Some name =
    candidates = Vec.new!
    functions_named items name $ &mut candidates
    | candidates.len! != 1 =
      placed =
        | candidates.is_empty! = "is not defined in this file"
        | _                    = "is defined more than once in this file"
      Some $ ParseError.with_help Code.ArgumentLabel (format "`{name}` {placed}, so the label `{label}:` cannot be checked") "a label is checked against the callee's parameter names and then erased, and Voltaic sees those names only for one function of that name defined in the same file. A label it cannot check would be a silent claim, so drop it" at
    | _                    =
      f = candidates[0]
      | parameter_name f one.position is Some expected =
        | &expected == label = None
        | _                  =
          | position_named f label is Some declared = Some $ ParseError.with_help Code.ArgumentLabel (format "`{label}:` is out of order: this argument is `{name}`'s `{expected}`") (format "labels follow the declared order and never move an argument: `{label}` is parameter {(declared + 1)} of `{name}`, and parameter {(one.position + 1)} is `{expected}`. Write the arguments in the order `{name}` declares them, and label this one `{expected}:`") at
          | _                                       = Some $ ParseError.with_help Code.ArgumentLabel (format "`{name}` has no parameter `{label}`: this argument is `{expected}`") (format "a label is checked against the name `{name}` binds at that position and then erased. Write `{expected}:`, or drop the label") at
      | _                                              = Some $ ParseError.with_help Code.ArgumentLabel (format "parameter {(one.position + 1)} of `{name}` has no name, so it cannot be labelled `{label}:`") (format "a position has a name only when every equation of `{name}` binds it with the same plain identifier. A pattern, a receiver, equations that bind it differently, or an argument past the parameters the equations take cannot be labelled, so drop the label") at
  | _                        = Some $ ParseError.with_help Code.ArgumentLabel (format "`{label}:` labels an argument of a callee with no parameter names to check") "a label is checked against the parameter names of a function defined in this file and called by its name, as in `transfer from: a to: b`, and then erased. A method, a macro, a path or a computed callee has no names Voltaic can see, so drop the label" at

constructors_named : &'a [Item] -> &str -> &mut Vec (&'a ConstructorFields) -> ()
constructors_named items name found =
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Data d   =
      each = d.constructors.iter!
      loop
        Some c = each.next! else break
        | c.name.text == name = found.push (&c.fields)
    | item is Item.Module m =
      | &m.items is Some inner = constructors_named inner name found
    | _                     = ()

functions_named : &'a [Item] -> &str -> &mut Vec (&'a FnDecl) -> ()
functions_named items name found =
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and f.name.text == name and f.owner.is_none! and not f.member = found.push f
    | item is Item.Module m                                                           =
      | &m.items is Some inner = functions_named inner name found
    | _                                                                               = ()

parameter_name : &FnDecl -> usize -> Option String
parameter_name f position =
  named : Option String = None
  'done
    it = f.clauses.iter!
    loop
      Some clause = it.next! else break
      held = clause.patterns.get position
      Pattern.Binding id = held else break 'done None
      | not is_plain (&id.text) =
        break 'done None

      | &named is Some before and before != &id.text =
        break 'done None
      named = Some $ id.text.clone!
    named

position_named : &FnDecl -> &str -> Option usize
position_named f label =
  first = f.clauses.first!
  'done
    it = (0..first.patterns.len!).into_iter!
    loop
      Some at = it.next! else break
      | parameter_name f at is Some named and named == label =
        break 'done Some at
    None

is_plain : &str -> bool
is_plain text =
  | text.chars!.next! is Some first = (first.is_lowercase! or first == '_') and text != "_" and text != "self"
  | _                               = false
```
