# Idiomatic rewrites

Under `--idiomatic`, lift rewrites some Rust into the Voltaic a person would write rather
than its literal transcription. Each rewrite is checked by the round trip like everything
else, and withdrawn if it does not build to the same Rust
([doc 129 §8](<../../../docs/129 - 131 - Voltaic Lift.md#8---idiomatic>)). `PRELUDE` is the
`Monad` class with its `Option` and `Result` instances that a rewrite into `do` needs.

```voltaic
import quote::ToTokens
import syn::spanned::Spanned
import syn::{Expr, Lit, Pat, ReturnType, Stmt, Type}

import crate::expr::lift_expr
import crate::pat::lift_pat
import crate::stmt::{block_like, statement}
import crate::text::{Forced, Hatch, has_comment, idiom_at, mark, spanned}

pub const PRELUDE : &str = "class Monad m\n  pure : a -> m a\n  bind : m a -> (a -> m b) -> m b\n\n@voltaic::lowering statement\ninstance Monad Option\n  pure a = Some a\n\n  bind m f = f m?\n\n@voltaic::lowering statement\ninstance Monad (Result e)\n  pure a = Ok a\n\n  bind m f = f m?\n\n"
```

`statement_idiom` rewrites one statement: a formatting macro into an interpolated string,
and a binding of `xs.into_iter ().map (…).collect ()` and its kin into a comprehension. A statement with a comment in it is
left alone. `interpolate` does the first, `comprehension` the second, and `only_expr`
reads a block holding one expression.

```voltaic
pub statement_idiom : &str -> &syn::Stmt -> usize -> Option (Vec String)
statement_idiom source stmt indent =
  | has_comment $ &spanned source (stmt.span ()) =
    return None
  pad = " ".repeat indent
  | stmt is Stmt::Macro m && m.attrs.is_empty ()                =
    shown = (interpolate $ &m.mac)?
    Some $ vec! \-> format! \-> "{pad}{shown}"
  | stmt is Stmt::Expr (Expr::Macro m) _ && m.attrs.is_empty () =
    shown = (interpolate $ &m.mac)?
    Some $ vec! \-> format! \-> "{pad}{shown}"
  | stmt is Stmt::Local l && l.attrs.is_empty ()                =
    init = l.init.as_ref ()?
    | init.diverge.is_some () =
      return None
    target = (lift_pat $ &l.pat).ok ()?
    value =
      | init.expr.as_ref () is Expr::Macro m = (interpolate $ &m.mac)?
      | _                                    = (comprehension $ &init.expr)?
    Some $ vec! \-> format! \-> "{pad}{target} = {value}"
  | _                                                           = None

interpolate : &syn::Macro -> Option String
interpolate mac =
  ident = mac.path.get_ident ()?
  name  = ident.to_string ()
  lead : usize =
    | name == "write" || name == "writeln"                                                               = 1
    | name == "format" || name == "println" || name == "print" || name == "eprintln" || name == "eprint" = 0
    | _                                                                                                  =
      return None
  parsed : syn::Result (syn::punctuated::Punctuated syn::Expr syn::token::Comma) = mac.parse_body_with syn::punctuated::Punctuated::parse_terminated
  args : Vec syn::Expr = parsed.ok ()? .into_iter ().collect ()
  | args.len () < lead + 2 =
    return None
  Expr::Lit held = &args[lead] else return None
  Lit::Str _ = &held.lit else return None
  text = held.lit.to_token_stream ().to_string ()
  | !text.starts_with '"' =
    return None
  chars : Vec char = text.chars ().collect ()
  count            = chars.len ()
  mut out          = String::new ()
  mut next         = lead + 1
  mut i            = 0
  loop
    | i >= count = break
    c = chars[i]
    | c == '\\' && i + 1 < count =
      out.push c
      out.push chars[i + 1]
      i += 2
      continue

    | (c == '{' || c == '}') && i + 1 < count && chars[i + 1] == c =
      out.push c
      out.push c
      out.push c
      out.push c
      i += 2
      continue

    | c != '{' =
      out.push c
      i += 1
      continue
    mut spec = String::new ()
    i += 1
    loop
      | i >= count || chars[i] == '}' = break
      spec.push chars[i]
      i += 1
    i += 1
    named = !spec.is_empty () && spec.chars ().all (\s -> s.is_alphanumeric () || s == '_') && !spec.chars ().next ().is_some_and (\s -> s.is_ascii_digit ())
    | named =
      out.push '{'
      out.push_str (&spec)
      out.push '}'
      continue

    | !spec.is_empty () && spec != ":?" || next >= args.len () =
      return None
    arg = &args[next]
    next += 1
    | arg is Expr::Path _ =
      return None
    shown = (lift_expr arg).ok ()?
    | spec == ":?" = out.push_str (&format! \-> "{{({shown}) | ?}}")
    | _            = out.push_str (&format! \-> "{{({shown})}}")
  | next != args.len () || next == lead + 1 =
    return None

  | name == "format" = Some out
  | lead == 1        =
    sink = (lift_expr $ &args[0]).ok ()?
    Some $ format! \-> "{name}! \\-> {sink} \\-> {out}"
  | _                = Some $ format! \-> "{name}! \\-> {out}"

only_expr : &syn::Block -> Option (&syn::Expr)
only_expr block =
  | block.stmts.len () != 1 =
    return None
  Stmt::Expr held None = &block.stmts[0] else return None
  Some held

comprehension : &syn::Expr -> Option String
comprehension expr =
  Expr::MethodCall collect = expr else return None
  | collect.method != "collect" || !collect.args.is_empty () || collect.turbofish.is_some () =
    return None
  Expr::MethodCall step = collect.receiver.as_ref () else return None
  | step.args.len () != 1 || step.turbofish.is_some () =
    return None
  Expr::MethodCall origin = step.receiver.as_ref () else return None
  | origin.method != "into_iter" || !origin.args.is_empty () || origin.turbofish.is_some () =
    return None
  Expr::Closure c = &step.args[0] else return None
  | c.inputs.len () != 1 || c.capture.is_some () || c.asyncness.is_some () =
    return None
  Pat::Ident bound = &c.inputs[0] else return None
  | bound.by_ref.is_some () || bound.mutability.is_some () || bound.subpat.is_some () =
    return None
  over = (lift_expr $ &origin.receiver).ok ()?
  | step.method == "map"        =
    body = (lift_expr $ &c.body).ok ()?
    Some $ format! \-> "[{body} | {bound.ident} in {over}]"
  | step.method == "filter_map" =
    Expr::If check = c.body.as_ref () else return None
    | check.cond.as_ref () is Expr::Let _ =
      return None
    kept = (only_expr $ &check.then_branch)?
    Expr::Call wrapped = kept else return None
    Expr::Path some = wrapped.func.as_ref () else return None
    | !some.path.is_ident "Some" || wrapped.args.len () != 1 =
      return None
    pair = check.else_branch.as_ref ()?
    Expr::Block other = pair.1.as_ref () else return None
    dropped = (only_expr $ &other.block)?
    Expr::Path none = dropped else return None
    | !none.path.is_ident "None" =
      return None
    body  = (lift_expr $ &wrapped.args[0]).ok ()?
    guard = (lift_expr $ &check.cond).ok ()?
    Some $ format! \-> "[{body} | {bound.ident} in {over}, {guard}]"
  | _                           = None
```

`binds` rewrites the body of a function returning `Option` or `Result` whose statements
propagate with `?` into a `do` block of draws.

```voltaic
pub binds : &str -> &Forced -> &syn::Signature -> &syn::Block -> usize -> &mut Vec Hatch -> Option (Vec String)
binds source forced sig block indent hatches =
  | !forced.idiomatic =
    return None
  ReturnType::Type _ ty = &sig.output else return None
  Type::Path p = ty.as_ref () else return None
  last  = p.path.segments.last ()?
  count = block.stmts.len ()
  | last.ident != "Option" && last.ident != "Result" || count < 2 =
    return None

  | has_comment $ &spanned source (block.span ()) =
    return None
  pad = " ".repeat indent
  mut out : Vec String = Vec::new ()
  mut bound = 0
  mut it = block.stmts.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    start = pair.1.span ().byte_range ().start
    | !idiom_at forced start =
      return None

    | pair.0 + 1 == count =
      Stmt::Expr tail None = pair.1 else return None
      | block_like tail =
        return None
      shown = (lift_expr tail).ok ()?
      out.extend (mark (vec! \-> format! \-> "{pad}{shown}") start)
      continue
    Stmt::Local l = pair.1 else return None
    init = l.init.as_ref ()?
    | !l.attrs.is_empty () || init.diverge.is_some () || block_like (&init.expr) =
      return None

    | init.expr.as_ref () is Expr::Try t =
      Pat::Ident name = &l.pat else return None
      | name.by_ref.is_some () || name.mutability.is_some () || name.subpat.is_some () =
        return None
      value = (lift_expr $ &t.expr).ok ()?
      out.extend (mark (vec! \-> format! \-> "{pad}{name.ident} <- {value}") start)
      bound += 1
      continue
    lines = (statement source forced pair.1 indent hatches).ok ()?
    out.extend (mark lines start)
  | bound == 0 =
    return None
  Some out
```
