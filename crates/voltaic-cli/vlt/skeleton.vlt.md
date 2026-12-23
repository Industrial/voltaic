# The program skeleton

A skeleton is a function reduced to what a reader or an agent needs to follow it: the
values it binds, the calls it makes and whether each resolves, its branches, loops and
closures, each with its place in the `.vlt`. It is a JSON document written beside the
generated Rust as `.skel.json`, and `voltaic explain` prints it. The schema is
[doc 120 §2](<../../../docs/120 - 122 - Program Skeleton.md#2-the-schema>).

```voltaic
@!voltaic::propagate

import serde_json::{Map, Value}
import voltaic_ast::{Block, ClassMember, ClauseBody, Condition, ConditionOperand, DoForm, Expr, FnDecl, Guard, Item, Program, Qualifier, Section, Span, Stmt, StrInterpPart}

pub(crate) const VERSION : u64 = 1
```

A `Context` is what every node of a file's skeleton is resolved against: the source, the
functions the file defines, those written before specialisation, the names its
dependencies export, its imports and the members it can call. `resolves`, `path_of` and
`span_of` answer whether a name is known, the path it was imported from, and a span's
lines and columns.

```voltaic
pub(crate) data Context
  pub(crate) source   String
  pub(crate) defined  (Vec String)
  pub(crate) written  (Vec String)
  pub(crate) external (Vec String)
  pub(crate) imports  (Vec (String, String))
  pub(crate) members  (Vec String)

  pub(crate) resolves : &str -> bool
  resolves name = defined.iter ().any (\d -> d == name) || external.iter ().any (\e -> e == name)

  pub(crate) path_of : &str -> Option String
  path_of name = (imports.iter ().find (\pair -> pair.1 == name && pair.0 != name)).map (\pair -> pair.0.clone ())

  pub(crate) span_of : Span -> Value
  span_of at =
    | at.1 > source.len () || at.0 > at.1 =
      return Value::Null
    start     = voltaic_diag::line_col (&source) at.0
    end       = voltaic_diag::line_col (&source) at.1
    mut place = Map::new ()
    put (&mut place) "line" $ Value::from start.0
    put (&mut place) "column" $ Value::from start.1
    put (&mut place) "end_line" $ Value::from end.0
    put (&mut place) "end_column" $ Value::from end.1
    Value::Object place
```

A `Scope` is what is bound at a point in a function: its arguments, its values, local
functions, and the method a `do` block binds through.

```voltaic
@derive Clone
data Scope
  arguments (Vec String)
  values    (Vec String)
  functions (Vec String)
  method    (Option String)
```

`function_names` lists a file's functions by their qualified names. `context_of` builds
the context, reading the dependencies' signatures through Lattice, and `qualified`
writes `Owner::name` for a member.

```voltaic
pub(crate) function_names : &Program -> Vec String
function_names program =
  mut names = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f = names.push (qualified f None)
  names

pub(crate) context_of : &Program -> &str -> &Path -> &[String] -> Context
context_of program source at written =
  imported    = voltaic_driver::dependency_signatures program at
  known       = voltaic_lattice::collect_with program (&imported)
  mut defined = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f           = defined.push (qualified f None)
    | item is Item::Instance block =
      mut it1 = block.members.iter ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f = defined.push (qualified f $ Some $ &block.target.head.text)
    | item is Item::Extern block   =
      mut it1 = block.decls.iter ()
      loop
        Some f = it1.next () else break
        defined.push (f.name.text.clone ())
    | _                            = ()
  members = ((known.members.iter ().chain (known.foreign.iter ())).map (\m -> m.name.clone ())).collect () : Vec String
  Context {
    source = source.to_string (),
    defined,
    written = written.to_vec (),
    external = (imported.external.iter ().map (\e -> e.0.clone ())).collect (),
    imports = voltaic_driver::imported_paths program,
    members,
  }

qualified : &FnDecl -> Option (&str) -> String
qualified f target =
  | &f.owner is Some owner = format! \-> "{owner.text}::{f.name.text}"
  | target is Some named   = format! \-> "{named}::{f.name.text}"
  | _                      = f.name.text.clone ()
```

`skeleton_of` is the document for a file: a version, the file, and one entry per function
and instance member. `function_of` writes a function's entry: an equation with one plain
body is walked directly, and several equations or guards become one branch with an arm
each. A specialised copy, or a function copied from an import, carries its `origin`,
which `origin_of` and `template_of` work out from its generated name
([doc 120 §4](<../../../docs/120 - 122 - Program Skeleton.md#4-after-specialisation>)).

```voltaic
pub(crate) skeleton_of : &Program -> &str -> &Path -> String -> &[String] -> Value
skeleton_of program source at shown written =
  context       = context_of program source at written
  mut functions = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f           = functions.push (function_of f None (&context) $ &shown)
    | item is Item::Instance block =
      mut it1 = block.members.iter ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f = functions.push (function_of f (Some $ &block.target.head.text) (&context) $ &shown)
    | _                            = ()
  mut document = Map::new ()
  put (&mut document) "skeleton" $ Value::from VERSION
  put (&mut document) "file" $ Value::String shown
  put (&mut document) "functions" $ Value::Array functions
  Value::Object document

pub(crate) function_of : &FnDecl -> Option (&str) -> &Context -> &str -> Value
function_of f target context shown =
  name      = qualified f target
  mut entry = Map::new ()
  put (&mut entry) "name" $ Value::String $ name.clone ()
  put (&mut entry) "file" $ Value::String $ shown.to_string ()
  put (&mut entry) "span" $ context.span_of f.span
  | origin_of (&name) f.span context is Some origin = put (&mut entry) "origin" origin
  mut scope = Scope {
    arguments = Vec::new (),
    values = Vec::new (),
    functions = Vec::new (),
    method = None,
  }
  mut body = Vec::new ()
  | (f.clauses.first ().filter (\_ -> f.clauses.len () == 1)).and_then (\c -> c.body.plain ()) is Some only =
    scope.arguments.extend (binders_of $ &f.clauses[0].patterns)
    wheres_into (f.clauses[0].wheres.as_slice ()) context (&mut scope) $ &mut body
    block_into only context (&mut scope) $ &mut body
  | _                                                                                                       =
    mut arms = Vec::new ()
    mut it = f.clauses.iter ()
    loop
      Some clause = it.next () else break
      mut inner = scope.clone ()
      inner.arguments.extend (binders_of $ &clause.patterns)
      mut nodes = Vec::new ()
      wheres_into (clause.wheres.as_slice ()) context (&mut inner) $ &mut nodes
      | &clause.body is ClauseBody::Plain block  =
        block_into block context (&mut inner) $ &mut nodes
        arms.push (arm clause.span nodes context)
      | &clause.body is ClauseBody::Guarded rows =
        mut it1 = rows.iter ()
        loop
          Some row = it1.next () else break
          mut guarded = nodes.clone ()
          mut again   = inner.clone ()
          guard_into row context (&mut again) $ &mut guarded
          arms.push (arm row.span guarded context)
    mut branch = node "branch" f.span context
    put (&mut branch) "condition" $ Value::Array $ Vec::new ()
    put (&mut branch) "arms" $ Value::Array arms
    body.push (Value::Object branch)
  put (&mut entry) "body" $ Value::Array body
  Value::Object entry

origin_of : &str -> Span -> &Context -> Option Value
origin_of name at context =
  copied   = name.starts_with "__vlt_"
  imported = at.1 > context.source.len ()
  | !copied && !imported =
    return None
  mut origin = Map::new ()
  held =
    | copied = template_of name context
    | _      = name.to_string ()
  put (&mut origin) "template" $ Value::String $ held.clone ()
  | copied = put (&mut origin) "instance" $ Value::String $ name["__vlt_".len () + held.len () + 1..name.len ()].to_string ()
  from =
    | (context.imports.iter ().find (\pair -> pair.1 == held)).map (\pair -> pair.0.clone ()) is Some path = path
    | _                                                                                                    = "local".to_string ()
  put (&mut origin) "from" $ Value::String from
  Some $ Value::Object origin

template_of : &str -> &Context -> Option String
template_of name context =
  mut best : Option String = None
  mut it = (context.defined.iter ().chain (context.written.iter ())).chain (context.imports.iter ().map (\pair -> &pair.1))
  loop
    Some candidate = it.next () else break
    | candidate.starts_with "__vlt_" || !name.starts_with (&format! \-> "__vlt_{candidate}_") =
      continue
    | best.as_ref ().is_none_or (\b -> b.len () < candidate.len ())                           = best := Some $ candidate.clone ()
  best
```

The helpers that build nodes: the binders of the parameters, an arm, a node with its kind
and span, a field, and a list of strings.

```voltaic
params_of : &FnDecl -> Vec String
params_of f =
  Some first = f.clauses.first () else return Vec::new ()
  binders_of $ first.patterns.as_slice ()

binders_of : &[voltaic_ast::Pattern] -> Vec String
binders_of patterns =
  mut names = Vec::new ()
  mut it = patterns.iter ()
  loop
    Some pattern = it.next () else break
    names.extend (pattern.binders ())
  names

arm : Span -> Vec Value -> &Context -> Value
arm at nodes context =
  mut entry = Map::new ()
  put (&mut entry) "span" $ context.span_of at
  put (&mut entry) "nodes" $ Value::Array nodes
  Value::Object entry

node : &str -> Span -> &Context -> Map String Value
node kind at context =
  mut entry = Map::new ()
  put (&mut entry) "kind" $ Value::String $ kind.to_string ()
  put (&mut entry) "span" $ context.span_of at
  entry

put : &mut Map String Value -> &str -> Value -> ()
put into key value =
  _ = into.insert (key.to_string ()) value
  ()

strings : &[String] -> Value
strings names = Value::Array $ (names.iter ().map (\n -> Value::String $ n.clone ())).collect ()
```

The walk. `wheres_into`, `block_into`, `scoped_block`, `through`, `guard_into` and
`condition_into` walk statements, blocks, guards and conditions, keeping the scope as
names are bound; `nodes_of`, `each_into` and `arguments_of` walk expressions into lists
of nodes.

```voltaic
wheres_into : &[Stmt] -> &Context -> &mut Scope -> &mut Vec Value -> ()
wheres_into wheres context scope out =
  mut it = wheres.iter ()
  loop
    Some stmt = it.next () else break
    expr_into (&stmt.expr) context scope out
  ()

block_into : &Block -> &Context -> &mut Scope -> &mut Vec Value -> ()
block_into block context scope out =
  mut it = block.stmts.iter ()
  loop
    Some stmt = it.next () else break
    expr_into (&stmt.expr) context scope out
  ()

scoped_block : &Block -> &Context -> &Scope -> Vec Value
scoped_block block context scope =
  mut inner = scope.clone ()
  mut nodes = Vec::new ()
  block_into block context (&mut inner) $ &mut nodes
  nodes

through : &Block -> &str -> &Context -> &Scope -> Vec Value
through block method context scope =
  mut inner = scope.clone ()
  inner.method := Some $ method.to_string ()
  mut nodes = Vec::new ()
  block_into block context (&mut inner) $ &mut nodes
  nodes

guard_into : &Guard -> &Context -> &mut Scope -> &mut Vec Value -> ()
guard_into row context scope out =
  | &row.condition is Some condition = condition_into condition context scope out
  block_into (&row.body) context scope out
  ()

condition_into : &Condition -> &Context -> &mut Scope -> &mut Vec Value -> ()
condition_into condition context scope out =
  mut it = condition.operands.iter ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Expr e                          = expr_into e context scope out
    | operand is ConditionOperand::Pattern { pattern, source, .. } =
      expr_into source context scope out
      scope.values.extend (pattern.binders ())
  ()

nodes_of : &Expr -> &Context -> &Scope -> Vec Value
nodes_of e context scope =
  mut inner = scope.clone ()
  mut nodes = Vec::new ()
  expr_into e context (&mut inner) $ &mut nodes
  nodes

each_into : &[Expr] -> &Context -> &mut Scope -> &mut Vec Value -> ()
each_into items context scope out =
  mut it = items.iter ()
  loop
    Some item = it.next () else break
    expr_into item context scope out
  ()

arguments_of : &[Expr] -> &Context -> &Scope -> Value
arguments_of args context scope = Value::Array $ (args.iter ().map (\a -> Value::Array $ nodes_of a context scope)).collect ()

is_constructor : &str -> bool
is_constructor text = ((text.rsplit "::").next ().and_then (\last -> last.chars ().next ())).is_some_and (\c -> c.is_uppercase ())
```

`call_into` writes a call. A constructor is not a call, and its arguments are walked. A
method call names its method and receiver; a call through an argument or a value says so
and is unresolved; a direct call says whether the name resolves, the path it came from,
and the template of a specialised copy; and anything else is a call through a computed
value.

```voltaic
call_into : &Expr -> &[Expr] -> Span -> &Context -> &mut Scope -> &mut Vec Value -> ()
call_into callee args at context scope out =
  named =
    | callee is Expr::Path { text, .. } = Some $ text.clone ()
    | callee is Expr::Ident i           = Some $ i.text.clone ()
    | _                                 = None
  | &named is Some text && is_constructor text =
    return each_into args context scope out

  mut call = node "call" at context
  | callee is Expr::MethodRef { name, .. } && !args.is_empty () =
    last = args.len () - 1
    put (&mut call) "callee" $ Value::String $ name.text.clone ()
    put (&mut call) "via" $ Value::String $ "method".to_string ()
    put (&mut call) "resolved" $ Value::Bool $ context.members.contains (&name.text)
    put (&mut call) "receiver" $ Value::Array $ nodes_of (&args[last]) context scope
    put (&mut call) "arguments" $ arguments_of (&args[0..last]) context scope
    out.push (Value::Object call)
    return ()

  | &named is Some text && (scope.arguments.contains text || scope.values.contains text) =
    via =
      | scope.arguments.contains text = "argument"
      | _                             = "value"
    put (&mut call) "callee" Value::Null
    put (&mut call) "via" $ Value::String $ via.to_string ()
    put (&mut call) "resolved" $ Value::Bool false
    put (&mut call) "through" $ Value::String $ text.clone ()
  | &named is Some text                                                                  =
    put (&mut call) "callee" $ Value::String $ text.clone ()
    put (&mut call) "via" $ Value::String $ "direct".to_string ()
    put (&mut call) "resolved" $ Value::Bool $ context.resolves text || scope.functions.contains text
    | context.path_of text is Some path = put (&mut call) "path" $ Value::String path
    copied = text.starts_with "__vlt_"
    | copied && origin_of text (0, 0) context is Some origin = put (&mut call) "instance" origin
  | _                                                                                    =
    put (&mut call) "callee" Value::Null
    put (&mut call) "via" $ Value::String $ "value".to_string ()
    put (&mut call) "resolved" $ Value::Bool false
    put (&mut call) "target" $ Value::Array $ nodes_of callee context scope
  put (&mut call) "arguments" $ arguments_of args context scope
  out.push (Value::Object call)
  ()
```

`unknown_into` records a construct the skeleton does not describe, with the reason, and
`bind_into`, `bind_through`, `loop_into` and `branch_into` write the other kinds of node.

```voltaic
unknown_into : &str -> Span -> &Context -> &mut Vec Value -> ()
unknown_into reason at context out =
  mut entry = node "unknown" at context
  put (&mut entry) "reason" $ Value::String $ reason.to_string ()
  out.push (Value::Object entry)
  ()

bind_into : &str -> Vec String -> Vec Value -> Span -> &Context -> &mut Vec Value -> ()
bind_into form names value at context out = bind_through form None names value at context out

bind_through : &str -> Option (&str) -> Vec String -> Vec Value -> Span -> &Context -> &mut Vec Value -> ()
bind_through form method names value at context out =
  mut entry = node "bind" at context
  put (&mut entry) "form" $ Value::String $ form.to_string ()
  | method is Some named = put (&mut entry) "method" $ Value::String $ named.to_string ()
  put (&mut entry) "names" $ strings $ names.as_slice ()
  put (&mut entry) "value" $ Value::Array value
  out.push (Value::Object entry)
  ()

loop_into : &str -> Vec Value -> Vec Value -> Span -> &Context -> &mut Vec Value -> ()
loop_into form source body at context out =
  mut entry = node "loop" at context
  put (&mut entry) "form" $ Value::String $ form.to_string ()
  put (&mut entry) "source" $ Value::Array source
  put (&mut entry) "body" $ Value::Array body
  out.push (Value::Object entry)
  ()

branch_into : Vec Value -> Vec Value -> Span -> &Context -> &mut Vec Value -> ()
branch_into condition arms at context out =
  mut entry = node "branch" at context
  put (&mut entry) "condition" $ Value::Array condition
  put (&mut entry) "arms" $ Value::Array arms
  out.push (Value::Object entry)
  ()
```

`expr_into` is the dispatch over expressions: each form either becomes one of the node
kinds above or is walked for the nodes inside it.

```voltaic
@allow clippy::collapsible_match reason "the section's operand is read through one arm of an or-pattern"
expr_into : &Expr -> &Context -> &mut Scope -> &mut Vec Value -> ()
expr_into e context scope out =
  | e is Expr::Call { callee, args, span, .. }                                                                                                                                        = call_into callee (args.as_slice ()) (*span) context scope out
  | e is Expr::Dot { recv, name, args, span }                                                                                                                                         =
    mut call = node "call" (*span) context
    put (&mut call) "callee" $ Value::String $ name.text.clone ()
    put (&mut call) "via" $ Value::String $ "method".to_string ()
    put (&mut call) "resolved" $ Value::Bool $ context.members.contains (&name.text)
    put (&mut call) "receiver" $ Value::Array $ nodes_of recv context scope
    put (&mut call) "arguments" $ arguments_of (args.as_slice ()) context scope
    out.push (Value::Object call)
  | e is Expr::UserBinary { target, lhs, rhs, span, .. }                                                                                                                              =
    mut call = node "call" (*span) context
    put (&mut call) "callee" $ Value::String $ target.clone ()
    put (&mut call) "via" $ Value::String $ "direct".to_string ()
    put (&mut call) "resolved" $ Value::Bool $ context.resolves target
    put (&mut call) "arguments" $ Value::Array $ vec! \-> Value::Array $ nodes_of lhs context scope \-> Value::Array $ nodes_of rhs context scope
    out.push (Value::Object call)
  | e is Expr::MacroCall { name, args, span }                                                                                                                                         =
    mut call = node "call" (*span) context
    put (&mut call) "callee" $ Value::String $ format! \-> "{name}!"
    put (&mut call) "via" $ Value::String $ "direct".to_string ()
    put (&mut call) "resolved" $ Value::Bool false
    put (&mut call) "arguments" $ arguments_of (args.as_slice ()) context scope
    out.push (Value::Object call)
  | e is Expr::Lambda { params, body, span, .. }                                                                                                                                      =
    mut inner          = scope.clone ()
    names : Vec String = (params.iter ().map (\p -> p.name.text.clone ())).collect ()
    inner.arguments.extend (names.clone ())
    mut nodes = Vec::new ()
    expr_into body context (&mut inner) $ &mut nodes
    mut closure = node "closure" (*span) context
    put (&mut closure) "params" $ strings $ names.as_slice ()
    put (&mut closure) "body" $ Value::Array nodes
    out.push (Value::Object closure)
  | e is Expr::If { condition, then_block, r#otherwise, span }                                                                                                                        =
    mut inner  = scope.clone ()
    mut tested = Vec::new ()
    condition_into condition context (&mut inner) $ &mut tested
    mut arms = vec! \-> arm then_block.span (scoped_block then_block context $ &inner) context
    | r#otherwise is Some block = arms.push (arm block.span (scoped_block block context scope) context)
    branch_into tested arms (*span) context out
  | e is Expr::Case { scrutinee, arms, span }                                                                                                                                         =
    tested    = nodes_of scrutinee context scope
    mut taken = Vec::new ()
    mut it = arms.iter ()
    loop
      Some one = it.next () else break
      mut inner = scope.clone ()
      inner.values.extend (one.pattern.binders ())
      mut nodes = Vec::new ()
      | &one.r#guard is Some condition = condition_into condition context (&mut inner) $ &mut nodes
      expr_into (&one.body) context (&mut inner) $ &mut nodes
      taken.push (arm one.span nodes context)
    branch_into tested taken (*span) context out
  | e is Expr::Ladder { rows, span }                                                                                                                                                  =
    mut taken = Vec::new ()
    mut it = rows.iter ()
    loop
      Some row = it.next () else break
      mut inner = scope.clone ()
      mut nodes = Vec::new ()
      guard_into row context (&mut inner) $ &mut nodes
      taken.push (arm row.span nodes context)
    branch_into (Vec::new ()) taken (*span) context out
  | e is Expr::For { binder, source, body, span, .. }                                                                                                                                 =
    from      = nodes_of source context scope
    mut inner = scope.clone ()
    inner.values.push (binder.text.clone ())
    loop_into "for" from (scoped_block body context $ &inner) (*span) context out
  | e is Expr::Loop { body, span, .. }                                                                                                                                                = loop_into "loop" (Vec::new ()) (scoped_block body context scope) (*span) context out
  | e is Expr::Comprehension { element, qualifiers, span, .. }                                                                                                                        =
    mut inner = scope.clone ()
    mut from  = Vec::new ()
    mut it = qualifiers.iter ()
    loop
      Some q = it.next () else break
      | q is Qualifier::Draw { pattern, source } =
        expr_into source context (&mut inner) $ &mut from
        inner.values.extend (pattern.binders ())
      | q is Qualifier::Guard g                  = expr_into g context (&mut inner) $ &mut from
    loop_into "comprehension" from (nodes_of element context $ &inner) (*span) context out
  | e is Expr::Binding b                                                                                                                                                              =
    value = nodes_of (&b.value) context scope
    names = b.pattern.binders ()
    bind_into "let" (names.clone ()) value b.span context out
    | &b.r#otherwise is Some block = out.extend (scoped_block block context scope)
    scope.values.extend names
  | e is Expr::Draw { name, value, span }                                                                                                                                             =
    bind_into "draw" (vec! \-> name.text.clone ()) (nodes_of value context scope) (*span) context out
    scope.values.push (name.text.clone ())
  | e is Expr::Await { pattern, value, span }                                                                                                                                         =
    names =
      | pattern is Some held = held.binders ()
      | _                    = Vec::new ()
    bind_through "arrow" (scope.method.as_deref ()) (names.clone ()) (nodes_of value context scope) (*span) context out
    scope.values.extend names
  | e is Expr::Item { item, span }                                                                                                                                                    =
    | item.as_ref () is Item::Fn f =
      local       = function_of f None context ""
      body        = (local.get "body").cloned ().unwrap_or (Value::Array $ Vec::new ())
      mut closure = node "closure" f.span context
      put (&mut closure) "params" $ strings $ (params_of f).as_slice ()
      put (&mut closure) "body" body
      bind_into "fn" (vec! \-> f.name.text.clone ()) (vec! \-> Value::Object closure) (*span) context out
      scope.functions.push (f.name.text.clone ())
  | e is Expr::Do { body, form, span }                                                                                                                                                =
    | *form == DoForm::Unresolved = unknown_into "a `do` block whose bind was not resolved to an instance" (*span) context out
    | _                           = block_into body context scope out
  | e is Expr::RustHatch { span, .. }                                                                                                                                                 = unknown_into "inline Rust, which Voltaic does not read" (*span) context out
  | e is Expr::MacroVerbatim { span, .. }                                                                                                                                             = unknown_into "a macro body Voltaic does not parse" (*span) context out
  | e is Expr::BindBlock { method, body, .. }                                                                                                                                         = out.extend (through body (&method.text) context scope)
  | e is Expr::TryBlock { body, .. }                                                                                                                                                  = out.extend (through body "?" context scope)
  | e is Expr::AsyncBlock { body, .. }                                                                                                                                                = out.extend (through body "await" context scope)
  | e is Expr::UnsafeBlock { body, .. } or Expr::Block { body, .. }                                                                                                                   = out.extend (scoped_block body context scope)
  | e is Expr::Field { recv, .. }                                                                                                                                                     = expr_into recv context scope out
  | e is Expr::Index { recv, index, .. }                                                                                                                                              =
    expr_into recv context scope out
    expr_into index context scope out
  | e is Expr::Binary { lhs, rhs, .. }                                                                                                                                                =
    expr_into lhs context scope out
    expr_into rhs context scope out
  | e is Expr::Over { function, place, .. }                                                                                                                                           =
    expr_into function context scope out
    expr_into place context scope out
  | e is Expr::Unary { operand, .. }                                                                                                                                                  = expr_into operand context scope out
  | e is Expr::Paren { inner, .. } or Expr::Is { inner, .. } or Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. } or Expr::ModeAscribe { inner, .. } or Expr::Try { inner, .. } = expr_into inner context scope out
  | e is Expr::Quantity { value, .. }                                                                                                                                                 = expr_into value context scope out
  | e is Expr::StrInterp { parts, .. }                                                                                                                                                =
    mut it = parts.iter ()
    loop
      Some part = it.next () else break
      | part is StrInterpPart::Interp { expr, .. } = expr_into expr context scope out
  | e is Expr::Tuple { items, .. } or Expr::List { items, .. }                                                                                                                        = each_into (items.as_slice ()) context scope out
  | e is Expr::ArrayRepeat { value, count, .. }                                                                                                                                       =
    expr_into value context scope out
    expr_into count context scope out
  | e is Expr::Record { fields, base, .. }                                                                                                                                            =
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      | &field.value is Some value = expr_into value context scope out
    | base is Some spread = expr_into spread context scope out
  | e is Expr::Section { section, .. }                                                                                                                                                =
    | section is Section::Right { operand, .. } or Section::Left { operand, .. } = expr_into operand context scope out
  | e is Expr::Return { value, .. } or Expr::Break { value, .. }                                                                                                                      =
    | value is Some held = expr_into held context scope out
  | e is Expr::Assign { target, value, .. }                                                                                                                                           =
    expr_into target context scope out
    expr_into value context scope out
  | _                                                                                                                                                                                 = ()
  ()
```

`outline` prints a function's skeleton as indented text, the form `voltaic explain`
shows: a line per node with its description and place, then its nested lists, arguments
and arms. `placed`, `lines_of`, `described_origin`, `texts` and `described` write the
parts of a line.

```voltaic
pub(crate) outline : &Value -> String
outline function =
  mut out = String::new ()
  name    = ((function.get "name").and_then Value::as_str).unwrap_or ""
  out.push_str (&format! \-> "{name}{(placed function)}\n")
  | function.get "origin" is Some origin = out.push_str (&format! \-> "  a copy of {(described_origin origin)}\n")
  depth = 1
  | (function.get "body").and_then Value::as_array is Some nodes = lines_of (nodes.as_slice ()) depth $ &mut out
  out

placed : &Value -> String
placed held =
  Some at = held.get "span" else return String::new ()
  Some line = (at.get "line").and_then Value::as_u64 else return "  (elsewhere)".to_string ()
  column = ((at.get "column").and_then Value::as_u64).unwrap_or 0
  format! \-> "  {line}:{column}"

lines_of : &[Value] -> usize -> &mut String -> ()
lines_of nodes depth out =
  indent = "  ".repeat depth
  mut it = nodes.iter ()
  loop
    Some one = it.next () else break
    kind = ((one.get "kind").and_then Value::as_str).unwrap_or "?"
    out.push_str (&format! \-> "{indent}{kind}{(described one)}{(placed one)}\n")
    mut it1 = ["condition", "source", "receiver", "target", "value", "body"].iter ()
    loop
      Some key = it1.next () else break
      | (one.get key).and_then Value::as_array is Some inner && !inner.is_empty () =
        out.push_str (&format! \-> "{indent}  {key}:\n")
        lines_of (inner.as_slice ()) (depth + 2) out
    | (one.get "arguments").and_then Value::as_array is Some args =
      mut at = 0
      loop
        Some arg = args.get at else break
        at += 1
        | arg.as_array () is Some inner && !inner.is_empty () =
          out.push_str (&format! \-> "{indent}  argument {at}:\n")
          lines_of (inner.as_slice ()) (depth + 2) out
    arms_of = (one.get "arms").and_then Value::as_array
    | arms_of is Some arms =
      mut at = 0
      loop
        Some taken = arms.get at else break
        at += 1
        out.push_str (&format! \-> "{indent}  arm {at}{(placed taken)}\n")
        | (taken.get "nodes").and_then Value::as_array is Some inner = lines_of (inner.as_slice ()) (depth + 2) out
  ()

described_origin : &Value -> String
described_origin origin =
  template = ((origin.get "template").and_then Value::as_str).unwrap_or "?"
  from     = ((origin.get "from").and_then Value::as_str).unwrap_or "?"
  | (origin.get "instance").and_then Value::as_str is Some fixed = format! \-> "{template} at {fixed}, from {from}"
  | _                                                            = format! \-> "{template}, from {from}"

texts : &Value -> &str -> Vec String
texts one key =
  Some held = (one.get key).and_then Value::as_array else return Vec::new ()
  ((held.iter ().filter_map Value::as_str).map str::to_string).collect ()

described : &Value -> String
described one =
  kind = ((one.get "kind").and_then Value::as_str).unwrap_or ""
  | kind == "call"    =
    via      = ((one.get "via").and_then Value::as_str).unwrap_or ""
    resolved = ((one.get "resolved").and_then Value::as_bool).unwrap_or false
    named =
      | (one.get "callee").and_then Value::as_str is Some callee = callee.to_string ()
      | (one.get "through").and_then Value::as_str is Some held  = format! \-> "<{held}>"
      | _                                                        = "<value>".to_string ()
    shown =
      | resolved = "resolved"
      | _        = "unresolved"
    path =
      | (one.get "path").and_then Value::as_str is Some full = format! \-> " = {full}"
      | _                                                    = String::new ()
    copy =
      | one.get "instance" is Some origin = format! \-> ", a copy of {(described_origin origin)}"
      | _                                 = String::new ()
    format! \-> " {named}{path} ({via}, {shown}{copy})"
  | kind == "bind"    =
    form  = ((one.get "form").and_then Value::as_str).unwrap_or ""
    names = texts one "names"
    method =
      | (one.get "method").and_then Value::as_str is Some named = format! \-> " through {named}"
      | _                                                       = String::new ()
    format! \-> " {form} {(.join ", " names)}{method}"
  | kind == "loop"    = format! \-> " {(((one.get "form").and_then Value::as_str).unwrap_or "")}"
  | kind == "closure" =
    names = texts one "params"
    format! \-> " \\{(.join " " names)}"
  | kind == "unknown" = format! \-> ": {(((one.get "reason").and_then Value::as_str).unwrap_or "")}"
  | _                 = String::new ()

test "a constructor is told from a function by its last segment"
  assert! \-> is_constructor "Some"
  assert! \-> is_constructor "probe::Shape"
  assert! \-> !is_constructor "Point::new"
  assert! \-> !is_constructor "read"
```
