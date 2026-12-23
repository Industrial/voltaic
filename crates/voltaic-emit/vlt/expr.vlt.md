# Expressions

`fill_holes` replaces the typed holes `_` in a call's arguments with closure parameters.
`emit_dot` writes a method call receiver first, as Rust does, and breaks a long chain one
call per line.

```voltaic
import std::cell::RefCell

import crate::binding::{bind_block, binding_text, do_block, lazy_name, member_word, path_word}
import crate::control::{MAX_WIDTH, ascribed_list, assert_call, catch_fallback, control_text, emit_block, emit_case, emit_comprehension, emit_parallel, emit_unsafe_block, try_block, unlowerable}
import crate::datatype::emit_record
import crate::item::emit_items
import crate::sink::{RUST_INDENT, double_braces, emit_trailing_trivia, format_template, holes, is_computed_hole, is_empty_hole, macro_verbatim, pad_to, rust_escapes, rust_hatch_text}

pub(crate) fill_holes : &[Expr] -> &[String] -> Vec Expr
fill_holes args params =
  mut filled : Vec Expr = Vec::new ()
  mut taken             = 0
  mut it = args.into_iter ()
  loop
    Some arg = it.next () else break
    is_hole =
      | arg is Expr::Ident i = i.text == "_"
      | _                    = false
    | is_hole =
      filled.push (Expr::Ident (Ident {
        text = params[taken].clone (),
        span = arg.span (),
      }))
      taken += 1
    | _       = filled.push (arg.clone ())
  filled

pub(crate) emit_dot : &Expr -> &Ident -> &[Expr] -> usize -> String
emit_dot recv name args indent =
  at = holes args
  | !at.is_empty () =
    params : Vec String = ((0..at.len ()).map closure_param).collect ()
    body = emit_dot recv name (&fill_holes args (&params)) indent
    return closure (&params) $ &body
  listed = expr_list args indent
  mut links : Vec String = vec! \-> format! \-> ".{(member_word (&name.text))}({listed})"
  mut at = unparen recv
  loop
    Some link = chain_link at indent else break
    links.push link.0
    at := link.1
  | links.len () > 1 =
    links.reverse ()
    root = receiver at indent
    | !root.contains '\n' && !links.iter ().any (\l -> l.contains '\n') =
      return chain (&root) (&links) indent
  head = receiver recv indent
  | head.starts_with '(' && head.ends_with "})" && head.contains '\n' =
    pad = " ".repeat indent
    return format! \-> "{head}\n{pad}.{(member_word (&name.text))}({listed})"
  format! \-> "{head}.{(member_word (&name.text))}({listed})"

chain_link : &Expr -> usize -> Option (String, &Expr)
chain_link e indent =
  | e is Expr::Dot { recv, name, args, .. } && (holes args).is_empty () =
    listed = expr_list args indent
    Some (format! \-> ".{(member_word (&name.text))}({listed})", unparen recv)
  | e is Expr::Field { recv, name, span }                               =
    called =
      | crate::method::MethodScope::is_method $ *span = "()"
      | _                                             = ""
    Some (format! \-> ".{(member_word (&name.text))}{called}", unparen recv)
  | _                                                                   = None
```

`emit_application` writes a call. A call that supplies fewer arguments than the function's
arity becomes a closure taking the rest, and arguments that are holes become closure
parameters.

```voltaic
pub(crate) emit_application : &Expr -> &[Expr] -> usize -> String
emit_application callee args indent =
  at = holes args
  | !at.is_empty () =
    params : Vec String = ((0..at.len ()).map closure_param).collect ()
    body = emit_application callee (&fill_holes args (&params)) indent
    return closure (&params) $ &body

  | unparen callee is Expr::Call { callee = inner, args = inner_args, .. } =
    inner_is_method_ref =
      | unparen inner is Expr::MethodRef { .. } = true
      | _                                       = false
    | (missing_arity inner inner_args).is_some () || inner_is_method_ref =
      mut flattened = inner_args.clone ()
      flattened.extend (args.iter ().cloned ())
      return emit_application inner (&flattened) indent

  | unparen callee is Expr::MethodRef { name, .. } =
    return method_ref name args indent
  head =
    | parenthesised_field callee = format! \-> "({emit_expr (unparen callee) indent})"
    | _                          = receiver callee indent
  lone_unit =
    | args is [Expr::Unit { .. }] = true
    | _                           = false
  unit_argument = lone_unit && (head.rsplit "::").next ().is_some_and (\seg -> seg.starts_with char::is_uppercase)
  Some missing = missing_arity callee args else
    | unit_argument =
      return format! \-> "{head}(())"
    listed = expr_list args indent
    return format! \-> "{head}({listed})"
  params : Vec String = ((0..missing).map closure_param).collect ()
  listed = expr_list args indent
  joined = params.join ", "
  body = format! \-> "{head}({listed}, {joined})"
  closure (&params) $ &body

rust """
  thread_local! {{
    /// The table in scope, empty outside an [`ArityScope`].
    ///
    /// Empty is the safe default and that is load-bearing: an arity nobody
    /// installed is an arity nobody knows, which is the case plan 56 §11.1
    /// settles by emitting a call.
    static IN_SCOPE: RefCell<ArityTable> = RefCell::new(ArityTable::default());
  }}
"""
```

The arity of every function in the file lives in a thread-local `ArityTable` while a
program is emitted, installed by `ArityScope::enter` and restored when the scope drops.

```voltaic
pub(crate) data ArityScope
  previous ArityTable

pub(crate) ArityScope::enter : ArityTable -> Self
ArityScope::enter table =
  previous = IN_SCOPE.with_borrow_mut (\slot -> std::mem::replace slot table)
  ArityScope {
    previous,
  }

pub(crate) ArityScope::arity_of : &str -> Option usize
ArityScope::arity_of name = IN_SCOPE.with_borrow (\table -> table.arity_of name)

instance Drop ArityScope
  drop : &mut Self -> ()
  drop it =
    restored = std::mem::take $ &mut it.previous
    _dropped = IN_SCOPE.with_borrow_mut (\slot -> std::mem::replace slot restored)
    ()

@derive Debug Clone Default
pub(crate) data ArityTable
  arities (BTreeMap String usize)

  gather : &mut Self -> &[Item] -> &mut Vec String -> ()
  gather items ambiguous =
    mut each = items.into_iter ()
    loop
      Some item = each.next () else break
      | item is Item::Fn decl     =
        arity = decl.sig.params.len ()
        clash = (arities.insert (decl.name.text.clone ()) arity).is_some_and (!= arity)
        | clash = ambiguous.push (decl.name.text.clone ())
      | item is Item::Module decl =
        | &decl.items is Some inner = it.gather inner ambiguous
      | _                         = ()
    ()

  pub(crate) arity_of : &str -> Option usize
  arity_of name = (arities.get name).copied ()

pub(crate) ArityTable::from_items : &[Item] -> Self
ArityTable::from_items items =
  mut table     = ArityTable::default ()
  mut ambiguous = Vec::new ()
  table.gather items (&mut ambiguous)
  mut it = ambiguous.into_iter ()
  loop
    Some name = it.next () else break
    table.arities.remove (&name)
  table
```

`chain` lays out a method chain within `CHAIN_WIDTH`, `closure` and `closure_param` write
closures, and `coalesce` writes `a ?? b`.

```voltaic
pub(crate) chain : &str -> &[String] -> usize -> String
chain receiver segments base =
  joined : String = segments.concat ()
  reach =
    | segments.len () > 1 = receiver.len () + joined.len ()
    | _                   = joined.len ()
  | reach <= CHAIN_WIDTH && !joined.contains '\n' =
    return format! \-> "{receiver}{joined}"
  mut out = receiver.to_string ()
  mut it = segments.into_iter ()
  loop
    Some segment = it.next () else break
    out.push '\n'
    pad_to (&mut out) (base + RUST_INDENT)
    out.push_str segment
  out

pub(crate) const CHAIN_WIDTH : usize = 60

pub(crate) closure : &[String] -> &str -> String
closure params body =
  joined = params.join ", "
  format! \-> "|{joined}| {body}"

pub(crate) closure_param : usize -> String
closure_param index = format! \-> "__vlt_{index + 1}"

pub(crate) coalesce : &Expr -> &Expr -> usize -> String
coalesce lhs rhs indent =
  arm_pad   = " ".repeat (indent + RUST_INDENT)
  close_pad = " ".repeat indent
  scrutinee = emit_expr (unparen lhs) indent
  fallback  = emit_expr (unparen rhs) $ indent + RUST_INDENT
  format! \-> "match {scrutinee} {{\n{arm_pad}Some(__vlt_v) => __vlt_v,\n{arm_pad}None => {fallback},\n{close_pad}}}"
```

`emit_expr` writes one expression, for every `Expr` form, at an indentation.

```voltaic
pub emit_expr : &Expr -> usize -> String
emit_expr e indent =
  | e is Expr::Lambda { params, body, is_move, .. }                               =
    binders : Vec String = (params.iter ().map (\param ->
      | &param.ty is Some ty = format! \-> "{(voltaic_ast::rust_word (&param.name.text))}: {ty.text}"
      | &param.ty is None    = voltaic_ast::rust_word $ &param.name.text)).collect ()
    marker =
      | *is_move = "move "
      | _        = ""
    joined = binders.join ", "
    inner  = emit_expr body indent
    format! \-> "{marker}|{joined}| {inner}"
  | e is Expr::Ascribe { inner, ty, .. }                                          =
    inner_pad = " ".repeat (indent + RUST_INDENT)
    close_pad = " ".repeat indent
    bare      = unparen inner
    value     = (ascribed_list bare ty (indent + RUST_INDENT)).unwrap_or_else (\-> emit_expr bare $ indent + RUST_INDENT)
    format! \-> "{{\n{inner_pad}let __vlt_t: {ty.text} = {value};\n{inner_pad}__vlt_t\n{close_pad}}}"
  | e is Expr::Cast { inner, ty, .. }                                             = format! \-> "{(emit_expr inner indent)} as {ty.text}"
  | e is Expr::Is { inner, pattern, .. }                                          = format! \-> "matches!({(emit_expr (unparen inner) indent)}, {(crate::pattern::pattern_text pattern)})"
  | e is Expr::ModeAscribe { inner, mode, .. }                                    = emit_mode inner (&mode.text) indent
  | e is Expr::Section { section, .. }                                            = emit_section section indent
  | e is Expr::Record { head, fields, base, .. }                                  = emit_record head fields (base.as_deref ()) indent
  | e is Expr::Case { scrutinee, arms, .. }                                       = emit_case scrutinee arms indent
  | e is Expr::Ladder { rows, .. }                                                = crate::control::emit_ladder rows indent
  | e is Expr::Block { label, body, .. }                                          = emit_block label body indent
  | e is Expr::Unit { .. }                                                        = "()".to_string ()
  | e is Expr::Try { inner, .. }                                                  = format! \-> "{receiver inner indent}?"
  | e is Expr::List { items, .. }                                                 = format! \-> "[{expr_list items indent}]"
  | e is Expr::Comprehension { element, qualifiers, parallel = true, .. }         = emit_parallel element qualifiers indent
  | e is Expr::Comprehension { element, qualifiers, container, .. }               = emit_comprehension element qualifiers (*container) indent
  | e is Expr::StrLit { value, .. }                                               = rust_escapes value
  | e is Expr::StrInterp { parts, .. }                                            =
    built = format_template parts indent false
    | built.1.is_empty () =
      return format! \-> "format!(\"{built.0}\")"
    joined = built.1.join ", "
    format! \-> "format!(\"{built.0}\", {joined})"
  | e is Expr::MethodRef { name, .. }                                             = method_ref name (&[]) indent
  | e is Expr::TryBlock { body, .. }                                              =
    _bind = BindScope::enter BindMode::Question
    try_block body indent
  | e is Expr::AsyncBlock { body, is_move, .. }                                   =
    _bind = BindScope::enter BindMode::Await
    marker =
      | *is_move = "async move"
      | _        = "async"
    format! \-> "{marker} {emit_block (&None) body indent}"
  | e is Expr::BindBlock { method, body, .. }                                     = bind_block method (&body.stmts) indent
  | e is Expr::Do { form, .. }                                                    = do_block $ *form
  | e is Expr::UnsafeBlock { body, .. }                                           = emit_unsafe_block body indent
  | e is Expr::Tuple { items, .. }                                                =
    inner = expr_list items indent
    | items.len () == 1 =
      return format! \-> "({inner},)"
    format! \-> "({inner})"
  | e is Expr::ArrayRepeat { value, count, .. }                                   =
    v = emit_expr (unparen value) indent
    n = emit_expr (unparen count) indent
    format! \-> "[{v}; {n}]"
  | e is Expr::BinaryBuild { fields, tail, .. }                                   = emit_binary_build fields (tail.as_deref ()) indent
  | e is Expr::RawLit { text, .. }                                                = text.clone ()
  | e is Expr::Num { text, .. }                                                   = text.clone ()
  | e is Expr::Quantity { value, unit, .. }                                       =
    number = emit_expr value indent
    | unit.dimension.is_dimensionless () = number
    | _                                  = format! \-> "{unit.dimension.rust_name ()}({number})"
  | e is Expr::Bool { value, .. }                                                 = value.to_string ()
  | e is Expr::Char { value, .. }                                                 = format! \-> "{value | ?}"
  | e is Expr::Ident i                                                            = binding_text $ &i.text
  | e is Expr::Path { text, .. }                                                  = binding_text text
  | e is Expr::SelfField { name, .. }                                             = format! \-> "self.{(member_word (&name.text))}"
  | e is Expr::SelfType { name, .. }                                              = format! \-> "Self::{(member_word (&name.text))}"
  | e is Expr::Paren { inner, .. } && inner.as_ref () is Expr::Is { .. }          = emit_expr inner indent
  | e is Expr::Paren { inner, .. }                                                = format! \-> "({emit_expr inner indent})"
  | e is Expr::Unary { op, operand, .. }                                          = format! \-> "{.rust_text op}{emit_expr operand indent}"
  | e is Expr::Over { selector, function, place, .. }                             = emit_over selector function place indent
  | e is Expr::UserBinary { target, lhs, rhs, .. }                                =
    left  = emit_expr lhs indent
    right = emit_expr rhs indent
    format! \-> "{target}({left}, {right})"
  | e is Expr::Binary { .. } && e.comparison_chain ().is_some ()                  = emit_chain e indent
  | e is Expr::Binary { op, lhs, rhs, .. } && *op == BinaryOp::Coalesce           = coalesce lhs rhs indent
  | e is Expr::Binary { op, lhs, rhs, .. } && *op == BinaryOp::Catch              = catch_fallback lhs rhs indent
  | e is Expr::Binary { op, lhs, rhs, .. }                                        =
    | op.rust_text () is Some text && op.is_range () =
      left  = emit_expr lhs indent
      right = emit_expr rhs indent
      format! \-> "{left}{text}{right}"
    | op.rust_text () is Some text                   =
      left  = left_of op lhs indent
      right = emit_expr rhs indent
      format! \-> "{left} {text} {right}"
    | op.rust_text () is None                        = format! \-> "compile_error!(\"`{op | ?}` is parsed but not yet lowered\")"
  | e is Expr::Field { recv, name, span }                                         =
    head = receiver recv indent
    | crate::method::MethodScope::is_method $ *span = format! \-> "{head}.{(member_word (&name.text))}()"
    | _                                             = format! \-> "{head}.{(member_word (&name.text))}"
  | e is Expr::Dot { recv, name, args, .. }                                       = emit_dot recv name args indent
  | e is Expr::Index { recv, index, .. }                                          =
    head = receiver recv indent
    at   = emit_expr index indent
    format! \-> "{head}[{at}]"
  | e is Expr::Call { callee, args, .. } && is_print_call (callee.as_ref ()) args = macro_call "println" args indent
  | e is Expr::Call { callee, args, is_dollar, .. }                               =
    lone_unit =
      | args.as_slice () is [Expr::Unit { .. }] = true
      | _                                       = false
    | args.is_empty () || lone_unit                                                                                              =
      named =
        | callee.as_ref () is Expr::Ident name        = Some $ name.text.as_str ()
        | callee.as_ref () is Expr::Path { text, .. } = Some $ text.as_str ()
        | _                                           = None
      | named is Some name && (BindingScope::kind_of name).is_some () =
        return binding_text name
    | *is_dollar && unparen callee is Expr::Call { callee = inner, args = inner_args, .. } && unparen inner is Expr::Path { .. } =
      mut flattened = inner_args.clone ()
      flattened.extend (args.iter ().cloned ())
      return emit_application inner (&flattened) indent

    | callee.as_ref () is Expr::Field { recv, name, span } && crate::method::MethodScope::is_method (*span) =
      plain = Expr::Field {
        recv = recv.clone (),
        name = name.clone (),
        span = (0, 0),
      }
      return emit_application (&plain) args indent
    emit_application callee args indent
  | e is Expr::Return { value, .. }                                               =
    | value is Some v = format! \-> "return {emit_expr v indent}"
    | value is None   = "return".to_string ()
  | e is Expr::Break { label, value, .. }                                         =
    mut out = "break".to_string ()
    | label is Some name = out.push_str (&format! \-> " '{name}")

    | value is Some v = out.push_str (&format! \-> " {emit_expr (unparen v) indent}")
    out
  | e is Expr::Continue { label, .. }                                             =
    | label is Some name = format! \-> "continue '{name}"
    | label is None      = "continue".to_string ()
  | e is Expr::Assign { target, op, value, .. }                                   =
    operator = (*op).map_or "" (\o -> o.rust_text ().unwrap_or "/* unsupported */")
    left     = emit_expr (unparen target) indent
    right    = emit_expr (unparen value) indent
    format! \-> "{left} {operator}= {right}"
  | e is Expr::MacroCall { name, args, .. }                                       = macro_call name args indent
  | e is Expr::RustHatch { code, .. }                                             = rust_hatch_text code indent
  | e is Expr::MacroVerbatim { name, open, body, indented, body_span, .. }        = macro_verbatim name (*open) body (*indented) body_span.0 indent
  | e is Expr::Await { pattern = None, value, .. }                                = format! \-> "{receiver (unparen value) indent}.await"
  | e is Expr::If { .. } or Expr::For { .. } or Expr::Loop { .. }                 = control_text e indent
  | e is Expr::Binding _                                                          = unlowerable "a binding"
  | e is Expr::Item { .. }                                                        = unlowerable "a declaration"
  | e is Expr::Draw { .. }                                                        = unlowerable "a `with` binder"
  | e is Expr::Await { pattern = Some _, .. }                                     = unlowerable "an `await` that binds"
```

`emit_binary_build` writes a binary construction `<<a:4, b:12>>` as a block filling a
zeroed byte array, run by run, with a tail appended when there is one
([doc 130](<../../../docs/130 - 132 - Little-Endian Binary Fields.md>)).

```voltaic
pub(crate) emit_binary_build : &[voltaic_ast::BitValue] -> Option (&Expr) -> usize -> String
emit_binary_build fields tail indent =
  widths : Vec (usize, voltaic_ast::Span) = (fields.iter ().map (\f -> (f.width, f.span))).collect ()
  Ok runs = voltaic_ast::bit_runs $ &widths else return String::from "compile_error!(\"a binary construction whose fields do not fill whole bytes\")"
  total = runs.last ().map_or 0 (\r -> r.1 / 8)
  inner = indent + RUST_INDENT
  mut lines : Vec String = Vec::new ()
  | tail.is_some () = lines.push (format! \-> "let mut __vlt_out: Vec<u8> = vec![0; {total}];")
  | _               = lines.push (format! \-> "let mut __vlt_out: [u8; {total}] = [0; {total}];")
  mut at : usize   = 0
  mut next : usize = 0
  mut r : usize    = 0
  loop
    | r == runs.len () =
      break
    run = runs[r]
    run_bits = run.1 - run.0
    run_type = voltaic_ast::unsigned_type run_bits
    mut terms : Vec String = Vec::new ()
    little = next < fields.len () && fields[next].order == voltaic_ast::ByteOrder::Little
    loop
      | at >= run.1 || next == fields.len () =
        break
      field = &fields[next]
      terms.push (bit_term field (run.1 - at - field.width) run_type run_bits inner)
      at += field.width
      next += 1
    first = run.0 / 8
    | run_bits == 8 =
      lines.push (format! \-> "__vlt_out[{first}] = {(terms[0])};")
      mut k = 1
      loop
        | k >= terms.len () =
          break
        lines.push (format! \-> "__vlt_out[{first}] |= {(terms[k])};")
        k += 1
    | _             =
      value =
        | terms.len () == 1 && terms[0].contains ' ' = format! \-> "({(terms[0])})"
        | terms.len () == 1                          = terms[0].clone ()
        | _                                          =
          lines.push (format! \-> "let mut __vlt_r{r}: {run_type} = {(terms[0])};")
          mut k = 1
          loop
            | k >= terms.len () =
              break
            lines.push (format! \-> "__vlt_r{r} |= {(terms[k])};")
            k += 1
          format! \-> "__vlt_r{r}"
      skip = voltaic_ast::unsigned_bytes run_bits - run_bits / 8
      bytes =
        | little && skip == 0 = format! \-> "{value}.to_le_bytes()"
        | little              = format! \-> "{value}.to_le_bytes()[..{(run_bits / 8)}]"
        | skip == 0           = format! \-> "{value}.to_be_bytes()"
        | _                   = format! \-> "{value}.to_be_bytes()[{skip}..]"
      lines.push (format! \-> "__vlt_out[{first}..{(run.1 / 8)}].copy_from_slice(&{bytes});")
    r += 1
  | tail is Some rest = lines.push (format! \-> "__vlt_out.extend_from_slice(&{(receiver rest inner)});")
  lines.push (String::from "__vlt_out")
  pad = " ".repeat inner
  body : Vec String = (lines.iter ().map (\l -> format! \-> "{pad}{l}")).collect ()
  close = " ".repeat indent
  format! \-> "{{\n{(.join "\n" body)}\n{close}}}"

bit_term : &voltaic_ast::BitValue -> usize -> &str -> usize -> usize -> String
bit_term field shift run_type run_bits indent =
  | &field.value is Expr::Num { text, .. } && voltaic_ast::literal_value text is Some value =
    placed = value << shift
    | run_bits == 8 =
      return format! \-> "0x{placed | 02X}"
    return format! \-> "0x{placed | X}_{run_type}"
  cast = format! \-> "{(receiver (&field.value) indent)} as {run_type}"
  mask = (1u128 << field.width) - 1
  | field.width == run_bits         = cast
  | shift == 0                      = format! \-> "{cast} & 0x{mask | X}"
  | shift + field.width == run_bits = format! \-> "({cast}) << {shift}"
  | _                               = format! \-> "({cast} & 0x{mask | X}) << {shift}"
```

`expr_list` writes comma-separated arguments and `field_value` a record field.

```voltaic
pub(crate) expr_list : &[Expr] -> usize -> String
expr_list args indent =
  lone_unit =
    | args is [Expr::Unit { .. }] = true
    | _                           = false
  | lone_unit =
    return String::new ()
  parts : Vec String = (args.iter ().map (\e -> emit_expr (unparen e) indent)).collect ()
  parts.join ", "

pub(crate) field_value : &FieldInit -> usize -> String
field_value f indent =
  | &f.value is Some e = emit_expr (unparen e) indent
  | &f.value is None   = voltaic_ast::rust_word $ &f.name.text

pub(crate) const FN_CALL_WIDTH : usize = 60
```

`macro_call` writes a macro call, folding a printing macro's string literal and its
arguments into one format string where it can.

```voltaic
pub(crate) macro_call : &str -> &[Expr] -> usize -> String
macro_call name args indent =
  | name == "assert" && args.len () == 1 =
    rewritten = assert_call (&args[0]) indent
    | !rewritten.starts_with "assert!" =
      return rewritten
  supplied  = macro_arguments name args indent
  arguments = supplied.join ", "
  one_line  = format! \-> "{name}!({arguments})"
  | !arguments.contains '\n' && arguments.len () <= FN_CALL_WIDTH =
    return one_line

  | supplied.last ().is_some_and (\a -> a.starts_with '{') =
    return one_line
  inner_pad = " ".repeat (indent + RUST_INDENT)
  close_pad = " ".repeat indent
  separator = format! \-> ",\n{inner_pad}"
  parts     = macro_arguments name args $ indent + RUST_INDENT
  before    = ((0..args.len ()).find (\i -> is_format_slot name $ *i)).map (\slot -> slot + 1)
  | before is Some n && packs_after (&parts) n (indent + RUST_INDENT) =
    halves = parts.split_at n
    head   = halves.0.join (&separator)
    tail   = halves.1.join ", "
    return format! \-> "{name}!(\n{inner_pad}{head},\n{inner_pad}{tail}\n{close_pad})"
  spread = parts.join (&separator)
  format! \-> "{name}!(\n{inner_pad}{spread}\n{close_pad})"

packs_after : &[String] -> usize -> usize -> bool
packs_after parts before inner =
  halves = parts.split_at before
  rest   = halves.1
  packed = rest.join ", "
  !rest.is_empty () && rest.iter ().all (\p -> simple_text p) && inner + packed.len () <= MAX_WIDTH

simple_text : &str -> bool
simple_text text =
  body        = ((text.trim_start_matches '&').trim_start_matches '*').trim_start_matches '-'
  starts_well = body.chars ().next ().is_some_and (\c -> c.is_alphanumeric () || c == '_')
  starts_well && !body.contains ".." && body.chars ().all (\c -> c.is_alphanumeric () || c == '_' || c == ':' || c == '.')

is_print_call : &Expr -> &[Expr] -> bool
is_print_call (Expr::Ident name) args = name.text == "print" && args.len () == 1 && is_string_literal (unparen $ &args[0])
is_print_call _ _ = false

is_string_literal : &Expr -> bool
is_string_literal (Expr::StrLit { .. }) = true
is_string_literal (Expr::StrInterp { .. }) = true
is_string_literal _ = false

pub(crate) is_format_slot : &str -> usize -> bool
is_format_slot name index =
  short = (name.rsplit "::").next ().unwrap_or name
  slot =
    | ["println", "print", "eprintln", "eprint", "format", "format_args", "panic", "unreachable", "todo", "unimplemented"].contains (&short) = 0
    | ["write", "writeln", "assert", "debug_assert"].contains (&short)                                                                       = 1
    | ["assert_eq", "assert_ne", "debug_assert_eq", "debug_assert_ne"].contains (&short)                                                     = 2
    | _                                                                                                                                      =
      return false
  index == slot

macro_arguments : &str -> &[Expr] -> usize -> Vec String
macro_arguments name args indent =
  mut supplied : Vec String = Vec::new ()
  mut at : usize            = 0
  loop
    Some arg = args.get at else break
    rest = &args[at + 1..args.len ()]
    | woven arg rest indent is Some filled =
      supplied.extend filled
      at += rest.len ()
    | _                                    = supplied.extend (macro_argument arg (is_format_slot name at) (rest.len ()) indent)
    at += 1
  supplied

woven : &Expr -> &[Expr] -> usize -> Option (Vec String)
woven arg rest indent =
  Expr::StrInterp {
    parts,
    ..
  } = unparen arg else return None
  taken = (parts.iter ().filter (\part -> is_empty_hole part)).count ()
  mixed = taken > 0 && parts.iter ().any (\part -> is_computed_hole part indent)
  | !mixed || rest.len () > taken =
    return None
  built        = format_template parts indent false
  mut computed = built.1.into_iter ()
  mut fills    = rest.iter ()
  mut out      = vec! \-> format! \-> "\"{built.0}\""
  mut it = parts.iter ()
  loop
    Some part = it.next () else break
    | is_empty_hole part =
      Some fill = fills.next () else continue
      out.extend (macro_argument fill false 0 indent)
      continue

    | is_computed_hole part indent =
      Some value = computed.next () else continue
      out.push value
  Some out

pub(crate) macro_argument : &Expr -> bool -> usize -> usize -> Vec String
macro_argument arg format_slot trailing indent =
  | unparen arg is Expr::StrLit { value, .. } && format_slot = vec! \-> double_braces $ &rust_escapes value
  | unparen arg is Expr::StrLit { value, .. }                = vec! \-> rust_escapes value
  | unparen arg is Expr::StrInterp { parts, .. }             =
    taken        = (parts.iter ().filter (\part -> is_empty_hole part)).count ()
    built        = format_template parts indent (trailing > taken)
    mut supplied = vec! \-> format! \-> "\"{built.0}\""
    supplied.extend built.1
    supplied
  | unparen arg is other                                     = vec! \-> emit_expr other indent
```

`method_ref` writes a method reference as a closure, `missing_arity` counts how many
arguments a call leaves out, `emit_over` writes an `over` update, and `emit_section` an
operator section as a closure.

```voltaic
pub(crate) method_ref : &Ident -> &[Expr] -> usize -> String
method_ref name args indent =
  Some split = args.split_last () else
    param = closure_param 0
    body  = format! \-> "{param}.{(member_word (&name.text))}()"
    return closure (&[param]) $ &body
  recv = receiver split.0 indent
  rest = expr_list split.1 indent
  format! \-> "{recv}.{(member_word (&name.text))}({rest})"

pub(crate) missing_arity : &Expr -> &[Expr] -> Option usize
missing_arity callee args =
  Expr::Ident name = unparen callee else return None
  arity = (ArityScope::arity_of $ &name.text)?
  lone_unit =
    | args is [Expr::Unit { .. }] = true
    | _                           = false
  | args.is_empty () || lone_unit =
    return None
  (args.len () < arity).then (\-> arity - args.len ())

pub(crate) emit_over : &[Ident] -> &Expr -> &Expr -> usize -> String
emit_over selector function place indent =
  mut chain = place.clone ()
  mut it = selector.into_iter ()
  loop
    Some name = it.next () else break
    chain := Expr::Field {
      recv = Box::new chain,
      name = name.clone (),
      span = place.span (),
    }
  target = emit_expr (&chain) indent
  applied = Expr::Call {
    callee = Box::new $ function.clone (),
    args = vec! \-> chain.clone (),
    is_dollar = false,
    span = function.span (),
  }
  value = emit_expr (&applied) indent
  format! \-> "{target} = {value}"

pub(crate) receiver : &Expr -> usize -> String
receiver e indent =
  bare = unparen e
  | lazy_name bare is Some name =
    return path_word name
  text = emit_expr bare indent
  | wraps_as_receiver bare =
    return format! \-> "({text})"
  text

pub(crate) emit_section : &Section -> usize -> String
emit_section section indent =
  param = closure_param 0
  body =
    | section is Section::Field path            =
      joined : Vec String = (path.iter ().map (\n -> member_word $ &n.text)).collect ()
      called =
        | path.len () == 1 && crate::method::MemberScope::is_known (&path[0].text) = "()"
        | _                                                                        = ""
      format! \-> "{param}.{(.join "." joined)}{called}"
    | section is Section::Right { op, operand } =
      value = emit_expr (unparen operand) indent
      | op.compare_method () is Some method = format! \-> "{param}.{method}(&{value})"
      | op.compare_method () is None        =
        spelling = op.rust_text ().unwrap_or "/* unsupported */"
        format! \-> "{param} {spelling} {value}"
    | section is Section::Left { op, operand }  =
      value = emit_expr (unparen operand) indent
      | op.flipped ().and_then voltaic_ast::BinaryOp::compare_method is Some method = format! \-> "{param}.{method}(&{value})"
      | op.flipped ().and_then voltaic_ast::BinaryOp::compare_method is None        =
        spelling = op.rust_text ().unwrap_or "/* unsupported */"
        format! \-> "{value} {spelling} {param}"
  closure (&[param]) $ &body
```

The helpers below write comparison chains as `&&` of pairs, operands with the parentheses
Rust's precedence needs, and the synthetic expressions the other emitters build.

```voltaic
pub(crate) sole_expression : &Guard -> usize -> Option String
sole_expression row indent = .map (\e -> emit_expr (unparen e) indent) $ row.body.sole_expression ()

pub(crate) parenthesised_field : &Expr -> bool
parenthesised_field callee =
  | callee is Expr::Paren { inner, .. } =
    | unparen inner is Expr::Field { .. } = true
    | _                                   = false
  | _                                   = false

ends_in_cast : &Expr -> bool
ends_in_cast (Expr::Cast { .. }) = true
ends_in_cast (Expr::Binary { rhs, .. }) = ends_in_cast rhs
ends_in_cast (Expr::Unary { operand, .. }) = ends_in_cast operand
ends_in_cast _ = false

emit_chain : &Expr -> usize -> String
emit_chain e indent =
  Some (first, links) = e.comparison_chain () else return String::new ()
  chain_from (left_of (&links[0].0) first indent) (&links) 0 indent

chain_from : String -> &[(BinaryOp, &Expr)] -> usize -> usize -> String
chain_from left links at indent =
  op      = links[at].0
  operand = links[at].1
  text    = op.rust_text ().unwrap_or "<"
  | at + 1 == links.len () =
    return format! \-> "{left} {text} {(emit_expr operand indent)}"
  | plain_operand operand  =
    middle = emit_expr operand indent
    rest   = chain_from (middle.clone ()) links (at + 1) indent
    return format! \-> "{left} {text} {middle} && {rest}"
  inner_pad = " ".repeat (indent + RUST_INDENT)
  close_pad = " ".repeat indent
  name      = format! \-> "__vlt_m{at + 1}"
  bound     = emit_expr operand $ indent + RUST_INDENT
  held =
    | wraps_as_receiver operand = format! \-> "&({bound})"
    | _                         = format! \-> "&{bound}"
  rest = chain_from (format! \-> "*{name}") links (at + 1) $ indent + RUST_INDENT
  format! \-> "{{\n{inner_pad}let {name} = {held};\n{inner_pad}{left} {text} *{name} && {rest}\n{close_pad}}}"

plain_operand : &Expr -> bool
plain_operand (Expr::Ident _ or Expr::Path { .. } or Expr::Num { .. } or Expr::Bool { .. } or Expr::Char { .. } or Expr::StrLit { .. } or Expr::SelfField { .. }) = true
plain_operand (Expr::Paren { inner, .. }) = plain_operand inner
plain_operand _ = false

left_of : &BinaryOp -> &Expr -> usize -> String
left_of op lhs indent =
  | (*op == BinaryOp::Lt || *op == BinaryOp::Shl) && ends_in_cast lhs = format! \-> "({(emit_expr lhs indent)})"
  | _                                                                 = emit_expr lhs indent

pub(crate) unparen : &Expr -> &Expr
unparen expr =
  | expr is Expr::Paren { inner, .. } = unparen inner
  | expr is other                     = other

@cfg test
ident : &str -> Expr
ident text = Expr::Ident (voltaic_ast::Ident {
  text = text.to_string (),
  span = (0, 0),
})

@cfg test
paren : Expr -> Expr
paren inner = Expr::Paren {
  inner = Box::new inner,
  span = (0, 0),
}

test "strips one layer"
  assert_eq! \-> unparen $ &paren (ident "x") \-> &ident "x"

test "strips every layer"
  assert_eq! \-> unparen $ &paren (paren $ paren $ ident "x") \-> &ident "x"

test "leaves an unparenthesised expression alone"
  assert_eq! \-> unparen $ &ident "x" \-> &ident "x"
```

`emit_with_map` is the full entry point. It installs the tables the emitters consult while
the program is written (arities, module-scope bindings, pattern synonyms, phantom fields
and declared members), writes the items, the unit types and the trailing comments, and
returns the text with its source map.

```voltaic
pub emit_with_map : &Program -> &str -> &str -> (String, SourceMap)
emit_with_map program source source_path =
  _arity    = ArityScope::enter $ ArityTable::from_items $ &program.items
  _bindings = BindingScope::enter $ BindingTable::from_items $ &program.items
  _synonyms = SynonymScope::enter $ SynonymTable::from_items $ &program.items
  _phantoms = crate::pattern::PhantomScope::enter $ crate::pattern::PhantomTable::from_items $ &program.items
  _members  = crate::method::MemberScope::enter $ crate::method::MemberTable::from_items $ &program.items
  mut out   = Sink::new source
  emit_items (&mut out) (&program.items) 0
  crate::unit::emit_units (&mut out) (&program.units)
  out.unmark ()
  emit_trailing_trivia (&mut out) (&program.trailing)
  loop
    | !out.ends_with "\n\n" =
      break
    out.pop ()
  | !out.is_empty () && !out.ends_with "\n" = out.push '\n'
  out.finish source_path

emit_mode : &Expr -> &str -> usize -> String
emit_mode inner mode indent =
  held =
    | wraps_as_receiver inner = format! \-> "({emit_expr inner indent})"
    | _                       = emit_expr inner indent
  | mode is "clone" && (lazy_name $ unparen inner).is_some () = format! \-> "{receiver inner indent}.clone()"
  | mode is "clone"                                           = format! \-> "{held}.clone()"
  | mode is "shared"                                          = format! \-> "&{held}"
  | mode is "unique"                                          = format! \-> "&mut {held}"
  | _                                                         = held

pub(crate) wraps_as_receiver : &Expr -> bool
wraps_as_receiver e =
  | e is Expr::Try { .. } =
    return false

  | e is Expr::Call { callee, args, .. } =
    return (missing_arity callee args).is_some ()

  | e is Expr::Binary { .. } or Expr::Unary { .. } or Expr::Ascribe { .. } or Expr::Cast { .. } or Expr::ModeAscribe { .. } or Expr::Lambda { .. } or Expr::Case { .. } or Expr::Ladder { .. } or Expr::Record { .. } or Expr::Section { .. } or Expr::MethodRef { .. } or Expr::Comprehension { .. } = true
  | _                                                                                                                                                                                                                                                                                                 = false

pub(crate) at_line_start : String -> usize -> String
at_line_start text indent =
  marker = format! \-> "\n{(" ".repeat (indent + RUST_INDENT))}."
  Some newline = text.find '\n' else return text
  halves = text.split_at newline
  | !halves.1.starts_with (&marker) || newline > RUST_INDENT =
    return text
  format! \-> "{halves.0}{(halves.1.trim_start ())}"
```
