# `where` groups and predicates

A function's equation may end in a `where` group of local bindings and functions, emitted
in dependency order ([doc 55](<../../../docs/55 - 61 - Where Independence.md>)).
`where_entry_is_a_function` tells a local function from a binding by what follows its name.

```voltaic
import voltaic_ast.where_cycle

import crate.ParseError
import crate.block.stmt
import crate.expr.parse_expr
import crate.signature.can_end_a_type
import crate.token.token_text

pub(crate) where_entry_is_a_function : &Parser -> bool
where_entry_is_a_function p =
  named =
    | p.peek!.kind is TokenKind.Ident _ = true
    | _                                 = false
  | not named = false
  | _         =
    | p.peek_at 1 is Some next =
      | &next.kind is TokenKind.Colon                  = not p.reaches_a_binding_eq!
      | &next.kind is TokenKind.Eq or TokenKind.LBrace = false
      | _                                              = p.reaches_a_binding_eq!
    | _                        = p.reaches_a_binding_eq!
```

`where_group` checks a group: an entry is a binding or a function, may not shadow a
parameter, and the entries may not depend on each other in a cycle.

```voltaic
pub(crate) where_group : &[Stmt] -> &[Pattern] -> Result () ParseError
where_group entries params =
  bound : Vec String = (params.iter!.flat_map Pattern.binders).collect!
  'done
    it = entries.into_iter!
    loop
      Some entry = it.next! else break
      | &entry.expr is Expr.Item { .. } = ()
      | &entry.expr is Expr.Binding b   =
        it1 = b.pattern.binders!.into_iter!
        loop
          Some name = it1.next! else break
          | bound.contains (&name) =
            message = format "`{name}` is already a parameter of this equation, and a `where` entry may not shadow one"
            break 'done Err $ ParseError.with_help Code.WhereGroupShape message "a `where` group is sorted into dependency order, so a name that means the parameter in one entry and the local in another would depend on where the sort put them — rename the local" b.span
      | &entry.expr is other            =
        break 'done Err $ ParseError.with_help Code.WhereGroupShape "a `where` entry defines a name, so it is a binding or a function declaration and nothing else" "an expression evaluated for its effect belongs in the body: a `where` group is a set of definitions and is emitted in dependency order, so an entry with an effect has no position to be emitted at" other.span!
    | where_cycle entries is Some names =
      joined  = names.join ", "
      message = format "these `where` bindings depend on each other in a cycle: {joined}"
      blame   = (entries.iter!.find (e -> e.where_entry_name!.is_some_and (binder -> names.contains (&binder)))).map_or (0, 0) (e -> e.span)
      Err $ ParseError.with_help Code.WhereGroupShape message "Rust `let` bindings are evaluated in order, so a cycle among values has no order to emit. Haskell accepts this and diverges; give one of them a parameter, which makes it a nested function and lets the cycle be recursion" blame
    | _                                 = Ok ()
```

`where_locals` reads an indented `where` after an equation, and `where_body` its entries.

```voltaic
pub(super) where_locals : &[Pattern] -> &mut Parser -> Result (Vec Stmt) ParseError
where_locals params p =
  opens = p.check (&TokenKind.Indent) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Kw Keyword.Where)
  | not opens = Ok $ Vec.new!
  | _         =
    p.advance!
    ~where_body params p

pub(super) where_body : &[Pattern] -> &mut Parser -> Result (Vec Stmt) ParseError
where_body params p =
  p.advance!
  (p.newline_with_trailing "expected a line break after `where`")?
  (p.expect_with Code.EmptyBody (&TokenKind.Indent) "expected indented `where` bindings")?
  mut locals = Vec.new!
  loop
    p.skip_separators!
    | p.check (&TokenKind.Dedent) or p.at_eof! =
      break

    | where_entry_is_a_function p =
      start = p.peek_span!.0
      decl  = p.where_function!
      end   = p.prev_span!.1
      entry = Expr.Item
        item: Box.new $ Item.Fn decl
        span: (start, end)
      locals.push (Stmt expr: entry span: (start, end) leading: Vec.new! trailing: None)
      ()
    | _                           = locals.push (stmt p)
  (p.expect (&TokenKind.Dedent) "expected the `where` bindings to end")?
  p.skip_separators!
  (p.expect (&TokenKind.Dedent) "expected the `where` clause to end")?
  (where_group (&locals) params)?
  Ok locals
```

`ensures_clause` reads `where result …`, a refinement on the function's result
([doc 95](<../../../docs/95 - 97 - Refinements.md>)); `RESULT` is the name it binds.
`where_predicates` reads a Rust `where` clause on a signature and keeps it as text, a
glued `.` between names spelled `::`, since a predicate names types (#512). A predicate may
end in a lifetime, `where 'b: 'a`, which is where a lifetime bound goes now that `given` is
retired ([#523](<../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)).

```voltaic
pub(crate) ensures_clause : &mut Parser -> Result (Option Refinement) ParseError
ensures_clause p =
  | not (p.check (&TokenKind.Kw Keyword.Where) and opens_an_ensures p) = Ok None
  | _                                                                  =
    start = p.peek_span!.0
    p.advance!
    name      = p.peeked_name "expected `result` after `where`"
    predicate = parse_expr p 0
    Ok $ Some (Refinement param: 0 name: name predicate: predicate span: (start, p.prev_span!.1))

opens_an_ensures : &Parser -> bool
opens_an_ensures p =
  | p.peek_at 1 is Some named =
    | &named.kind is TokenKind.Ident text = text == RESULT and not (p.peek_at 2).is_some_and (t -> t.kind == TokenKind.Colon)
    | _                                   = false
  | _                         = false

pub RESULT : &str = "result"

pub(crate) where_predicates : &mut Parser -> Result (Option String) ParseError
where_predicates p =
  | not p.check (&TokenKind.Kw Keyword.Where) = Ok None
  | _                                         =
    opened = p.peek_span!
    p.advance!
    mut text = String.new!
    last     = TokenKind.Eof
    loop
      kind = &p.peek!.kind
      at_end =
        | kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof = true
        | _                                                                                  = false
      | at_end =
        break

      | p.peek!.ws_before and not text.is_empty! = text.push ' '
      spelled =
        | kind is TokenKind.Dot and crate.signature.dotted_segment p (&last) = "::".to_string!
        | _                                                                  = token_text kind
      text.push_str (&spelled)
      last = kind.clone!
      p.advance!
    | text.is_empty! = Err $ ParseError.with_help Code.BoundClauseShape "this `where` carries no predicates" "a signature's `where` holds Rust's own predicates, verbatim: `where I::IntoIter: Clone`. Voltaic's other `where` — the one that introduces local definitions — is indented after the body, which is how doc 03 §14.2 tells the two apart" opened
    | _              =
      ends_in_a_lifetime =
        | last is TokenKind.Label _ = true
        | _                         = false
      | not can_end_a_type (&last) and not ends_in_a_lifetime = Err $ ParseError.with_help Code.BoundClauseShape "this `where` clause does not end where a type can end" "a predicate ends in a trait name or a closing bracket — `where I::IntoIter: Clone`. This one ends mid-expression, so the verbatim text would reach the generated Rust unfinished" opened
      | _                                                     = Ok $ Some text
```
