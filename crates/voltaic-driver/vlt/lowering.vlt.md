# Instances as lowering oracles

A class over a type constructor, such as the one `do` notation binds through, has no
Rust counterpart. Its instances are not emitted. Each one is read as a description of
how the class's operations lower at that constructor: as a statement with `?`, as a
closure passed to a method, as `.await`, as a threaded parameter. That description is
an `Oracle`, and the passes that rewrite `do` blocks and specialise functions consult
it. [doc 103, Specialised Classes](<../../../docs/103 - 105 - Specialised Classes.md>) is the design and [doc 115, Kinds Beyond One Argument](<../../../docs/115 - 117 - Kinds Beyond One Argument.md>) extends it past one argument.

`Lowering` is how a bind lowers. `Statement` is a `?`-style statement, `Closure` a
method taking a closure, `Awaited` an `.await`, `Parameter` a value threaded through
the function, `Stacked` a parameter over another lowering, `Copied` an instance whose
members are copied to each use, and `Resumable` a state machine.

```voltaic
@!voltaic::propagate

import voltaic_ast::{Span, Trivia, TriviaKind}

@derive Debug Clone PartialEq Eq
pub data Lowering
  = Statement
  | Closure Ident
  | Awaited
  | Parameter Access
  | Stacked
    access Access
    base   String
  | Copied
  | Resumable (Vec String)

  pub access : Option Access
  access =
    | it is Lowering::Parameter held         = Some $ *held
    | it is Lowering::Stacked { access, .. } = Some $ *access
    | _                                        = None

  pub derives : Option (Vec String)
  derives =
    | it is Lowering::Resumable found = Some $ found.clone ()
    | _                                 = None

  pub base : Option (&str)
  base =
    | it is Lowering::Stacked { base, .. } = Some $ base.as_str ()
    | _                                      = None
```

`Access` is how a threaded parameter is passed, and `Pure` the shape of an instance's
`pure`: its parameter and the expression it wraps it in.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Access
  = Exclusive
  | Borrowed

  pub reference : Self -> &'static str
  reference =
    | it is Access::Exclusive = "&mut "
    | it is Access::Borrowed  = "&"
```

An `Oracle` is one instance read: the class, the constructor it is for, the
constructor's fixed arguments, the lowering, and the modifiers written on the instance.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Pure
  pub param String
  pub body  Expr

@derive Debug Clone PartialEq Eq
pub data Oracle
  pub r#class     String
  pub constructor String
  pub rest        (Vec String)
  pub lowering    Lowering
  pub pure        (Option Pure)
  pub modifiers   (Vec String)
  pub lift        (Option String)
  pub span        Span

  pub has : &str -> bool
  has word = modifiers.iter ().any (\m -> m == word)
```

A constructor may be a trait with one associated type, as `Iterator` is with `Item`.
`trait_constructor` and `trait_bound` translate between the two spellings.

```voltaic
pub const TRAITS : &[(&str, &str)] = &[("Iterator", "Item"), ("Future", "Output")]

pub trait_constructor : &str -> String
trait_constructor name =
  | voltaic_lattice::impl_bound name is Some bound && (bound.0.strip_prefix "impl ").is_some_and (\t -> trait_bound (t.trim ()) == Some bound.1) =
    return bound.0[5..bound.0.len ()].trim ().to_string ()
  name.to_string ()

pub trait_bound : &str -> Option (&'static str)
trait_bound constructor = (TRAITS.iter ().find (\t -> t.0 == constructor)).map (\t -> t.1)

pub Oracle::lookup : &str -> &'a [Oracle] -> Option (&'a Oracle)
Oracle::lookup constructor table = ~table.iter ().find (\o -> o.constructor == constructor)
```

`kind_refusals` reports a class whose kind the lowerings do not cover.

```voltaic
pub kind_refusals : &Program -> Vec Unresolved
kind_refusals program = ((voltaic_lattice::check_kinds program).iter ().map (\e -> Unresolved {
  name = e.name.clone (),
  shown = e.to_string (),
  span = e.span,
  code = Code::KindShape,
  related = Vec::new (),
})).collect ()
```

`oracles` reads every instance of a class over a type constructor. Two instances for
one class and constructor are refused, as is an instance whose shape cannot be read.

```voltaic
pub oracles : &Program -> (Vec Oracle, Vec Unresolved)
oracles program =
  kinded = kinded_classes program
  copied = copied_classes program
  mut found : Vec Oracle = Vec::new ()
  mut refused = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Instance block && kinded_class block (kinded.as_slice ()) is Some owner =
      answer =
        | copied.contains (&owner) = copied_instance program block $ &owner
        | _                        = read block $ &owner
      | answer is Ok one      =
        | found.iter ().any (\o -> o.r#class == one.r#class && o.constructor == one.constructor) = refused.push (shape_refusal (format! \-> "`{one.constructor}` already has an instance of `{owner}`, and a second would be a second answer to how its bind is written") block.target.span)
        | _                                                                                      = found.push one
      | answer is Err problem = refused.push (shape_refusal problem.0 problem.1)
  (found, refused)
```

A class of two arguments is lowered by copying. `copied_instance` reads such an
instance and `copied_members` returns its member functions for the copies.

```voltaic
pub(crate) copied_classes : &Program -> Vec String
copied_classes program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Class declared && voltaic_lattice::is_higher_kinded declared && voltaic_lattice::class_arity declared == Some 2 = found.push (declared.name.text.clone ())
  found

copied_instance : &Program -> &InstanceDecl -> &str -> Result Oracle (String, Span)
copied_instance program block owner =
  names = class_members program owner
  mut it = block.members.iter ()
  loop
    Some m = it.next () else break
    | m is ClassMember::Method f && !names.contains (&f.name.text)                     =
      return Err (format! \-> "`{f.name.text}` is not a member of `{owner}`, so this instance has nothing to copy it for", f.name.span)
    | m is ClassMember::AssocType { name, .. } or ClassMember::AssocConst { name, .. } =
      return Err (format! \-> "`{name.text}` is not a member of `{owner}`, so this instance has nothing to copy it for", name.span)
    | _                                                                                = ()
  Ok (Oracle {
    r#class = owner.to_string (),
    constructor = block.target.head.text.clone (),
    rest = (block.target.args.iter ().map (\a -> TypeApp::rust_name $ &a.text)).collect (),
    lowering = Lowering::Copied,
    pure = None,
    modifiers = Vec::new (),
    lift = None,
    span = block.span,
  })

pub(crate) copied_members : &Program -> Vec (String, String, FnDecl)
copied_members program =
  copied    = copied_classes program
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Instance block && kinded_class block (copied.as_slice ()) is Some owner =
      mut it1 = block.members.iter ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f = found.push (owner.clone (), block.target.head.text.clone (), f.clone ())
  found

pub(crate) instance_key : &str -> &str -> String
instance_key owner constructor = format! \-> "instance {owner} {constructor}"

class_members : &Program -> &str -> Vec String
class_members program owner =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Class declared && declared.name.text == owner =
      mut it1 = declared.members.iter ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f = found.push (f.name.text.clone ())
  found

pub(crate) declared_instances : &Program -> Vec (String, String)
declared_instances program =
  kinded    = kinded_classes program
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Instance block && kinded_class block (kinded.as_slice ()) is Some owner = found.push (owner, block.target.head.text.clone ())
  found
```

`erase` removes the classes and instances that were only oracles. Comments and
attributes that led a removed item are carried to the next item that stays, so no
trivia is lost.

```voltaic
pub erase : &mut Program -> ()
erase program =
  kinded = kinded_classes program
  | !kinded.is_empty () = erase_from program $ kinded.as_slice ()
  ()

erase_from : &mut Program -> &[String] -> ()
erase_from program kinded =
  items       = std::mem::take $ &mut program.items
  mut carried = Vec::new ()
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    | erased (&item) kinded = carried.extend (relocated $ voltaic_ast::leading $ &item)
    | _                     =
      mut kept = item
      | !carried.is_empty () = prepend (&mut kept) $ std::mem::take $ &mut carried
      program.items.push kept
  | !carried.is_empty () =
    carried.append (&mut program.trailing)
    program.trailing := carried
  ()

pub(crate) kinded_classes : &Program -> Vec String
kinded_classes program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Class declared && voltaic_lattice::is_higher_kinded declared = found.push (declared.name.text.clone ())
  found

kinded_class : &InstanceDecl -> &[String] -> Option String
kinded_class block kinded =
  named = block.r#class.as_ref ()?
  | kinded.contains (&named.head.text) =
    return Some $ named.head.text.clone ()
  None

pub(crate) erased : &Item -> &[String] -> bool
erased (Item::Fn f) kinded = !(voltaic_lattice::constructor_variables (&f.sig) kinded).is_empty ()
erased (Item::Class declared) kinded = kinded.contains (&declared.name.text)
erased (Item::Instance block) kinded = (kinded_class block kinded).is_some ()
erased _ _ = false

pub(crate) relocated : &[Trivia] -> Vec Trivia
relocated leading = (leading.iter ().filter_map relocate).collect ()

relocate : &Trivia -> Option Trivia
relocate t =
  | t.kind is TriviaKind::Attribute or TriviaKind::InnerAttribute = None
  | t.kind is TriviaKind::DocComment                              = Some (Trivia {
    kind = TriviaKind::LineComment,
    text = t.text.clone (),
    span = t.span,
  })
  | _                                                             = Some $ t.clone ()

pub(crate) prepend : &mut Item -> Vec Trivia -> ()
prepend item carried =
  slot       = leading_mut item
  mut joined = carried
  joined.append slot
  std::mem::swap slot (&mut joined)
  ()

pub(crate) leading_mut : &mut Item -> &mut Vec Trivia
leading_mut item =
  | item is Item::Fn f             = &mut f.leading
  | item is Item::Data d           = &mut d.leading
  | item is Item::Type a           = &mut a.leading
  | item is Item::Class c          = &mut c.leading
  | item is Item::Instance i       = &mut i.leading
  | item is Item::Errors e         = &mut e.leading
  | item is Item::Test t           = &mut t.leading
  | item is Item::Import i         = &mut i.leading
  | item is Item::Module m         = &mut m.leading
  | item is Item::Const c          = &mut c.leading
  | item is Item::InlineRust r     = &mut r.leading
  | item is Item::Extern e         = &mut e.leading
  | item is Item::PatternSynonym p = &mut p.leading
  | item is Item::OperatorDecl o   = &mut o.leading
  | item is Item::UnitDecl u       = &mut u.leading
```

`read` turns one instance into an oracle. The lowering attribute on the instance names
the form, which is `statement`, `closure`, `parameter` or `resumable`, followed by the
form's own words, and the members are then checked against it.

```voltaic
pub(crate) read : &InstanceDecl -> &str -> Result Oracle (String, Span)
read block owner =
  attribute = lowering_of (&block.leading) block.target.span owner
  words : Vec (&str) = ((attribute.0.split ',').map (\w -> w.trim ())).collect ()
  form = words[0].to_string ()
  | form != "statement" && form != "closure" && form != "parameter" && form != "resumable" =
    return Err (format! \-> "`{form}` is not a lowering form: the forms are `statement`, `closure`, `parameter` and `resumable`", attribute.1)
  access = access_of (&form) (&words[1..words.len ()]) attribute.1
  | access.as_ref ().is_some_and (\a -> a.base ().is_none ()) && block.target.args.len () != 1 =
    return Err (format! \-> "a `parameter` instance's type carries its element and exactly one state type, as in `instance {owner} (State s)`", block.target.span)
  modifiers =
    | form == "closure" = modifiers_of (&form) (&words[1..words.len ()]) attribute.1
    | _                 = Vec::new ()
  derives =
    | form == "resumable" = Some (derives_of (&words[1..words.len ()]) attribute.1)?
    | _                   = None
  lift =
    | form == "statement" = lift_of (&words[1..words.len ()]) attribute.1
    | _                   = None
  | lift.is_some () && trait_bound (&block.target.head.text) is Some _                =
    return Err (format! \-> "`{block.target.head.text}` is a trait, and its `do` is already an `async` block: `lift` names the function that builds a type from one", attribute.1)
  | trait_bound (&block.target.head.text) is Some _ && !block.target.args.is_empty () =
    return Err (format! \-> "`{block.target.head.text}` is a trait, written as `impl {block.target.head.text}<..>`, and an instance over it takes no further arguments", block.target.span)

  | access.as_ref ().is_some_and (\a -> a.base ().is_some ()) && block.target.args.is_empty () =
    return Err (format! \-> "a stacked `parameter` instance's type carries its element, its state, and then the base's other arguments, as in `instance {owner} (StateE s e)`", block.target.span)

  | stray_member block is Some extra =
    return Err (format! \-> "`{extra.text}` is not `bind` or `pure`, and a higher-kinded instance has only those two members", extra.span)
  Some bind = member block "bind" else return Err (format! \-> "this instance of `{owner}` has no `bind`, which is what says how its `do` rows are written", block.target.span)
  read_as =
    | access.as_ref ().is_some_and (\a -> a.base ().is_some ()) = "statement".to_string ()
    | _                                                         = form.clone ()
  shape = (bind_shape bind $ &read_as).map_err (\e -> (stacked_refusal (&form) (&read_as) e.0, e.1))
  lowering =
    | &derives is Some written = Lowering::Resumable $ written.clone ()
    | _                        = access.unwrap_or shape
  | lift.is_some () && lowering != Lowering::Awaited =
    return Err ("`lift` wraps the `do` in an `async move` block, so its `bind` reads exactly `bind m f = f m.await`".to_string (), bind.name.span)
  pure =
    | member block "pure" is Some f = Some $ pure_shape f
    | member block "pure" is None   = None
  Ok (Oracle {
    r#class = owner.to_string (),
    constructor = block.target.head.text.clone (),
    rest = (block.target.args.iter ().map (\a -> TypeApp::rust_name $ &a.text)).collect (),
    lowering,
    pure,
    modifiers,
    lift,
    span = block.span,
  })
```

The readers for the attribute's words: the access, the modifiers, a lift and the
derives a resumable asks for.

```voltaic
stacked_refusal : &str -> &str -> String -> String
stacked_refusal form read_as message =
  | form == "parameter" && read_as == "statement" =
    return "a `parameter` instance that names a base stacks over that base in statement form, so its `bind` reads exactly `bind m f = f m?`; a base in closure or parameter form is not admitted".to_string ()
  message

access_of : &str -> &[&str] -> Span -> Result (Option Lowering) (String, Span)
access_of form modifiers at =
  | (form, modifiers) is ("parameter", ["mut"])                                            = Ok $ Some $ Lowering::Parameter Access::Exclusive
  | (form, modifiers) is ("parameter", ["ref"])                                            = Ok $ Some $ Lowering::Parameter Access::Borrowed
  | (form, modifiers) is ("parameter", ["mut", base]) && is_name base                      = Ok $ Some $ stacked Access::Exclusive base
  | (form, modifiers) is ("parameter", ["ref", base]) && is_name base                      = Ok $ Some $ stacked Access::Borrowed base
  | (form, modifiers) is ("parameter", _)                                                  = Err ("`parameter` lowering names how the state is passed, `parameter, mut` for `&mut` or `parameter, ref` for `&`, and optionally the statement-form base it stacks over, `parameter, mut, Result`".to_string (), at)
  | (form, modifiers) is ("closure", _) or ("statement", _) or ("resumable", _) or (_, []) = Ok None
  | _                                                                                      = Err (format! \-> "`{form}` lowering takes no modifier", at)

modifiers_of : &str -> &[&str] -> Span -> Result (Vec String) (String, Span)
modifiers_of form words at =
  mut found = Vec::new ()
  mut it = words.into_iter ()
  loop
    Some word = it.next () else break
    | form != "closure" || *word != "repeated" && *word != "static" || found.contains (&word.to_string ()) =
      return Err (format! \-> "`{word}` is not a modifier of `{form}` lowering: `closure` takes `repeated`, for a bind whose continuation runs more than once, and `static`, for one whose continuation must be `'static`", at)
    found.push (word.to_string ())
  Ok found

lift_of : &[&str] -> Span -> Result (Option String) (String, Span)
lift_of words at =
  mut found = None
  mut it = words.into_iter ()
  loop
    Some word = it.next () else break
    pair = word.split_once '='
    | !pair.is_some_and (\p -> p.0.trim () == "lift" && is_name (p.1.trim ())) || found.is_some () =
      return Err (format! \-> "`{word}` is not a modifier of `statement` lowering: `statement` takes `lift = <path>`, once, naming the function that builds the type from an `async` block", at)
    found := pair.map (\p -> p.1.trim ().to_string ())
  Ok found

derives_of : &[&str] -> Span -> Result (Vec String) (String, Span)
derives_of words at =
  mut found : Option (Vec String) = None
  mut it = words.into_iter ()
  loop
    Some word = it.next () else break
    pair   = word.split_once '='
    quoted = pair.and_then (\p -> (p.1.trim ().strip_prefix '"').and_then (\v -> v.strip_suffix '"'))
    | !pair.is_some_and (\p -> p.0.trim () == "derives") || quoted.is_none () || found.is_some () =
      return Err (format! \-> "`{word}` is not a modifier of `resumable` lowering: `resumable` takes `derives = \"<traits>\"`, once, naming the derives its state enum carries", at)
    found := quoted.map (\q -> (q.split_whitespace ().map (\d -> d.to_string ())).collect ())
  Ok $ found.unwrap_or_default ()

stacked : Access -> &str -> Lowering
stacked access base = Lowering::Stacked {
  access,
  base = base.to_string (),
}

is_name : &str -> bool
is_name word = word.chars ().next ().is_some_and (\c -> c.is_alphabetic ()) && word.chars ().all (\c -> c.is_alphanumeric () || c == '_' || c == ':')

lowering_of : &[Trivia] -> Span -> &str -> Result (String, Span) (String, Span)
lowering_of leading at owner =
  mut found = Vec::new ()
  mut it = leading.into_iter ()
  loop
    Some t = it.next () else break
    | t.kind == TriviaKind::Attribute && lowering_word (t.text.trim ()) is Some word = found.push (word, t.span)
  | found.len () > 1 =
    return Err ("an instance takes one `voltaic::lowering` attribute, and this is a second".to_string (), found[1].1)
  Some one = found.pop () else return Err (format! \-> "this instance of the higher-kinded class `{owner}` has no `\#[voltaic::lowering(..)]` attribute, so nothing says how its bind is written in Rust", at)
  Ok one

lowering_word : &str -> Option String
lowering_word text =
  rest = text.strip_prefix "voltaic::lowering"
  | rest.chars ().next ().is_some_and (\c -> c.is_alphanumeric () || c == '_') =
    return None
  trimmed = rest.trim ()
  inner   = ((trimmed.strip_prefix '(').and_then (\r -> r.strip_suffix ')')).unwrap_or trimmed
  Some $ inner.trim ().to_string ()
```

`bind_shape` checks that an instance's `bind` has the body its declared lowering
implies, one recogniser per lowering.

```voltaic
stray_member : &InstanceDecl -> Option Ident
stray_member block =
  mut it = block.members.iter ()
  loop
    Some m = it.next () else break
    | m is ClassMember::Method f                                                       =
      | f.name.text != "bind" && f.name.text != "pure" =
        return Some $ f.name.clone ()
    | m is ClassMember::AssocType { name, .. } or ClassMember::AssocConst { name, .. } =
      return Some $ name.clone ()
  None

member : &'a InstanceDecl -> &str -> Option (&'a FnDecl)
member block name =
  mut it = block.members.iter ()
  loop
    Some m = it.next () else break
    | m is ClassMember::Method f && f.name.text == name =
      return Some f
  None

bind_shape : &FnDecl -> &str -> Result Lowering (String, Span)
bind_shape f form =
  Some shape = equation f else return Err (bind_refused form, f.name.span)
  names = shape.0
  | names.len () != 2 || names[0] == names[1] =
    return Err (bind_refused form, f.name.span)

  | form == "statement" && is_statement_bind shape.1 names[0] names[1] =
    return Ok Lowering::Statement

  | form == "statement" && is_awaited_bind shape.1 names[0] names[1] =
    return Ok Lowering::Awaited

  | form == "closure" && closure_method shape.1 names[0] names[1] is Some method =
    return Ok $ Lowering::Closure method

  | (form == "parameter" || form == "resumable") && is_applied_bind shape.1 names[0] names[1] =
    return Ok Lowering::Statement
  Err (bind_refused form, f.name.span)

bind_refused : &str -> String
bind_refused "statement" = "`statement` lowering reads exactly `bind m f = f m?`, and this `bind` is not that shape".to_string ()
bind_refused "parameter" = "`parameter` lowering reads exactly `bind m f = f m`, and this `bind` is not that shape".to_string ()
bind_refused "resumable" = "`resumable` lowering reads exactly `bind m f = f m`, and this `bind` is not that shape".to_string ()
bind_refused _           = "`closure` lowering reads exactly `bind m f = m.method f`, and this `bind` is not that shape".to_string ()

is_statement_bind : &Expr -> &str -> &str -> bool
is_statement_bind body m k =
  Expr::Call {
    callee,
    args,
    ..
  } = body else return false
  | !names_local callee k || args.len () != 1 =
    return false

  | &args[0] is Expr::Try { inner, .. } =
    return names_local inner m
  false

is_awaited_bind : &Expr -> &str -> &str -> bool
is_awaited_bind body m k =
  Expr::Call {
    callee,
    args,
    ..
  } = body else return false
  | !names_local callee k || args.len () != 1 =
    return false

  | &args[0] is Expr::Field { recv, name, .. } =
    return name.text == "await" && names_local recv m
  false

is_applied_bind : &Expr -> &str -> &str -> bool
is_applied_bind body m k =
  Expr::Call {
    callee,
    args,
    ..
  } = body else return false
  names_local callee k && args.len () == 1 && names_local (&args[0]) m

closure_method : &Expr -> &str -> &str -> Option Ident
closure_method body m k =
  | body is Expr::Dot { recv, name, args, .. } && args.len () == 1 && names_local (&args[0]) k && names_local recv m    = Some $ name.clone ()
  | body is Expr::Call { callee, args, .. } && args.len () == 2 && names_local (&args[0]) k && names_local (&args[1]) m = ~method_ref callee
  | _                                                                                                                   = None

method_ref : &Expr -> Option Ident
method_ref e =
  | e is Expr::MethodRef { name, .. } =
    return Some $ name.clone ()
  None

names_local : &Expr -> &str -> bool
names_local e name =
  | e is Expr::Ident id =
    return id.text == name
  false
```

`pure_shape` reads `pure` as a single equation that uses its parameter once.

```voltaic
pure_shape : &FnDecl -> Result Pure (String, Span)
pure_shape f =
  Some shape = equation f else return Err ("`pure` is inlined by substitution, so it must be one equation of one name: `pure a = <expr>`".to_string (), f.name.span)
  | shape.0.len () != 1 =
    return Err ("`pure` is inlined by substitution, so it must be one equation of one name: `pure a = <expr>`".to_string (), f.name.span)
  param = shape.0[0]
  Some count = uses shape.1 param else return Err (format! \-> "`pure`'s body is not a plain expression, so substituting for `{param}` in it is not safe", f.name.span)
  | count != 1 =
    return Err (format! \-> "`pure` uses `{param}` {count} times, and inlining it needs exactly one, or the argument is duplicated or dropped", f.name.span)
  Ok (Pure {
    param = param.to_string (),
    body = shape.1.clone (),
  })

equation : &FnDecl -> Option (Vec (&str), &Expr)
equation f =
  | f.clauses.len () != 1 =
    return None
  clause = &f.clauses[0]
  | !clause.wheres.is_empty () =
    return None
  mut names = Vec::new ()
  mut it = clause.patterns.iter ()
  loop
    Some p = it.next () else break
    Pattern::Binding name = p else return None
    names.push (name.text.as_str ())
  block = clause.body.plain ()?
  | block.stmts.as_slice () is [one] = Some (names, &one.expr)
  | _                                = None

uses : &Expr -> &str -> Option usize
uses e name =
  | e is Expr::Ident id                                                                                                                                                               = Some $ usize::from $ id.text == name
  | e is Expr::Path { .. } or Expr::Num { .. } or Expr::StrLit { .. } or Expr::RawLit { .. } or Expr::Bool { .. } or Expr::Char { .. } or Expr::Unit { .. }                           = Some 0
  | e is Expr::Call { callee, args, .. }                                                                                                                                              = Some $ uses callee name + all_uses (args.as_slice ()) name
  | e is Expr::Dot { recv, args, .. }                                                                                                                                                 = Some $ uses recv name + all_uses (args.as_slice ()) name
  | e is Expr::Index { recv, index, .. }                                                                                                                                              = Some $ uses recv name + uses index name
  | e is Expr::Binary { lhs, rhs, .. }                                                                                                                                                = Some $ uses lhs name + uses rhs name
  | e is Expr::Field { recv, .. }                                                                                                                                                     = ~uses recv name
  | e is Expr::Unary { operand, .. }                                                                                                                                                  = ~uses operand name
  | e is Expr::Paren { inner, .. } or Expr::Is { inner, .. } or Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. } or Expr::ModeAscribe { inner, .. } or Expr::Try { inner, .. } = ~uses inner name
  | e is Expr::Tuple { items, .. } or Expr::List { items, .. }                                                                                                                        = ~all_uses (items.as_slice ()) name
  | e is Expr::Record { head, fields, base, .. }                                                                                                                                      =
    mut total = uses head name
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      | &field.value is Some value =
        total += uses value name
      | field.name.text == name    =
        total += 1
    | base is Some spread =
      total += uses spread name
    Some total
  | _                                                                                                                                                                                 = None

all_uses : &[Expr] -> &str -> Option usize
all_uses items name =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some e = it.next () else break
    total += uses e name
  Some total

shape_refusal : String -> Span -> Unresolved
shape_refusal message span = Unresolved {
  name = String::new (),
  shown = message,
  span,
  code = Code::LoweringShape,
  related = Vec::new (),
}
```
