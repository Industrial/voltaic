# Idiomatic rewrites

Under `--idiomatic`, lift rewrites some Rust into the Voltaic a person would write rather
than its literal transcription. Each rewrite is checked by the round trip like everything
else, and withdrawn if it does not build to the same Rust
([doc 129 §8](<../../../docs/129 - 131 - Voltaic Lift.md#8---idiomatic>)). `PRELUDE` is the
`Monad` class with its `Option` and `Result` instances that a rewrite into `do` needs, each
a top-level class block with no `instance` word, as Voltaic 4 writes one for a type
constructor the file does not declare
([#523](<../../../docs/MIGRATION.md#instance-and-given-retired-523-and-where-an-instance-goes-530>)).

```voltaic
import quote.ToTokens
import syn.spanned.Spanned
import syn.{Expr, Lit, Pat, ReturnType, Stmt, Type}

import crate.expr.lift_expr
import crate.pat.lift_pat
import crate.stmt.{block_like, statement}
import crate.text.{Forced, Hatch, has_comment, idiom_at, mark, spanned}

pub PRELUDE : &str = "class Monad m\n  pure : a -> m a\n  bind : m a -> (a -> m b) -> m b\n\n@voltaic::lowering statement\nMonad Option\n  pure a = Some a\n\n  bind m f = f m?\n\n@voltaic::lowering statement\nMonad (Result e)\n  pure a = Ok a\n\n  bind m f = f m?\n\n"
```

`statement_idiom` rewrites one statement: a formatting macro into an interpolated string,
in either mode, and under `--idiomatic` a binding of `xs.into_iter!.map (…).collect!` and its
kin into a comprehension. A statement with a comment in it is
left alone. `interpolate` does the first, `comprehension` the second, and `only_expr`
reads a block holding one expression. The macro is called the way Voltaic 4 calls one, like
a function, `println!` written `print`
([#510](<../../../docs/MIGRATION.md#macros-called-like-functions-510>)); Rust's
newline-less `print!` and `eprint!` are left alone, since `std.print` names a different path.
A call with no arguments after its format string is respelled too, `write f "seed"`, except
`format!`, whose string alone would be a `&str`. A macro that is not rewritten keeps its
glued body, `name!(…)`, which Voltaic 4 reads as Rust's.

```voltaic
pub statement_idiom : &str -> &syn.Stmt -> usize -> bool -> Option (Vec String)
statement_idiom source stmt indent idiomatic =
  | has_comment $ &spanned source stmt.span! = None
  | _                                        =
    pad = " ".repeat indent
    | stmt is Stmt.Macro m and m.attrs.is_empty!               =
      shown = interpolate $ &m.mac
      Some $ vec $ format "{pad}{shown}"
    | stmt is Stmt.Expr (Expr.Macro m) _ and m.attrs.is_empty! =
      shown = interpolate $ &m.mac
      Some $ vec $ format "{pad}{shown}"
    | stmt is Stmt.Local l and not idiomatic and not built l   = None
    | stmt is Stmt.Local l and l.attrs.is_empty!               =
      init = l.init.as_ref!?
      | init.diverge.is_some! = None
      | _                     =
        target = (lift_pat $ &l.pat).ok!
        value =
          | init.expr.as_ref! is Expr.Macro m = interpolate $ &m.mac
          | _                                 = comprehension $ &init.expr
        Some $ vec $ format "{pad}{target} = {value}"
    | _                                                        = None

built : &syn.Local -> bool
built l = l.init.as_ref!.is_some_and (init -> init.expr.as_ref! is Expr.Macro _)

interpolate : &syn.Macro -> Option String
interpolate mac =
  ident = mac.path.get_ident!?
  name = ident.to_string!
  lead : usize = lead_of $ &name
  parsed : syn.Result (syn.punctuated.Punctuated syn.Expr syn.token.Comma) = mac.parse_body_with syn.punctuated.Punctuated.parse_terminated
  args : Vec syn.Expr = parsed.ok!.into_iter!.collect!
  | args.len! < lead + 1 = None
  | _                    =
    | &args[lead] is Expr.Lit held =
      | &held.lit is Lit.Str _ =
        text = held.lit.to_token_stream!.to_string!
        | not text.starts_with '"' = None
        | _                        =
          chars : Vec char = text.chars!.collect!
          count = chars.len!
          out = String.new!
          next = lead + 1
          i = 0
          loop
            | i >= count = break
            c = chars[i]
            | c == '\\' and i + 1 < count                                    =
              out.push c
              out.push chars[i + 1]
              i += 2
              ()
            | (c == '{' or c == '}') and i + 1 < count and chars[i + 1] == c =
              out.push c
              out.push c
              out.push c
              out.push c
              i += 2
              ()
            | c != '{'                                                       =
              out.push c
              i += 1
              ()
            | _                                                              =
              mut spec = String.new!
              i += 1
              loop
                | i >= count or chars[i] == '}' = break
                spec.push chars[i]
                i += 1
              i += 1
              named = not spec.is_empty! and spec.chars!.all (s -> s.is_alphanumeric! or s == '_') and not spec.chars!.next!.is_some_and (s -> s.is_ascii_digit!)
              | named =
                out.push '{'
                out.push_str (&spec)
                out.push '}'
                ()
              | _     =
                shown = placeholder (&args) next $ &spec
                next += 1
                out.push_str (&shown)
          | next != args.len! or next == lead + 1 and name == "format" = None
          | name == "format"                                           = Some out
          | lead == 1                                                  =
            sink = (crate.expr.argument $ &args[0]).ok!
            Some $ format "{name} {sink} {out}"
          | name == "println"                                          = Some $ format "print {out}"
          | _                                                          = Some $ format "{name} {out}"
      | _                      = None
    | _                            = None

lead_of : &str -> Option usize
lead_of name =
  | name == "write" or name == "writeln"                        = Some 1
  | name == "format" or name == "println" or name == "eprintln" = Some 0
  | _                                                           = None

placeholder : &[syn.Expr] -> usize -> &str -> Option String
placeholder args next spec =
  | not spec.is_empty! and spec != ":?" or next >= args.len! = None
  | &args[next] is Expr.Path _                               = None
  | _                                                        =
    shown = (lift_expr $ &args[next]).ok!
    | spec == ":?" = Some $ format "{{({shown}) | ?}}"
    | _            = Some $ format "{{({shown})}}"

only_expr : &syn.Block -> Option (&syn.Expr)
only_expr block =
  | block.stmts.len! != 1 = None
  | _                     =
    | &block.stmts[0] is Stmt.Expr held None = Some held
    | _                                      = None

comprehension : &syn.Expr -> Option String
comprehension expr =
  | expr is Expr.MethodCall collect =
    | collect.method != "collect" or not collect.args.is_empty! or collect.turbofish.is_some! = None
    | _                                                                                       =
      | collect.receiver.as_ref! is Expr.MethodCall step =
        | step.args.len! != 1 or step.turbofish.is_some! = None
        | _                                              =
          | step.receiver.as_ref! is Expr.MethodCall origin =
            | origin.method != "into_iter" or not origin.args.is_empty! or origin.turbofish.is_some! = None
            | _                                                                                      =
              | &step.args[0] is Expr.Closure c =
                | c.inputs.len! != 1 or c.capture.is_some! or c.asyncness.is_some! = None
                | _                                                                =
                  | &c.inputs[0] is Pat.Ident bound =
                    | bound.by_ref.is_some! or bound.mutability.is_some! or bound.subpat.is_some! = None
                    | _                                                                           =
                      over = (lift_expr $ &origin.receiver).ok!
                      | step.method == "map"        =
                        body = (lift_expr $ &c.body).ok!
                        Some $ format "[{body} | {bound.ident} in {over}]"
                      | step.method == "filter_map" =
                        | c.body.as_ref! is Expr.If check =
                          | check.cond.as_ref! is Expr.Let _ = None
                          | _                                =
                            kept = only_expr $ &check.then_branch
                            | kept is Expr.Call wrapped =
                              | wrapped.func.as_ref! is Expr.Path some =
                                | not some.path.is_ident "Some" or wrapped.args.len! != 1 = None
                                | _                                                       =
                                  pair = check.else_branch.as_ref!?
                                  | pair.1.as_ref! is Expr.Block other =
                                    dropped = only_expr $ &other.block
                                    | dropped is Expr.Path none =
                                      | not none.path.is_ident "None" = None
                                      | _                             =
                                        body  = (lift_expr $ &wrapped.args[0]).ok!
                                        guard = (lift_expr $ &check.cond).ok!
                                        Some $ format "[{body} | {bound.ident} in {over}, {guard}]"
                                    | _                         = None
                                  | _                                  = None
                              | _                                      = None
                            | _                         = None
                        | _                               = None
                      | _                           = None
                  | _                               = None
              | _                               = None
          | _                                               = None
      | _                                                = None
  | _                               = None
```

`binds` rewrites the body of a function returning `Option` or `Result` whose statements
propagate with `?` into a `do` block of draws.

```voltaic
pub binds : &str -> &Forced -> &syn.Signature -> &syn.Block -> usize -> &mut Vec Hatch -> Option (Vec String)
binds source forced sig block indent hatches =
  | not forced.idiomatic = None
  | _                    =
    | &sig.output is ReturnType.Type _ ty =
      | ty.as_ref! is Type.Path p =
        last  = p.path.segments.last!
        count = block.stmts.len!
        | last.ident != "Option" and last.ident != "Result" or count < 2 or has_comment (&spanned source block.span!) = None
        | _                                                                                                           =
          pad = " ".repeat indent
          out : Vec String = Vec.new!
          bound = 0
          it = block.stmts.iter!.enumerate!
          loop
            Some pair = it.next! else break
            drawn = draw source forced pair.1 (pair.0 + 1 == count) (&pad) indent hatches
            out.extend drawn.0
            bound += drawn.1
          | bound == 0 = None
          | _          = Some out
      | _                         = None
    | _                                   = None

draw : &str -> &Forced -> &syn.Stmt -> bool -> &str -> usize -> &mut Vec Hatch -> Option (Vec String, usize)
draw source forced stmt last pad indent hatches =
  start = stmt.span!.byte_range!.start
  | not idiom_at forced start = None
  | last                      =
    | stmt is Stmt.Expr tail None =
      | block_like tail = None
      | _               =
        shown = (lift_expr tail).ok!
        Some (mark (vec $ format "{pad}{shown}") start, 0)
    | _                           = None
  | stmt is Stmt.Local l      =
    init = l.init.as_ref!?
    | not l.attrs.is_empty! or init.diverge.is_some! or block_like (&init.expr) = None
    | init.expr.as_ref! is Expr.Try t                                           =
      | &l.pat is Pat.Ident name =
        | name.by_ref.is_some! or name.mutability.is_some! or name.subpat.is_some! = None
        | _                                                                        =
          value = (lift_expr $ &t.expr).ok!
          Some (mark (vec $ format "{pad}{name.ident} <- {value}") start, 1)
      | _                        = None
    | _                                                                         =
      lines = (statement source forced stmt indent hatches).ok!
      Some (mark lines start, 0)
  | _                         = None
```
