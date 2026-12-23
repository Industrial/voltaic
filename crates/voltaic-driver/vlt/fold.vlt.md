# Folding `$` by arity

`f a $ b` parses as `f a` applied to `b`, a call of a call. When `f` is known to take
two arguments the emitter should print `f(a, b)`. This pass folds such chains, using the
arity of every function it can see, before Lattice walks the program.
[doc 50, Currying](<../../../docs/50 - 56 - Currying.md>) is the design of application.

`Arities` maps a function's name to the number of parameters it is declared with. A
name declared twice with different arities is left out, and an imported name never
replaces a local one.

```voltaic
import std::path::PathBuf

import voltaic_lattice::Ty

import crate::visit::{Pass, rewrite_program}

@derive Debug Clone Default PartialEq Eq
pub data Arities
  known (BTreeMap String usize)

  gather : &mut Self -> &[Item] -> &mut Vec String -> ()
  gather items ambiguous =
    mut each = items.into_iter ()
    loop
      Some item = each.next () else break
      | item is Item::Fn decl     =
        arity = decl.sig.params.len ()
        clash = (known.insert (decl.name.text.clone ()) arity).is_some_and (!= arity)
        | clash = ambiguous.push (decl.name.text.clone ())
      | item is Item::Module decl =
        | &decl.items is Some inner = it.gather inner ambiguous
      | _                         = ()
    ()

pub(crate) Arities::from_items : &[Item] -> &[(String, usize)] -> Self
Arities::from_items items imported =
  mut table     = Arities::default ()
  mut ambiguous = Vec::new ()
  table.gather items (&mut ambiguous)
  mut each = imported.iter ()
  loop
    Some pair = each.next () else break
    | !table.known.contains_key (&pair.0) && !ambiguous.contains (&pair.0) =
      _ = table.known.insert (pair.0.clone ()) pair.1
  mut it = ambiguous.into_iter ()
  loop
    Some name = it.next () else break
    table.known.remove (&name)
  table
```

`fold_dollars_with` builds the table from the program and the imported arities and runs
the `Fold` pass of [`visit`](visit.vlt.md).

```voltaic
pub fold_dollars : &mut Program -> ()
fold_dollars program = fold_dollars_with program $ &[]

pub fold_dollars_with : &mut Program -> &[(String, usize)] -> ()
fold_dollars_with program imported =
  table = Arities::from_items (&program.items) imported
  | table.known.is_empty () =
    return ()
  rewrite_program program (Pass::Fold $ &table)
  ()
```

`imported_arities` reads the arity of each imported function from the sidecar of the
file that declares it. `arrows` counts the arrows of a signature's text and
`parameters` those of a type.

```voltaic
pub imported_arities : &Program -> &Path -> Vec (String, usize)
imported_arities program from =
  mut found : Vec (String, usize) = Vec::new ()
  imports = crate::dependency::imported_paths program
  | imports.is_empty () =
    return found
  root     = crate::resolve::workspace_above from
  mut deps = None
  mut it = imports.iter ()
  loop
    Some pair = it.next () else break
    head = (pair.0.split "::").next ().unwrap_or ""
    last = (pair.0.rsplit "::").next ().unwrap_or ""
    mut paths : Vec PathBuf = Vec::new ()
    mut arities : Vec usize = Vec::new ()
    | head == "crate"                                                                =
      segments : Vec &str = (pair.0.split "::").collect ()
      unit = (segments.get $ segments.len ().saturating_sub 2).copied ().unwrap_or ""
      | segments.len () >= 3 = arities := crate_arities from unit last
      | _                    = arities := crate_arities from "" last
    | root.as_ref () is Some top && crate::resolve::crate_of (&pair.0) is Some named = paths := crate::resolve::sidecars_of top $ named.as_str ()
    mut it1 = paths.iter ()
    loop
      Some path = it1.next () else break
      Ok text = std::fs::read_to_string path else continue
      published = voltaic_lattice::read_sidecar $ &text
      mut it2 = published.published.iter ()
      loop
        Some p = it2.next () else break
        n = arrows $ &(voltaic_lattice::Judgement::read $ &p.judgement).ty
        | p.name == last && !arities.contains (&n) && !published.lazies.contains (&p.name) = arities.push n
    | paths.is_empty () && head != "crate" =
      | deps.is_none ()              = deps := Some $ crate::dependency::dependency_signatures program from
      | deps.as_ref () is Some known =
        mut it3 = known.external.iter ()
        loop
          Some held = it3.next () else break
          n = parameters $ &held.1
          | held.0 == pair.1 && !arities.contains (&n) = arities.push n
    | arities.len () == 1                  = found.push (pair.1.clone (), arities[0])
  found
```

`crate_arities` reads the arities a name has in the crate the file belongs to. An import
that names its module (`crate::wrapped::copied`) is answered by that module's sidecar, or
its source when it has none, so two siblings that define one name with different arities
no longer cancel each other out. The crate-wide lookup is the fallback, for an import
that names no module or one that does not hold the name.

```voltaic
crate_arities : &Path -> &str -> &str -> Vec usize
crate_arities from unit last =
  mut found : Vec usize   = Vec::new ()
  mut paths : Vec PathBuf = Vec::new ()
  | crate::resolve::vlt_above from is Some dir = crate::resolve::gather (&dir) $ &mut paths
  paths.sort ()
  mut it = paths.iter ()
  loop
    Some path = it.next () else break
    | !unit.is_empty () && crate::resolve::module_stem path != unit =
      continue
    Ok text = std::fs::read_to_string path else continue
    published = voltaic_lattice::read_sidecar $ &text
    mut it1 = published.published.iter ()
    loop
      Some p = it1.next () else break
      n = arrows $ &(voltaic_lattice::Judgement::read $ &p.judgement).ty
      | p.name == last && !found.contains (&n) && !published.lazies.contains (&p.name) = found.push n
  | found.is_empty ()                      =
    mut it5 = (crate::resolve::unpublished_fns_in from unit).into_iter ()
    loop
      Some entry = it5.next () else break
      | entry.0 == last && !found.contains (&entry.1) = found.push entry.1
  | found.is_empty () && !unit.is_empty () =
    return crate_arities from "" last
  found
```

```voltaic
arrows : &str -> usize
arrows text =
  bytes             = text.as_bytes ()
  mut depth : i32   = 0
  mut count : usize = 0
  mut i             = 0
  loop
    | i >= bytes.len () =
      break
    c = bytes[i]
    | c == b'-' && i + 1 < bytes.len () && bytes[i + 1] == b'>' =
      | depth == 0 = count += 1
      i += 2
      continue
    | c == b'(' || c == b'[' || c == b'<'                       =
      depth += 1
    | c == b')' || c == b']' || c == b'>'                       =
      depth -= 1
    i += 1
  count

parameters : &Ty -> usize
parameters ty =
  mut rest          = ty.clone ()
  mut count : usize = 0
  loop
    | !rest.is_arrow () =
      break
    Ty::Con {
      args,
      ..
    } = rest.clone () else break
    count += 1
    rest := args[1].clone ()
  count

test "an arrow inside brackets is not a parameter"
  assert_eq! \-> arrows "u64 -> (u64 -> u64) -> Vec<u64>" \-> 2
  assert_eq! \-> arrows "Option<PathBuf>" \-> 0
```

`folded` recognises a call whose callee is itself a call of a known name short of its
arity, and returns the single call with the arguments joined.

```voltaic
pub(crate) fold_site : &mut Expr -> &Arities -> ()
fold_site e table =
  Some flat = folded e table else return ()
  *e := flat
  ()

folded : &Expr -> &Arities -> Option Expr
folded e table =
  Expr::Call {
    callee,
    args,
    span,
    ..
  } = e else return None
  Expr::Call {
    callee = inner,
    args = inner_args,
    ..
  } = bare callee else return None
  Expr::Ident name = bare inner else return None
  arity = (table.known.get (&name.text)).copied ()?
  | inner_args.is_empty () || inner_args.len () >= arity =
    return None
  | inner_args.as_slice () is [Expr::Unit { .. }]        =
    return None
  mut joined = inner_args.clone ()
  joined.extend (args.iter ().cloned ())
  Some (Expr::Call {
    callee = inner.clone (),
    args = joined,
    is_dollar = false,
    span = *span,
  })

bare : &Expr -> &Expr
bare e =
  | e is Expr::Paren { inner, .. } = bare $ inner.as_ref ()
  | _                              = e
```

An imported function of no parameters is called by naming it. `call_bare_nullaries`
turns each bare mention of such a name into a call, leaving constants, which are
written in capitals, alone.

```voltaic
pub call_bare_nullaries : &mut Program -> &[(String, usize)] -> ()
call_bare_nullaries program imported =
  local = Arities::from_items (&program.items) $ &[]
  names : Vec String = ((imported.iter ().filter (\p -> p.1 == 0 && !local.known.contains_key (&p.0) && !shouting (&p.0))).map (\p -> p.0.clone ())).collect ()
  | names.is_empty () =
    return ()
  rewrite_program program (Pass::Nullary $ names.as_slice ())
  ()

shouting : &str -> bool
shouting name = name.chars ().any char::is_alphabetic && !name.chars ().any (\c -> c.is_ascii_lowercase ())

pub(crate) nullary_site : &mut Expr -> &[String] -> ()
nullary_site e names =
  Some replaced = nullary_replacement e names else return ()
  *e := replaced
  ()

nullary_replacement : &Expr -> &[String] -> Option Expr
nullary_replacement e names =
  | e is Expr::Ident id && names.contains (&id.text)  = Some (Expr::Call {
    callee = Box::new $ e.clone (),
    args = vec! \-> Expr::Unit {
      span = id.span,
    },
    is_dollar = false,
    span = id.span,
  })
  | e is Expr::Call { callee, args, is_dollar, span } =
    Expr::Call {
      callee = inner,
      args = held,
      span = at,
      ..
    } = callee.as_ref () else return None
    Expr::Ident name = inner.as_ref () else return None
    | !names.contains (&name.text) || *at != name.span || held.len () != 1 =
      return None
    Some (Expr::Call {
      callee = inner.clone (),
      args = args.clone (),
      is_dollar = *is_dollar,
      span = *span,
    })
  | _                                                 = None
```
