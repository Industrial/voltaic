# The `parameter` lowering

A class instance in the `parameter` form describes a computation that threads a state:
a function returning such a type becomes a function that takes the state by reference
and returns the plain value. This pass rewrites those functions and their calls.
[doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) is the design; [`lowering`](lowering.vlt.md) reads the instances.

`Threads` is the walk's state: the functions that thread a state, with their arity and
constructor, the places such a function is named, the places one is called, and the
refusals. A function named but never called at that place was used as a value, which
`finish` reports.

```voltaic
import voltaic_ast.Span
import voltaic_lattice.Ty

pub STATE : &str = "__vlt_state"

@derive Debug Clone PartialEq Eq
pub data Threads
  stateful (Vec (String, usize, String))
  named    (RefCell (Vec (Span, String)))
  called   (RefCell (Vec Span))
  open     (RefCell (Vec Unresolved))

  finish : Self -> Vec Unresolved
  finish =
    called_local = called.into_inner!
    open_local   = open.into_inner!
    each = named.into_inner!.into_iter!
    loop
      Some named_local = each.next! else break
      | not called_local.contains (&named_local.0) = open_local.push (stray (&named_local.1) named_local.0)
    open_local

  arity : &str -> Option usize
  arity name = 'done
    each = stateful.iter!
    loop
      Some s = each.next! else break
      | s.0 == name =
        break 'done Some s.1
    None

  refuse : String -> Span -> &str -> ()
  refuse shown span name = open.borrow_mut!.push (Unresolved
    name: name.to_string!
    shown: shown
    span: span
    code: Code.ParameterPosition
    related: Vec.new!)

  threaded : &Expr -> Expr
  threaded e =
    | e is Expr.Paren { inner, span }                                                                 = Expr.Paren {
      inner = Box.new $ it.threaded inner,
      span = *span,
    }
    | e is Expr.Ident id and it.arity (&id.text) == Some 0                                          = Expr.Call {
      callee = Box.new $ e.clone!,
      args = vec $ state_at id.span,
      is_dollar = false,
      span = id.span,
    }
    | e is Expr.Call { callee, args, is_dollar, span } and it.callee_arity callee == Some args.len! =
      mut more = args.clone!
      more.push (state_at $ *span)
      Expr.Call {
        callee = callee.clone!,
        args = more,
        is_dollar = *is_dollar,
        span = *span,
      }
    | _                                                                                               = e.clone!

  callee_arity : &Expr -> Option usize
  callee_arity callee = 'done
    Expr.Ident id = callee else break 'done None
    it.arity (&id.text)
```

`thread` collects the functions whose written return type is headed by a `parameter`
instance's constructor, lowers each, and then rewrites every call in the rest of the
program. An instance stacked over another `parameter` instance is refused.

```voltaic
pub thread : &mut Program -> &[Oracle] -> Vec Unresolved
thread program oracles =
  carriers : Vec (&Oracle) = (oracles.iter!.filter (o -> o.lowering.access!.is_some!)).collect!
  | carriers.is_empty! = Vec.new!
  | _                  =
    stateful = Vec.new!
    it = program.items.iter!
    loop
      Some item = it.next! else break
      | item is Item.Fn f and carrier f carriers.as_slice! is Some oracle = stateful.push (f.name.text.clone!, f.sig.params.len!, oracle.constructor.clone!)
    threads = Threads
      stateful: stateful
      named: RefCell.new $ Vec.new!
      called: RefCell.new $ Vec.new!
      open: RefCell.new $ Vec.new!
    it = carriers.iter!
    loop
      Some oracle = it.next! else break
      | oracle.lowering.base! is Some base and carriers.iter!.any (o -> o.constructor == base) = threads.open.borrow_mut!.push (Unresolved
        name: oracle.constructor.clone!
        shown: format "`{oracle.constructor}` stacks over `{base}`, which is itself a `parameter` instance's type, and only a statement-form base is admitted"
        span: oracle.span
        code: Code.LoweringShape
        related: Vec.new!)
    it = program.items.iter_mut!
    loop
      Some item = it.next! else break
      | item is Item.Fn f and carrier f carriers.as_slice! is Some oracle = lower f oracle $ threads
    kinded = crate.lowering.kinded_classes program
    it = program.items.iter_mut!
    loop
      Some item = it.next! else break
      | not crate.lowering.erased item kinded.as_slice! = crate.visit.rewrite_item item (Pass.Thread $ &threads)
    threads.finish!
```

`carrier` finds the oracle for a function by the head of its return type.

```voltaic
carrier : &FnDecl -> &[&'a Oracle] -> Option (&'a Oracle)
carrier f carriers =
  written = f.sig.ret.as_ref!?
  head    = head_of $ &written.text
  (carriers.iter!.find (o -> o.constructor == head)).copied!

head_of : &str -> Option String
head_of text =
  | voltaic_lattice.from_text text is Ty.Con { name, .. } = Some name
  | _                                                     = None
```

`lower` rewrites one function to take the state, named `__vlt_state`, and to run the
rows of its body as statements that pass the state on.

```voltaic
lower : &mut FnDecl -> &Oracle -> &Threads -> ()
lower f oracle threads = 'done
  | f.sig.ret.clone! is Some written =
    | oracle.lowering.access! is Some access =
      parts = arguments $ &written.text
      | parts.len! != oracle.rest.len! + 1 =
        threads.refuse (format "`{f.name.text}` returns `{written.text}`, and `{oracle.constructor}`'s instance gives it its element and {oracle.rest.len!} more") written.span (&f.name.text)
        ()
      | _                                  =
        base = oracle.lowering.base!
        element =
          | base is Some head =
            carried = vec $ parts[0].clone!
            carried.extend (parts[2..parts.len!].iter!.cloned!)
            format "{head}<{(.join ", " carried)}>"
          | base is None      = parts[0].clone!
        it = f.sig.params.iter!
        loop
          Some p = it.next! else break
          | &p.ty is Some ty and mentions (&ty.text) (&oracle.constructor) =
            threads.refuse (format "`{p.name.text}` is a `{oracle.constructor}` value, which `parameter` lowering writes as a function of the state, so it is never passed as an argument: call the function that makes it in a `do` row") p.span (&p.name.text)
            break 'done ()
        | f.clauses.len! != 1 =
          threads.refuse (format "`{f.name.text}` returns `{oracle.constructor}`, so it gains a state parameter, and only a function of one equation takes one") f.name.span (&f.name.text)
          ()
        | _                   =
          | (body_of (&mut f.clauses[0]) threads $ base.is_some!) is Some name =
            at = f.name.span
            f.sig.params.push (Param
              name: Ident text: name.clone! span: at
              ty: Some (TypeExpr text: (format "{access.reference!}{parts[1]}") span: written.span)
              span: at)
            f.clauses[0].patterns.push (Pattern.Binding (Ident text: name span: at))
            f.sig.ret = Some (TypeExpr text: element span: written.span)
            ()
          | _                                                                  =
            threads.refuse (format "`{f.name.text}` returns `{oracle.constructor}`, so it gains a state parameter, and a guarded equation has no one body to take it") f.name.span (&f.name.text)
            ()
          ()
        ()
      ()
    | _                                      = ()
    ()
  | _                                = ()

body_of : &mut Clause -> &Threads -> bool -> Option String
body_of clause threads stacked =
  | &mut clause.body is ClauseBody.Plain block =
    | block.stmts.pop! is Some last =
      | &last.expr is Expr.Lambda { params, body, .. } and params.len! == 1 and block.stmts.is_empty! =
        | body.as_ref! is Expr.Block { label = None, body = inner, .. } = block.stmts.extend (inner.stmts.iter!.cloned!)
        | body.as_ref! is other                                         = block.stmts.push (kept other.clone! $ &last)
        Some $ params[0].name.text.clone!
      | &last.expr is Expr.Do { body, .. }                                                            =
        rows = rows_of body threads stacked
        | not rows.is_empty! =
          rows[0].leading = last.leading.clone!
        block.stmts.extend rows
        Some $ STATE.to_string!
      | &last.expr is other                                                                           =
        block.stmts.push (kept (threads.threaded other) $ &last)
        Some $ STATE.to_string!
    | _                             = Some $ STATE.to_string!
  | _                                          = None

kept : Expr -> &Stmt -> Stmt
kept expr was = Stmt expr: expr span: was.span leading: was.leading.clone! trailing: was.trailing.clone!

rows_of : &Block -> &Threads -> bool -> Vec Stmt
rows_of written threads stacked =
  body =
    | stacked = voltaic_emit.sequenced written
    | _       = written.clone!
  out = Vec.new!
  it = body.stmts.iter!
  loop
    Some stmt = it.next! else break
    expr =
      | &stmt.expr is Expr.Await { pattern = Some bound, value, span } = Expr.Binding $ Box.new (Binding
        pattern: bound.clone!
        ty: None
        value: taken (threads.threaded value) stacked
        is_mut: false
        r#otherwise: None
        span: *span)
      | &stmt.expr is Expr.Await { pattern = None, value, .. }         = taken (threads.threaded value) stacked
      | &stmt.expr is Expr.Draw { name, value, span }                  = Expr.Binding $ Box.new (Binding
        pattern: Pattern.Binding $ name.clone!
        ty: None
        value: threads.threaded value
        is_mut: false
        r#otherwise: None
        span: *span)
      | &stmt.expr is other                                            = threads.threaded other
    out.push (kept expr stmt)
  out

taken : Expr -> bool -> Expr
taken value stacked =
  | not stacked = value
  | _           =
    span = value.span!
    Expr.Try
      inner: Box.new value
      span: span

state_at : Span -> Expr
state_at at = Expr.Ident (Ident text: STATE.to_string! span: at)
```

`stray_site` is the hook that records where a threaded function is named and where it
is called.

```voltaic
stray : &str -> Span -> Unresolved
stray name at = Unresolved
  name: name.to_string!
  shown: format "`{name}` returns a `parameter` instance's type, which is written as a function taking the state, so it is called as a row of a `do`, or with the state as its last argument"
  span: at
  code: Code.ParameterPosition
  related: Vec.new!

pub(crate) stray_site : &mut Expr -> &Threads -> ()
stray_site e threads =
  | e is Expr.Ident id                  =
    | (threads.arity (&id.text)).is_some! = threads.named.borrow_mut!.push (id.span, id.text.clone!)
    ()
  | e is Expr.Call { callee, args, .. } =
    | callee.as_ref! is Expr.Ident id and threads.arity (&id.text) is Some declared =
      threads.called.borrow_mut!.push id.span
      | args.len! != declared + 1 = threads.open.borrow_mut!.push (stray (&id.text) id.span)
    ()
  | _                                   = ()
```

`arguments` splits the arguments out of a type's text, and `mentions` tests for a name
as a whole word.

```voltaic
pub(crate) arguments : &str -> Vec String
arguments text =
  trimmed = text.trim!
  | trimmed.find '<' is Some open =
    | not trimmed.ends_with '>' = Vec.new!
    | _                         =
      inner : Vec char = trimmed[open + 1..trimmed.len! - 1].chars!.collect!
      found = Vec.new!
      depth = 0
      current = String.new!
      at = 0
      loop
        | not (at < inner.len!) =
          break
        c = inner[at]
        | c == '-' and at + 1 < inner.len! and inner[at + 1] == '>' =
          current.push_str "->"
          at += 2
          ()
        | _                                                         =
          | c == '<' or c == '(' or c == '[' =
            depth += 1

          | c == '>' or c == ')' or c == ']' =
            depth -= 1

          | c == ',' and depth == 0 =
            found.push (current.trim!.to_string!)
            current = String.new!
          | _                       = current.push c
          at += 1
      found.push (current.trim!.to_string!)
      found
  | _                             = Vec.new!

pub(crate) mentions : &str -> &str -> bool
mentions text head = 'done
  it = text.match_indices head
  loop
    Some pair = it.next! else break
    before = text[0..pair.0].chars!.next_back!
    after  = text[pair.0 + head.len!..text.len!].chars!.next!
    clear  = before.is_none_or (c -> not (c.is_alphanumeric! or c == '_' or c == ':'))
    | clear and after == Some '<' =
      break 'done true
  false

test "a type's arguments split at its top-level commas only"
  assert_eq ((arguments "State<(u32, u32), Counter>").join "|") "(u32, u32)|Counter"
  assert_eq ((arguments "State<&s, s>").join "|") "&s|s"
  assert_eq ((arguments "Reader<impl Fn(u8) -> u8, Config>").join "|") "impl Fn(u8) -> u8|Config"
  assert $ (arguments "u32").is_empty!

test "a type mentions a constructor only where it is applied by that name"
  assert $ mentions "State<u8, Counter>" "State"
  assert $ mentions "Vec<State<u8, s>>" "State"
  assert $ not mentions "MyState<u8, s>" "State"
  assert $ not mentions "State" "State"
```
