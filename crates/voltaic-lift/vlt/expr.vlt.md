# Expressions

`lift_expr` lifts a Rust expression to Voltaic 4 text: calls juxtaposed, a call with no
arguments written `f!`, method calls written receiver last as `.f x`, operators with `and`,
`or` and `not` for `&&`, `||` and `!`, literals, references, closures as lambdas, records and
macros ([MIGRATION §3.12](<../../../docs/MIGRATION.md#312-voltaic-3--4>)). What it cannot
lift is an error, and the caller keeps that statement as Rust: `continue`, which Voltaic 4
removed, is one.

```voltaic
import quote.ToTokens
import syn.spanned.Spanned
import syn.{Expr, Lit, Pat, RangeLimits, ReturnType}

import crate.pat.{lift_pat, member}
import crate.ty.{lift_type, type_path}

pub lift_expr : &syn.Expr -> Result String String
lift_expr expr =
  | expr is Expr.Lit l                                                                        = lift_lit $ &l.lit
  | expr is Expr.Path p and p.qself.is_none!                                                  = value_path $ &p.path
  | expr is Expr.Paren p                                                                      =
    inner = lift_expr $ &p.expr
    Ok $ format "({inner})"
  | expr is Expr.Tuple t                                                                      =
    parts = exprs $ t.elems.iter!.collect!
    | parts.len! == 1 = Ok $ format "({parts[0]},)"
    | _               = Ok $ format "({(parts.join ", ")})"
  | expr is Expr.Array a                                                                      =
    parts = exprs $ a.elems.iter!.collect!
    Ok $ format "[{(parts.join ", ")}]"
  | expr is Expr.Field f                                                                      =
    base = receiver $ &f.base
    name = member $ &f.member
    Ok $ format "{base}.{name}"
  | expr is Expr.Index i                                                                      =
    base  = receiver $ &i.expr
    index = lift_expr $ &i.index
    Ok $ format "{base}[{index}]"
  | expr is Expr.Call c and c.args.is_empty! and bare (&c.func)                               =
    head = callee $ &c.func
    Ok $ format "{head} ()"
  | expr is Expr.Call c and c.args.is_empty!                                                  =
    head = callee $ &c.func
    Ok $ format "{head}!"
  | expr is Expr.Call c                                                                       =
    head = callee $ &c.func
    args = arguments (c.args.iter!.collect!) $ constructor $ &c.func
    Ok $ format "{head} {args}"
  | expr is Expr.MethodCall m and m.turbofish.is_some!                                        = Err $ String.from "a turbofish has no lifted form: Voltaic pins the type with an ascription instead"
  | expr is Expr.MethodCall m and m.args.is_empty!                                            =
    base = receiver $ &m.receiver
    Ok $ format "{base}.{m.method}!"
  | expr is Expr.MethodCall m                                                                 =
    base = receiver $ &m.receiver
    args = arguments (m.args.iter!.collect!) false
    Ok $ format "{base}.{m.method} {args}"
  | expr is Expr.Binary b                                                                     =
    left  = lift_expr $ &b.left
    right = lift_expr $ &b.right
    op    = word $ b.op.to_token_stream!.to_string!
    | op.ends_with '=' and op != "==" and op != "!=" and op != "<=" and op != ">=" = Err $ format "a compound assignment `{op}` is a statement, not a value"
    | _                                                                            = Ok $ format "{left} {op} {right}"
  | expr is Expr.Unary u                                                                      =
    operand = lift_expr $ &u.expr
    op      = u.op.to_token_stream!.to_string!
    | op == "!" = Ok $ format "not {operand}"
    | _         = Ok $ format "{op}{operand}"
  | expr is Expr.Reference r                                                                  =
    operand = lift_expr $ &r.expr
    | r.mutability.is_some! = Ok $ format "&mut {operand}"
    | _                     = Ok $ format "&{operand}"
  | expr is Expr.Cast c                                                                       =
    operand = lift_expr $ &c.expr
    shown   = lift_type $ &c.ty
    Ok $ format "{operand} as {shown}"
  | expr is Expr.Range r and (r.start.is_none! or r.end.is_none!)                             = Err $ String.from "a range open at either end reads as a section in Voltaic and has no lifted form yet"
  | expr is Expr.Range r                                                                      =
    low =
      | &r.start is Some e = lift_expr e
      | _                  = String.new!
    high =
      | &r.end is Some e = lift_expr e
      | _                = String.new!
    dots =
      | &r.limits is RangeLimits.Closed _ = "..="
      | _                                 = ".."
    Ok $ format "{low}{dots}{high}"
  | expr is Expr.Try t                                                                        =
    inner = receiver $ &t.expr
    Ok $ format "{inner}?"
  | expr is Expr.Struct s and s.qself.is_none! and (s.rest.is_some! or s.dot2_token.is_none!) = record s
  | expr is Expr.Closure c                                                                    = closure c
  | expr is Expr.Macro m                                                                      = lift_macro $ &m.mac
  | expr is Expr.Return r                                                                     =
    | &r.expr is Some e =
      shown = lift_expr e
      Ok $ format "return {shown}"
    | _                 = Ok $ String.from "return"
  | expr is Expr.Break b and b.label.is_none! and b.expr.is_none!                             = Ok $ String.from "break"
  | expr is Expr.Continue _                                                                   = Err $ String.from "Voltaic 4 has no `continue`, so the statement that holds it is kept as Rust"
  | _                                                                                         = Err $ format "the expression `{(crate.text.shorten (&expr.to_token_stream!))}` has no lifted form here"
```

`value_path` lifts a path in value position and `lift_lit` a literal.

```voltaic
pub value_path : &syn.Path -> Result String String
value_path path =
  | path.segments.iter!.any (s -> s.ident.to_string!.starts_with "__vlt_") = Err $ String.from crate.text.RESERVED
  | path.is_ident "self"                                                   = Ok $ String.from "it"
  | _                                                                      = type_path path

pub lift_lit : &syn.Lit -> Result String String
lift_lit lit =
  shown = lit.to_token_stream!.to_string!
  | lit is Lit.Str _ and shown.starts_with 'r' and (shown.contains '{' or shown.contains '}') = Err $ String.from "a raw string holding a brace has no lifted form yet"
  | lit is Lit.Str _                                                                          = Ok $ (shown.replace "{{" "{{{{").replace "}}" "}}}}"
  | lit is Lit.ByteStr _ and (shown.contains '{' or shown.contains '}')                       = Err $ String.from "a byte string holding a brace has no lifted form yet"
  | _                                                                                         = Ok shown
```

`exprs` and `arguments` lift lists, `argument` one argument with parentheses where it
needs them, and `is_atomic` decides whether it does. A lone `()` argument is written
`(())`, since `f ()` is the retired empty argument list, except to a constructor, where
`Ok ()` is unchanged (`constructor`). A call to a bare name with no arguments stays `f ()`:
`f!` calls a macro unless the compiler knows `f` is a function, and the post-pass's
`bang_call` writes the `!` where it does ([`lift`](lift.vlt.md)). `word` spells `&&` and
`||` as `and` and `or`. `receiver`, `callee`, `record` and
`closure` lift the pieces of the forms above, and `lift_macro` a macro call. `record`
writes a construction with labels, `Point x: 1 y: 2 ...base`, bracketing a value that is not
one operand, since Voltaic 4 refuses the braced one (#515); `canonical` then lays a long one
out beneath its head, as `voltaic migrate --only record` does. `closure` writes a lambda
with no backslash and no `move`, which Voltaic 4 infers where a closure escapes
([#507, #519](<../../../docs/MIGRATION.md#lambdas-without-the-backslash-507>)); where it
does not, the round trip keeps the statement as Rust.

```voltaic
exprs : Vec (&syn.Expr) -> Result (Vec String) String
exprs items =
  out : Vec String = Vec.new!
  it = items.into_iter!
  loop
    Some one = it.next! else break
    shown = lift_expr one
    out.push shown
  Ok out

arguments : Vec (&syn.Expr) -> bool -> Result String String
arguments items made =
  | items.is_empty!                                = Ok $ String.from "()"
  | items.len! == 1 and unit items[0] and not made = Ok $ String.from "(())"
  | _                                              =
    out : Vec String = Vec.new!
    it = items.into_iter!
    loop
      Some one = it.next! else break
      shown = argument one
      out.push shown
    Ok $ out.join " "

unit : &syn.Expr -> bool
unit (Expr.Tuple t) = t.elems.is_empty!
unit _ = false

bare : &syn.Expr -> bool
bare (Expr.Path p) = p.qself.is_none! and p.path.get_ident!.is_some! and not p.path.is_ident "self"
bare _             = false

constructor : &syn.Expr -> bool
constructor (Expr.Path p) = p.path.segments.last!.is_some_and (s -> s.ident.to_string!.chars!.next!.is_some_and (c -> c.is_uppercase!))
constructor _             = false

word : String -> String
word op =
  | op == "&&" = String.from "and"
  | op == "||" = String.from "or"
  | _          = op

pub argument : &syn.Expr -> Result String String
argument expr =
  shown = lift_expr expr
  | expr is Expr.Array _ = Ok $ format "({shown})"
  | is_atomic expr       = Ok shown
  | _                    = Ok $ format "({shown})"

pub is_atomic : &syn.Expr -> bool
is_atomic expr =
  | expr is Expr.Lit l        = not l.lit.to_token_stream!.to_string!.starts_with '-'
  | expr is Expr.Path _       = true
  | expr is Expr.Paren _      = true
  | expr is Expr.Tuple _      = true
  | expr is Expr.Array _      = true
  | expr is Expr.Field f      = is_atomic $ &f.base
  | expr is Expr.Index i      = is_atomic $ &i.expr
  | expr is Expr.MethodCall _ = false
  | _                         = false

receiver : &syn.Expr -> Result String String
receiver expr =
  shown = lift_expr expr
  | expr is Expr.Call c and not c.args.is_empty!       = Ok $ format "({shown})"
  | expr is Expr.Call c and bare (&c.func)             = Ok $ format "({shown})"
  | expr is Expr.MethodCall m and not m.args.is_empty! = Ok $ format "({shown})"
  | expr is Expr.Path _                                = Ok shown
  | expr is Expr.Lit _                                 = Ok shown
  | expr is Expr.Paren _                               = Ok shown
  | expr is Expr.Tuple _                               = Ok shown
  | expr is Expr.Array _                               = Ok shown
  | expr is Expr.Field _                               = Ok shown
  | expr is Expr.Index _                               = Ok shown
  | expr is Expr.Call _                                = Ok shown
  | expr is Expr.MethodCall _                          = Ok shown
  | expr is Expr.Macro _                               = Ok shown
  | _                                                  = Ok $ format "({shown})"

callee : &syn.Expr -> Result String String
callee expr =
  shown = lift_expr expr
  | expr is Expr.Path _ = Ok shown
  | _                   = Ok $ format "({shown})"

record : &syn.ExprStruct -> Result String String
record s =
  out = type_path $ &s.path
  it = s.fields.iter!
  loop
    Some field = it.next! else break
    part = record_field field
    out.push_str (&part)
  | &s.rest is Some base =
    shown = argument base
    out.push_str (&format " ...{shown}")
  Ok out

record_field : &syn.FieldValue -> Result String String
record_field field =
  name = member $ &field.member
  | name.chars!.next!.is_some_and (c -> c.is_ascii_digit!) = Err $ String.from "a tuple struct built with braces has no lifted form yet"
  | _                                                      =
    shown = argument $ &field.expr
    Ok $ format " {name}: {shown}"

closure : &syn.ExprClosure -> Result String String
closure c =
  | c.asyncness.is_some! or c.constness.is_some! or c.lifetimes.is_some! = Err $ String.from "an `async`, `const` or higher-ranked closure has no lifted form yet"
  | _                                                                    =
    | &c.output is ReturnType.Type _ _ = Err $ String.from "a closure with a written return type has no lifted form yet"
    | _                                =
      params : Vec String = Vec.new!
      it = c.inputs.iter!
      loop
        Some one = it.next! else break
        shown = closure_param one
        params.push shown
      body = lift_expr $ &c.body
      | params.is_empty! = Ok $ format "-> {body}"
      | _                = Ok $ format "{(params.join " ")} -> {body}"

closure_param : &syn.Pat -> Result String String
closure_param one =
  | one is Pat.Type _ = Err $ String.from "a closure parameter with a written type has no lifted form yet"
  | _                 =
    shown = lift_pat one
    Ok $ crate.ty.atom $ &shown

pub lift_macro : &syn.Macro -> Result String String
lift_macro mac =
  | mac.span!.source_text! is Some text =
    | text.contains '\n' = Err $ String.from "a macro call over several lines has no lifted form yet"
    | _                  = Ok text
  | _                                   = Err $ String.from "a macro call with no source text has no lifted form"
```
