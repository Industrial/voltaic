# Macros called like functions

A macro is called the way a function is: `print "{a} {b}"`, `assert_eq a b`, `vec 1 2 3`,
and `unreachable!` when it takes nothing. The parser cannot tell such a call from a
function call, because the difference is what the name refers to, so this pass decides it
after parsing and before Lattice, by
[doc 139 §7.1](<../../../docs/139 - Voltaic 4 Tokens.md#71-the-40-spelling-and-the-recognition-rule>)'s
order. A name in callee position is, first match winning:

1. a function when a Voltaic binding names it: a local or parameter in scope at the call,
   or a function, constant or plainly imported name of the file;
2. a macro when a `macro_rules!` in a `rust` block of the file defines it;
3. a macro when an import marked `@voltaic::macro` brings it in
   ([§12 OQ9](<../../../docs/139 - Voltaic 4 Tokens.md#12-open-questions>));
4. a macro when it is one of Rust's standard macros, the table in
   [`voltaic-ast`'s `std_macro`](../../voltaic-ast/vlt/std_macro.vlt.md), alone or
   after `std::`, `core::` or `alloc::`;
5. otherwise a function.

A recognised call becomes the `MacroCall` node `name! \-> a \-> b` builds, so the
emitter and Lattice see what they always saw
([§7.2](<../../../docs/139 - Voltaic 4 Tokens.md#72-lowering>)). `print` is the one name
the table renames: it lowers to `println!` at every arity, and Rust's own `print!` is
reached as `std::print`. A called name that is both a function of the file and a
`macro_rules!` in it is `VLT0174`, since Voltaic's call site no longer says which
namespace it means.

The other half is the bare `name!` of [§6](<../../../docs/139 - Voltaic 4 Tokens.md#61-the-40-spelling-and-the-lexing-rule>):
the parser reads it as a macro call with no arguments, the 3.x reading, and this pass makes
it the no-argument call `name ()` makes when the name is known not to be a macro: rule 1
names it and nothing in the file defines a macro of that name, or it is a path through a
type, `Vec::new!`, since Rust has no associated macros. Two more names count here and not
in rule 1, unless they are standard macros: an operation a class of the file declares,
which a capability may supply (`factor!`, #780), and a function a `rust` item of the file
declares at its top level (#787). Either way the 3.x reading was a
macro call of a non-macro, which rustc refused, so the window stays additive
([§2.3](<../../../docs/139 - Voltaic 4 Tokens.md#23-doc-138-44-the-split-is-not-needed>)).

`MacroScope` is what the hook reads for one item: the file's own names, the macros the file
defines or marks, and the names bound inside the item with the span each is in scope
over, from [`scope`](scope.vlt.md). `recognise_macros` runs the pass over a program and
answers the ambiguities it found. `recognise_macros_at` does the same for a program read
from a path, and also takes as macros the imported names whose crate's interface files
publish them with a `name macro` line, which is what retires the `@voltaic::macro` mark for
a crate that has an interface
([doc 139 §12 OQ9](<../../../docs/139 - Voltaic 4 Tokens.md#12-open-questions>),
[doc 143 §1.1](<../../../docs/143 - The Workspace and the Freeze.md#11-what-it-holds>)).

```voltaic
import std.path.{Path, PathBuf}

import voltaic_ast.{Span, Trivia, TriviaKind}

import crate.annotate.Unresolved
import crate.visit.Pass

@derive Debug PartialEq Eq
pub data MacroScope
  pub defined  (Vec String)
  pub macros   (Vec String)
  pub callable (Vec String)
  pub bound    (Vec (String, Span))
  pub found    (RefCell (Vec (String, Span)))

pub recognise_macros : &mut Program -> Vec Unresolved
recognise_macros program =
  macros   = marked_macros $ &mut program.items
  defined  = file_names $ &program.items
  callable = callable_names $ &program.items
  recognise_in (&mut program.items) (defined.as_slice!, callable.as_slice!) $ macros.as_slice!

pub recognise_macros_at : &mut Program -> &Path -> Vec Unresolved
recognise_macros_at program from =
  macros    = marked_macros $ &mut program.items
  published = interface_macros (&program.items) from
  defined   = file_names $ &program.items
  callable  = callable_names $ &program.items
  defined.retain (d -> not published.contains d)
  macros.extend published
  recognise_in (&mut program.items) (defined.as_slice!, callable.as_slice!) $ macros.as_slice!

recognise_in : &mut [Item] -> (&[String], &[String]) -> &[String] -> Vec Unresolved
recognise_in items defined macros =
  out = Vec.new!
  it = items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Module m =
      | &mut m.items is Some nested = out.extend (recognise_in nested defined macros)
      ()
    | _                     =
      known = MacroScope
        defined: defined.0.to_vec!
        macros: macros.to_vec!
        callable: defined.1.to_vec!
        bound: crate.scope.bound_in item
        found: RefCell.new $ Vec.new!
      crate.visit.rewrite_item item $ Pass.Macros $ &known
      out.extend (known.found.into_inner!.into_iter!.map ambiguous)
  out

ambiguous : (String, Span) -> Unresolved
ambiguous pair = Unresolved
  name: "rename one: Rust keeps macros and functions apart, and Voltaic calls both the same way".to_string!
  shown: format "`{pair.0}` is both a function here and a `macro_rules!` in this file"
  span: pair.1
  code: Code.MacroAmbiguous
  related: Vec.new!
```

`file_names` lists rule 1's names at file scope, `callable_names` the class operations
and `rust` functions only a bare `name!` reads as calls, and `marked_macros` rule 2's and rule 3's,
taking the `@voltaic::macro` mark off its import so that it never reaches the Rust.
`import_names` reads the names an import brings in, `macro_rules_names` the names a
block of Rust defines with `macro_rules!`, and `rust_fn_names` the functions it declares
outside any braces.

```voltaic
file_names : &[Item] -> Vec String
file_names items =
  names = Vec.new!
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f                                    = names.push f.name.text.clone!
    | item is Item.Const c                                 = names.push c.name.text.clone!
    | item is Item.Import i and not is_marked (&i.leading) =
      names.extend (import_names $ i.path.as_str!)
      | &i.alias is Some a = names.push a.text.clone!
    | item is Item.Module m                                =
      | &m.items is Some nested = names.extend (file_names nested)
    | _                                                    = ()
  names

callable_names : &[Item] -> Vec String
callable_names items =
  names = Vec.new!
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Class c      =
      members = c.members.iter!
      loop
        Some member = members.next! else break
        | member is ClassMember.Method f = names.push f.name.text.clone!
    | item is Item.InlineRust r = names.extend (rust_fn_names $ &r.code)
    | item is Item.Module m     =
      | &m.items is Some nested = names.extend (callable_names nested)
    | _                         = ()
  names

marked_macros : &mut [Item] -> Vec String
marked_macros items =
  names = Vec.new!
  it = items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.InlineRust r                        = names.extend (macro_rules_names $ &r.code)
    | item is Item.Import i and is_marked (&i.leading) =
      names.extend (import_names $ i.path.as_str!)
      | &i.alias is Some a = names.push a.text.clone!
      i.leading.retain (t -> not is_mark t)
    | item is Item.Module m                            =
      | &mut m.items is Some nested = names.extend (marked_macros nested)
    | _                                                = ()
  names

interface_macros : &[Item] -> &Path -> Vec String
interface_macros items from =
  names : Vec String = Vec.new!
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Import i =
      | is_marked $ &i.leading                             = ()
      | crate.resolve.import_crate (&i.path) is Some named =
        mut paths : Vec PathBuf = Vec.new!
        | named == "crate" =
          | crate.resolve.vlt_above from is Some dir = crate.resolve.gather (&dir) $ &mut paths
        | _                =
          paths = crate.packages.crate_interfaces from $ &named
        mut published : Vec String = Vec.new!
        each = paths.iter!
        loop
          Some path = each.next! else break
          | std.fs.read_to_string path is Ok text =
            read = voltaic_lattice.read_sidecar $ &text
            published.extend read.macros
        | published.is_empty!        = ()
        | i.path.trim!.ends_with '*' =
          names.extend published
          ()
        | _                          =
          pieces = (imported_pairs $ &i.path).into_iter!
          loop
            Some pair = pieces.next! else break
            | published.contains (&pair.0) =
              local =
                | &i.alias is Some a = a.text.clone!
                | _                  = pair.1
              names.push local
          ()
  names

imported_pairs : &str -> Vec (String, String)
imported_pairs path =
  inner =
    | path.find '{' is Some open = (path.split_at (open + 1)).1.trim_end_matches '}'
    | _                          = path
  pairs : Vec (String, String) = Vec.new!
  it = inner.split ','
  loop
    Some piece = it.next! else break
    halves   = (piece.split_once " as ").unwrap_or (piece, piece)
    original = ((halves.0.rsplit "::").next!.unwrap_or "").trim!
    local    = ((halves.1.rsplit "::").next!.unwrap_or "").trim!
    | not original.is_empty! and original != "*" = pairs.push (original.to_string!, local.to_string!)
  pairs

is_marked : &[Trivia] -> bool
is_marked leading = leading.iter!.any is_mark

is_mark : &Trivia -> bool
is_mark t = t.kind == TriviaKind.Attribute and t.text.trim! == "voltaic::macro"

import_names : &str -> Vec String
import_names path =
  inner =
    | path.find '{' is Some open = (path.split_at (open + 1)).1.trim_end_matches '}'
    | _                          = path
  names = Vec.new!
  it = inner.split ','
  loop
    Some piece = it.next! else break
    named = (piece.rsplit " as ").next!.unwrap_or ""
    word  = ((named.rsplit "::").next!.unwrap_or "").trim!
    | not word.is_empty! and word != "*" = names.push word.to_string!
  names

pub(crate) macro_rules_names : &str -> Vec String
macro_rules_names code =
  names = Vec.new!
  rest  = code
  loop
    Some at = rest.find "macro_rules!" else break
    after         = rest[at + 12..rest.len!].trim_start!
    word : String = (after.chars!.take_while (c -> c.is_alphanumeric! or *c == '_')).collect!
    | not word.is_empty! = names.push word
    rest = &rest[at + 12..rest.len!]
  names

pub(crate) rust_fn_names : &str -> Vec String
rust_fn_names code =
  names : Vec String = Vec.new!
  depth : i32        = 0
  mut word           = String.new!
  after_fn           = false
  it = code.chars!
  loop
    Some c = it.next! else break
    | c.is_alphanumeric! or c == '_' = word.push c
    | _                              =
      | after_fn and depth == 0 and not word.is_empty! = names.push word.clone!
      after_fn = word == "fn" or after_fn and word.is_empty! and c.is_whitespace!
      word.clear!
      | c == '{' = depth += 1
      | c == '}' = depth -= 1
  names
```

`macro_site` is the hook. A call whose callee rule 2, 3 or 4 recognises becomes a macro
call, its lone `()` dropped so that `todo ()` is `todo!()`; a `$` application whose callee
already became one joins its arguments to it, as the `$` fold does for a function. A bare
`name!` that names a function becomes the call `name ()` builds.

```voltaic
pub(crate) macro_site : &mut Expr -> &MacroScope -> ()
macro_site e known =
  | recognised e known is Some replaced =
    *e = replaced
    ()
  | _                                   = ()

recognised : &Expr -> &MacroScope -> Option Expr
recognised e known = 'done
  | e is Expr.Call { callee, args, is_dollar, span } and *is_dollar and callee.as_ref! is Expr.MacroCall { .. } =
    Expr.MacroCall {
      name,
      args = held,
      ..
    } = callee.as_ref! else break 'done None
    mut joined = held.clone!
    joined.extend (args.iter!.cloned!)
    Some (Expr.MacroCall name: name.clone! args: joined span: (*span))
  | e is Expr.Call { callee, args, span, .. }                                                                   =
    name = callee_name $ callee.as_ref!
    | not is_macro known (&name) callee.span! or name == "print" and not formats args = None
    | _                                                                               =
      kept =
        | args.as_slice! is [Expr.Unit { .. }] = Vec.new!
        | _                                    = args.clone!
      Some (Expr.MacroCall name: (lowered name) args: kept span: (*span))
  | e is Expr.MacroCall { name, args, span } and args.is_empty! and names_a_function known name (*span)         = Some (Expr.Call
    callee: Box.new $ callee_of name $ *span
    args: vec (Expr.Unit span: (span.1 - 1, span.1))
    is_dollar: false
    span: *span)
  | _                                                                                                           = None
```

`is_macro` is the recognition order for a called name. A path counts only when it is a
standard macro reached through `std`, `core` or `alloc`. `names_a_function` answers the
bare `name!` case, and `bound_at` whether a local of that name is in scope at a span.
`formats` says a call's first argument is a string literal, which `print` needs to be the
macro: `print line` was the function call `print(line)` in 3.x, refused by rustc with a
hint the check corpus pins, and it stays that call.
`callee_name` reads the name a callee spells, `callee_of` rebuilds the callee the parser
would have built for `name ()`, and `lowered` renames `print`.

```voltaic
pub(crate) is_macro : &MacroScope -> &str -> Span -> bool
is_macro known name at =
  | name.contains "::"     =
    | ((name.strip_prefix "std::").or (name.strip_prefix "core::")).or (name.strip_prefix "alloc::") is Some rest = not rest.contains "::" and (voltaic_ast.std_macro rest).is_some!
    | _                                                                                                           = false
  | bound_at known name at = false
  | _                      =
    defined = known.defined.iter!.any (d -> d == name)
    macro   = known.macros.iter!.any (m -> m == name)
    | defined and macro =
      known.found.borrow_mut!.push (name.to_string!, at)
      false
    | defined           = false
    | macro             = true
    | _                 = (voltaic_ast.std_macro name).is_some!

pub(crate) names_a_function : &MacroScope -> &str -> Span -> bool
names_a_function known name at =
  | name.contains "::"                                                 =
    segments : Vec (&str) = (name.split "::").collect!
    owner = segments[segments.len! - 2]
    owner.chars!.next!.is_some_and char.is_uppercase
  | known.macros.iter!.any (m -> m == name)                            = false
  | bound_at known name at or known.defined.iter!.any (d -> d == name) = true
  | _                                                                  = known.callable.iter!.any (d -> d == name) and (voltaic_ast.std_macro name).is_none!

bound_at : &MacroScope -> &str -> Span -> bool
bound_at known name at = known.bound.iter!.any (b -> b.0 == name and within b.1 at)

within : Span -> Span -> bool
within outer inner = outer.0 <= inner.0 and inner.1 <= outer.1

formats : &[Expr] -> bool
formats args =
  | args.first! is Some first = unparen first is Expr.StrLit { .. } or Expr.StrInterp { .. }
  | _                         = false

unparen : &Expr -> &Expr
unparen e =
  | e is Expr.Paren { inner, .. } = unparen $ inner.as_ref!
  | _                             = e

callee_name : &Expr -> Option String
callee_name (Expr.Ident id) = Some $ id.text.clone!
callee_name (Expr.Path { text, .. }) = Some $ text.clone!
callee_name _ = None

callee_of : &str -> Span -> Expr
callee_of name span =
  at = (span.0, span.1 - 1)
  | name.contains "::" = Expr.Path text: name.to_string! span: at
  | _                  = Expr.Ident $ Ident text: name.to_string! span: at

lowered : String -> String
lowered name =
  | name == "print" = "println".to_string!
  | _               = name
```

The 4.0 rewrites [`migrate4/macro_call`](migrate4/macro_call.vlt.md) and
[`migrate4/bang_call`](migrate4/bang_call.vlt.md) ask the same questions of a parsed file
before they respell a call, so that a call is respelled only when its new spelling is read
the same way. `call_sites` gives them each item's `MacroScope` with the calls inside it,
which `call_site` collects: every macro call, call and method call, inner ones included.
`cursor_site` collects the loops the parser folded from a cursor, `mut it = e` and a `loop`
stepping it, whose `.next ()` and `.into_iter ()` the folded node no longer holds.

```voltaic
pub(crate) call_sites : &mut Program -> Vec (MacroScope, Vec Expr)
call_sites program =
  macros   = marked_macros $ &mut program.items
  defined  = file_names $ &program.items
  callable = callable_names $ &program.items
  sites_in (&mut program.items) (defined.as_slice!, callable.as_slice!) $ macros.as_slice!

sites_in : &mut [Item] -> (&[String], &[String]) -> &[String] -> Vec (MacroScope, Vec Expr)
sites_in items defined macros =
  out = Vec.new!
  it = items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Module m =
      | &mut m.items is Some nested = out.extend (sites_in nested defined macros)
      ()
    | _                     =
      found = RefCell.new $ Vec.new!
      crate.visit.rewrite_item item $ Pass.Calls $ &found
      scope = MacroScope
        defined: defined.0.to_vec!
        macros: macros.to_vec!
        callable: defined.1.to_vec!
        bound: crate.scope.bound_in item
        found: RefCell.new $ Vec.new!
      out.push (scope, found.into_inner!)
  out

pub(crate) call_site : &Expr -> &RefCell (Vec Expr) -> ()
call_site e found =
  | e is Expr.MacroCall { .. } or Expr.Call { .. } or Expr.Dot { .. } = found.borrow_mut!.push e.clone!

pub(crate) cursor_site : &Expr -> &RefCell (Vec Expr) -> ()
cursor_site e found =
  | e is Expr.For { cursor = Some _, .. } = found.borrow_mut!.push e.clone!
```

```voltaic
test "the names a block of Rust defines with macro_rules"
  assert_eq (macro_rules_names "macro_rules! loud {{ }}\nmacro_rules!pair{{}}") (["loud".to_string!, "pair".to_string!].to_vec!)
  assert_eq (import_names "anyhow::{{bail, ensure as must}}") (["bail".to_string!, "must".to_string!].to_vec!)
  assert (import_names "std::fs::*").is_empty!

test "the functions a block of Rust declares at its top level"
  assert_eq (rust_fn_names "pub fn escaped() -> String {{ inner() }}\nimpl A {{ fn hidden(&self) {{}} }}\nfn  spaced<T>(t: T) {{}}") (["escaped".to_string!, "spaced".to_string!].to_vec!)
```
