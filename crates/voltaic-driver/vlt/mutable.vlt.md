# Bindings a closure, a handler or a method makes `mut`

The sources of #518's inference that [`borrow`](borrow.vlt.md)'s `mutable_bindings` reads
beside a binding's own mutating uses, and the test each use is put to.

`called_closures` is the sixth source of doc 141 §4.2 seen from the other side: a binding
whose value is a closure that mutates a capture holds an `FnMut`, and calling it needs the
binding `mut`. A call with a hole, `.insert "a" _ (&mut counts)`, is such a closure too
(`holed`), whose every name is a capture. `lent_handlers` adds the `let` of a local
lent to a `do` block as the handler of an effect whose operations take `&mut Self`, which
[`effect`](effect.vlt.md) passes as `&mut` (#788). `mutates_capture` asks the first, by the test a binding's own uses get
(`mutates_outside`), and `calls_binder` whether a call's callee is
the binding; [`borrow`](borrow.vlt.md)'s `bindings_of` lists the program's bindings of a plain name as `bound`
records them.

```voltaic
import std.cell.RefCell
import std.path.{Path, PathBuf}

import voltaic_ast.Span
import voltaic_lattice.Ty

import crate.visit.Pass

pub(crate) called_closures : &Program -> &voltaic_lattice.Query -> &Evidence -> Vec Span
called_closures program query evidence =
  mut closures = crate.borrow.closures_of program
  calls        = crate.borrow.calls_of program
  closures.extend (calls.iter!.filter (c -> holed c)).cloned!
  found = Vec.new!
  it = (crate.borrow.bindings_of program).into_iter!
  loop
    Some held = it.next! else break
    value = held.2
    | not held.3 and closures.iter!.any (c -> c.span!.0 <= value.0 + 1 and value.1 <= c.span!.1 + 1 and crate.borrow.within c.span! value and mutates_capture c query evidence) and calls.iter!.any (call -> calls_binder call held.1 query) = found.push held.1
  found

mutates_capture : &Expr -> &voltaic_lattice.Query -> &Evidence -> bool
mutates_capture closure query evidence =
  | closure is Expr.Lambda { body, span, .. } = (voltaic_lattice.mutations_in body).iter!.any (m -> mutates_outside m (*span) query evidence)
  | holed closure                             = (voltaic_lattice.mutations_in closure).iter!.any (m -> mutates_outside m closure.span! query evidence)
  | _                                         = false

pub(crate) lent_handlers : &voltaic_lattice.Capabilities -> &voltaic_lattice.Query -> Vec Span
lent_handlers capabilities query =
  found = Vec.new!
  it = capabilities.handlers.iter!
  loop
    Some handler = it.next! else break
    lends = not handler.borrowed and capabilities.reaches.iter!.any (r -> r.effects.iter!.any (p -> p.1 == Some handler.binder and capabilities.unique (&p.0)))
    | &handler.place is Some name and lends =
      held = (query.report.store.locals!.iter!.filter (l -> l.name == *name and l.site == voltaic_lattice.Site.Let and l.reaches handler.binder.0)).min_by_key (l -> (l.visible.1 - l.visible.0, usize.MAX - l.span.0))
      | held is Some local and not found.contains (&local.span) = found.push local.span
  found

holed : &Expr -> bool
holed e =
  | e is Expr.Call { args, .. }      = args.iter!.any hole_argument
  | e is Expr.Dot { recv, args, .. } = hole_argument recv or args.iter!.any hole_argument
  | _                                = false

hole_argument : &Expr -> bool
hole_argument (Expr.Ident i) = i.text == "_"
hole_argument _ = false

mutates_outside : &voltaic_lattice.Mutation -> Span -> &voltaic_lattice.Query -> &Evidence -> bool
mutates_outside used closure query evidence =
  | crate.capture.binder_at (&used.name) used.at.0 closure query is Some binder =
    | query.type_at binder.span.0 is Some typing =
      held = evidence.held binder.span typing.ty
      used.touch != voltaic_lattice.Touch.Named and needs_mut used (&held) query evidence
    | _                                          = false
  | _                                                                           = false

calls_binder : &Expr -> Span -> &voltaic_lattice.Query -> bool
calls_binder call binder query =
  | call is Expr.Call { callee, .. } and callee.as_ref! is Expr.Ident id = (crate.borrow.reached_by id query).is_some_and (l -> l.span == binder)
  | _                                                                    = false
```

## The test a use is put to

`needs_mut` decides one use against the type its binding holds. `takes_unique_self` asks
whether a method on a receiver of that type takes `&mut self`: a method of this file whose
receiver Lattice inferred or the source wrote unique, a method of another file or crate
whose published row says so (`Evidence`'s `unique`), or a std method by
[`std_receiver`](../../voltaic-lattice/vlt/std_receiver.vlt.md)'s rows. The receiver's type
is the place's own when Lattice recorded one, and the binding's otherwise.

```voltaic
pub(crate) needs_mut : &voltaic_lattice.Mutation -> &Ty -> &voltaic_lattice.Query -> &Evidence -> bool
needs_mut used held query evidence =
  | &used.touch is voltaic_lattice.Touch.Calls method =
    receiver =
      | used.place == used.at = held.clone!
      | _                     = (query.type_of used.place).unwrap_or Ty.Nil
    crate.borrow.holds_value held and crate.borrow.holds_value (&receiver) and takes_unique_self (&receiver) method.as_str! query evidence
  | _                                                 =
    | used.touch == voltaic_lattice.Touch.Through = crate.borrow.holds_value held
    | _                                           = true

takes_unique_self : &Ty -> &str -> &voltaic_lattice.Query -> &Evidence -> bool
takes_unique_self receiver method query evidence =
  | receiver is Ty.Con { name, .. } =
    short     = (name.rsplit "::").next!.unwrap_or name
    own       = query.report.definitions.iter!.any (d -> d.name == method and d.owner.as_deref!.is_some_and (o -> bare_owner o == short) and d.receiver! == Some voltaic_lattice.Mode.Unique)
    elsewhere = evidence.unique.iter!.any (u -> u.0 == short and u.1 == method)
    own or elsewhere or voltaic_lattice.takes_unique_by name method (&query.report.known)
  | _                               = false

bare_owner : &str -> &str
bare_owner owner =
  last = (owner.rsplit "::").next!.unwrap_or owner
  (last.split '<').next!.unwrap_or last
```

## What a use is judged against

`Evidence` is what the test reads besides Lattice's answer, gathered once per program.

`unique` lists the methods of other files' types whose receiver is `&mut self`, as
`(owner, method)`: Lattice's query knows this file's definitions only, so a `Store.new!`
from a sibling file, stepped by its `require`, was never made `mut` (#518).
`published_elsewhere` reads it from the sidecars the [`resolve`](resolve.vlt.md) step reads
for the same program, this crate's and those of the crates it imports from, and `unique_in`
from one sidecar: a row whose first mode is its receiver's, `unique`, and which the sidecar
lists as a method of the type its judgement's first argument names (`receiver_head`). The
same sidecars give the functions of those types that return the type itself (`made_in`,
by the judgement's last arrow, `returned_head`), which is what `Store.new!` shows when
Lattice has not typed it. This file's own members add both from their written signatures
(`owned_here`): one returning `Self` or its owner is a constructor (`made_here`), and one
whose first parameter is `&mut` takes a unique receiver (`unique_here`). A type that
borrows, as `Cursor` over its `&'a str` does, leaves Lattice's type of its constructor's
result unsettled, so without these its own `&mut self` members made nothing `mut`.

`typed` lists, by binder, the `let`s whose value shows its type without a signature, for
the bindings Lattice left unsettled. Lattice types a std call through the standard library's
sidecar, which a clean clone's `bootstrap.sh` does not have
([#697](<../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>)),
and gives an array literal no type at all, so without this such a binding was never judged
and a `mut` it needs could not be inferred. `held` is the type a binding is judged as: its
own when Lattice settled a value, and its evident one otherwise.

Lattice does not walk a `test`'s body, so the query knows none of its bindings, and outside
the deep scope it records no binding nested in a `loop`, a `for` or a guard row. `tested` is
a second query for them: each test is walked as a nullary function of the same body
(`as_function`), so its spans are the test's, and the whole file is walked in the deep scope
(`voltaic_lattice.walk_deep`). A use inside a test is read against it, and so is a use whose
binding the first query did not record, and the evident types are read against it too. It is
asked of nothing else, so no other inference sees its types.

```voltaic
type Methods = Vec (String, String)

@derive Debug Clone
pub(crate) data Evidence
  unique (Vec (String, String))
  typed  (Vec (Span, Ty))

  pub(crate) held : Span -> Ty -> Ty
  held binder ty =
    | crate.borrow.holds_value (&ty)                           = ty
    | typed.iter!.find (e -> e.0 == binder) is Some found = found.1.clone!
    | _                                                        = ty

pub(crate) Evidence.of : &Program -> &Path -> &voltaic_lattice.Query -> Option (&voltaic_lattice.Query) -> Self
Evidence.of program from query tests =
  read = published_elsewhere program from
  Evidence
    typed: evident_of program query tests read.1.as_slice!
    unique: read.0

pub(crate) tested : &Program -> &voltaic_lattice.Query -> Option voltaic_lattice.Query
tested program query =
  | program.items.is_empty! = None
  | _                       =
    mut copy = program.clone!
    copy.items = (program.items.iter!.enumerate!.map (pair -> as_function pair.1 pair.0)).collect!
    found   = voltaic_lattice.walk_deep (&copy) (&query.report.known)
    outcome = voltaic_lattice.solve_with (&found.store) (&found.known)
    Some (voltaic_lattice.Query report: found outcome: outcome)

as_function : &Item -> usize -> Item
as_function item at =
  | item is Item.Test t = Item.Fn (voltaic_ast.FnDecl
    name: voltaic_ast.Ident text: (format "__vlt_test_{at}") span: t.span
    owner: None
    sig: voltaic_ast.Signature.default!
    clauses: vec (voltaic_ast.Clause
      patterns: Vec.new!
      body: voltaic_ast.ClauseBody.Plain $ t.body.clone!
      wheres: Vec.new!
      span: t.span
      trailing: None
      leading: Vec.new!
      refinements: Vec.new!)
    visibility: voltaic_ast.Visibility.Private
    span: t.span
    leading: Vec.new!
    trailing: None
    member: false
    class_block: None)
  | _                   = item.clone!

published_elsewhere : &Program -> &Path -> (Methods, Methods)
published_elsewhere program from =
  paths : Vec PathBuf = Vec.new!
  | crate.resolve.vlt_above from is Some dir = crate.resolve.gather (&dir) $ &mut paths
  own = crate.resolve.own_sidecar from
  paths.retain (p -> p != &own)
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import decl and (crate.resolve.import_crate $ decl.path.as_str!) is Some named and named != "crate" = paths.extend (crate.packages.crate_interfaces from $ named.as_str!)
  paths.sort!
  paths.dedup!
  unique = Vec.new!
  made   = Vec.new!
  each = paths.iter!
  loop
    Some path = each.next! else break
    | std.fs.read_to_string path is Ok text =
      sidecar = voltaic_lattice.read_sidecar $ &text
      unique.extend (unique_in $ &sidecar)
      made.extend (made_in $ &sidecar)
  here = owned_here program
  made.extend (here.iter!.filter_map (pair -> made_here pair.0.as_str! $ &pair.1))
  unique.extend (here.iter!.filter_map (pair -> unique_here pair.0.as_str! $ &pair.1))
  (unique, made)

owned_here : &Program -> Vec (String, voltaic_ast.FnDecl)
owned_here program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and &f.owner is Some owner = found.push ((bare_owner $ &owner.text).to_string!, f.clone!)
    | item is Item.Instance block                  =
      members = block.members.iter!
      loop
        Some member = members.next! else break
        | member is voltaic_ast.ClassMember.Method f = found.push ((bare_owner $ &block.target.head.text).to_string!, f.clone!)
    | _                                            = ()
  found

made_here : &str -> &voltaic_ast.FnDecl -> Option (String, String)
made_here owner f =
  | &f.sig.ret is Some written =
    head = (written.text.split '<').next!.unwrap_or ""
    | head == "Self" or head == owner = Some (owner.to_string!, f.name.text.clone!)
    | _                               = None
  | _                          = None

unique_here : &str -> &voltaic_ast.FnDecl -> Option (String, String)
unique_here owner f =
  | f.sig.params.first! is Some first and &first.ty is Some written and written.text.starts_with "&mut " = Some (owner.to_string!, f.name.text.clone!)
  | _                                                                                                    = None

unique_in : &voltaic_lattice.Sidecar -> Vec (String, String)
unique_in sidecar =
  found = Vec.new!
  it = sidecar.published.iter!
  loop
    Some row = it.next! else break
    judged = voltaic_lattice.Judgement.read $ &row.judgement
    owner  = receiver_head $ &judged.ty
    | judged.modes.first! is Some first and (first.0 == "it" or first.0 == "self") and first.1 == "unique" and method_of sidecar (&owner) (&row.name) = found.push (owner, row.name.clone!)
  found

made_in : &voltaic_lattice.Sidecar -> Vec (String, String)
made_in sidecar =
  found = Vec.new!
  it = sidecar.published.iter!
  loop
    Some row = it.next! else break
    ty     = (voltaic_lattice.Judgement.read $ &row.judgement).ty
    owner  = returned_head $ &ty
    holder = receiver_head $ &ty
    | method_of sidecar (&owner) $ &row.name  = found.push (owner, row.name.clone!)
    | method_of sidecar (&holder) $ &row.name =
      result = ((ty.rsplit " -> ").next!.unwrap_or "").trim!.to_string!
      found.push (format "{holder}.{row.name}", result)
  found

method_of : &voltaic_lattice.Sidecar -> &str -> &str -> bool
method_of sidecar owner name = sidecar.members.iter!.any (m -> not m.is_field and m.owner == owner and m.name == name)

receiver_head : &str -> String
receiver_head ty =
  first = (ty.split " -> ").next!.unwrap_or ""
  ((first.split '<').next!.unwrap_or "").trim!.to_string!

returned_head : &str -> String
returned_head ty =
  last = (ty.rsplit " -> ").next!.unwrap_or ""
  ((last.split '<').next!.unwrap_or "").trim!.to_string!
```

`evident_of` visits every `let` of a plain name whose value could show its type
(`let_site`, `shaped`) and keeps those whose value does. `evident` reads one value: an array
literal, or `.to_vec` of one, is a `Vec` (`owned_literal`), as is any `.to_vec`; a std
collection's constructor is that collection, and a function another file publishes as
returning its own type is that type (`constructed`); `.to_string` is a `String`, and
`.clone` or `.to_owned` is what its receiver holds (`owned`). A method that draws an iterator
from a std collection or a string, or an adaptor over such an iterator, is read as some
iterator, `.peekable` as `Peekable` (`drawn`), which is what lets `.next!` on a cursor make it
`mut`. A receiver's type is Lattice's when it settled a value, and otherwise, for a name, the
evident type of the `let` that binds it, found among those kept so far (`seen_of`, the binder
being the local the name reaches, `local_of`), so `word.clone!` after `word = s.to_string!`
is a `String`. A method of another file's type gives the result its sidecar publishes, which
`made_in` keeps beside the constructors as `Owner.method` (`result_of`): a value it names
(`value_of`) is the binding's type, and `.clone!` of a reference it returns is the referent
(`cloned_result`), so `t = p.peek!.clone!` holds a `Token`. Each is exact for the types it
names, and answers nothing for any other receiver, so a method of a type of the program's own
is never read as std's.

```voltaic
evident_of : &Program -> &voltaic_lattice.Query -> Option (&voltaic_lattice.Query) -> &[(String, String)] -> Vec (Span, Ty)
evident_of program query tests made =
  copy  = program.clone!
  found = RefCell.new $ Vec.new!
  crate.visit.rewrite_program (&mut copy) (Pass.Lets $ &found)
  reading =
    | tests is Some deep = deep
    | _                  = query
  kept = Vec.new!
  it = found.into_inner!.into_iter!
  loop
    Some held = it.next! else break
    | evident (&held.1) reading made kept.as_slice! is Some ty = kept.push (held.0, ty)
  kept

pub(crate) let_site : &Expr -> &RefCell (Vec (Span, Expr)) -> ()
let_site e found =
  | e is Expr.Binding b and &b.pattern is Pattern.Binding name and shaped (&b.value) = found.borrow_mut!.push (name.span, b.value.clone!)

shaped : &Expr -> bool
shaped e =
  | e is Expr.List { .. } or Expr.ArrayRepeat { .. } or Expr.Paren { .. } or Expr.Dot { .. } = true
  | e is Expr.Call { callee, .. }                                                            = callee.as_ref! is Expr.Path { .. }
  | _                                                                                        = false

evident : &Expr -> &voltaic_lattice.Query -> &[(String, String)] -> &[(Span, Ty)] -> Option Ty
evident e query made prior =
  | owned_literal e                                                            = Some $ Ty.applied "Vec" (vec $ Ty.named "_")
  | e is Expr.Paren { inner, .. }                                              = evident inner query made prior
  | e is Expr.Call { callee, .. } and callee.as_ref! is Expr.Path { text, .. } = constructed text made
  | e is Expr.Dot { recv, name, args, .. }                                     = drawn recv name.text.as_str! args.as_slice! query made prior
  | _                                                                          = None

owned_literal : &Expr -> bool
owned_literal e =
  | e is Expr.List { .. } or Expr.ArrayRepeat { .. }           = true
  | e is Expr.Paren { inner, .. }                              = owned_literal inner
  | e is Expr.Dot { recv, name, .. } and name.text == "to_vec" = owned_literal recv
  | _                                                          = false

constructed : &str -> &[(String, String)] -> Option Ty
constructed text made =
  | text.rsplit_once "::" is Some halves =
    head = (halves.0.rsplit "::").next!.unwrap_or halves.0
    | CONSTRUCTORS.contains (&halves.1) and COLLECTIONS.contains (&head) or made.iter!.any (m -> m.0 == head and m.1 == halves.1) = Some $ Ty.named head
    | _                                                                                                                           = None
  | _                                    = None

drawn : &Expr -> &str -> &[Expr] -> &voltaic_lattice.Query -> &[(String, String)] -> &[(Span, Ty)] -> Option Ty
drawn recv name args query made prior =
  seen : Option Ty = seen_of recv query prior
  bare = args.iter!.all (a -> a is Expr.Unit { .. })
  cloned : Option Ty = cloned_result recv query made prior
  | bare and name == "to_vec"                                    = Some $ Ty.applied "Vec" (vec $ Ty.named "_")
  | bare and name == "to_string"                                 = Some $ Ty.named "String"
  | bare and (name == "clone" or name == "to_owned")             = ((seen.filter crate.borrow.holds_value).map owned).or cloned
  | SOURCES.contains (&name) and collection (&seen)              = Some $ Ty.named voltaic_lattice.ITERATOR_WITNESS.0
  | name == "peekable" and iterator recv query made prior        = Some $ Ty.named voltaic_lattice.PEEKABLE
  | ADAPTORS.contains (&name) and iterator recv query made prior = Some $ Ty.named voltaic_lattice.ITERATOR_WITNESS.0
  | _                                                            = (result_of recv name query made prior).and_then (r -> value_of r.as_str!)

result_of : &Expr -> &str -> &voltaic_lattice.Query -> &[(String, String)] -> &[(Span, Ty)] -> Option String
result_of recv name query made prior =
  | seen_of recv query prior is Some (Ty.Con { name = owner, .. }) =
    short = bare_owner $ &owner
    key   = format "{short}.{name}"
    (made.iter!.find (m -> m.0 == key)).map (m -> m.1.replace "Self" short)
  | _                                                              = None

cloned_result : &Expr -> &voltaic_lattice.Query -> &[(String, String)] -> &[(Span, Ty)] -> Option Ty
cloned_result recv query made prior =
  | recv is Expr.Dot { recv = inner, name, .. } and result_of inner (&name.text) query made prior is Some result =
    referent = (result.strip_prefix '&').unwrap_or (&result)
    value_of $ (referent.strip_prefix "'a ").unwrap_or referent
  | _                                                                                                            = None

value_of : &str -> Option Ty
value_of text =
  head = ((text.split '<').next!.unwrap_or "").trim!
  | text.starts_with '&' or not head.chars!.next!.is_some_and (c -> c.is_ascii_uppercase!) or head.contains "::" = None
  | _                                                                                                            = Some $ Ty.named head

seen_of : &Expr -> &voltaic_lattice.Query -> &[(Span, Ty)] -> Option Ty
seen_of recv query prior =
  settled = (query.type_of recv.span!).map beneath
  | settled.as_ref!.is_some_and crate.borrow.holds_value                     = settled
  | recv is Expr.Ident id and local_of (&id.text) id.span.0 query is Some at = (prior.iter!.rev!.find (p -> p.0 == at)).map (p -> p.1.clone!)
  | _                                                                        = settled

local_of : &str -> usize -> &voltaic_lattice.Query -> Option Span
local_of name at query =
  found = (query.report.store.locals!.iter!.filter (l -> l.name == name and l.reaches at)).min_by_key (l -> (l.visible.1 - l.visible.0, usize.MAX - l.span.0))
  found.map (l -> l.span)

collection : &Option Ty -> bool
collection seen =
  | seen is Some (Ty.Con { name, .. }) = COLLECTIONS.contains (&name.as_str!) or name == "str" or name.starts_with '['
  | _                                  = false

iterator : &Expr -> &voltaic_lattice.Query -> &[(String, String)] -> &[(Span, Ty)] -> bool
iterator recv query made prior = ((evident recv query made prior).or (seen_of recv query prior)).is_some_and (t -> t == Ty.named voltaic_lattice.ITERATOR_WITNESS.0 or t == Ty.named voltaic_lattice.PEEKABLE)

beneath : Ty -> Ty
beneath t = peeled $ peeled t

peeled : Ty -> Ty
peeled t =
  | &t is Ty.Con { name, args, .. } and (name == "&" or name == "&mut") and args.len! == 1 = args[0].clone!
  | _                                                                                      = t

owned : Ty -> Ty
owned t =
  | &t is Ty.Con { name, .. } and name == "str"        = Ty.named "String"
  | &t is Ty.Con { name, .. } and name.starts_with '[' = Ty.applied "Vec" (vec $ Ty.named "_")
  | _                                                  = t

CONSTRUCTORS : &[&str] = &["new", "with_capacity", "default", "from", "from_iter"]
COLLECTIONS : &[&str] = &["Vec", "String", "VecDeque", "HashMap", "HashSet", "BTreeMap", "BTreeSet", "BinaryHeap"]
SOURCES : &[&str] = &["chars", "char_indices", "bytes", "lines", "split_whitespace", "split_ascii_whitespace", "split", "rsplit", "splitn", "rsplitn", "split_terminator", "split_inclusive", "matches", "match_indices", "iter", "iter_mut", "into_iter", "drain", "keys", "values", "values_mut", "into_keys", "into_values", "windows", "chunks", "chunks_exact"]
ADAPTORS : &[&str] = &["map", "filter", "filter_map", "enumerate", "rev", "skip", "take", "zip", "chain", "cloned", "copied", "flat_map", "flatten", "skip_while", "take_while", "step_by", "fuse", "inspect", "scan", "map_while"]
```
