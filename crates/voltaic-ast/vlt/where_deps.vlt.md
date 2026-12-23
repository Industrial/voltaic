# Dependencies between `where` entries

The entries of a `where` block may be written in any order, and are emitted in an order
where each comes after the entries it uses
([doc 55](<../../../docs/55 - 61 - Where Independence.md>)). `where_edges` lists, for each
entry, the entries its value names, and `where_cycle` finds a cycle among them, as the
names around it, so it can be reported.

```voltaic
import crate::{Expr, Stmt, StrInterpPart}

pub where_cycle : &[Stmt] -> Option (Vec String)
where_cycle entries =
  graph = where_edges entries
  mut state : Vec u8 = (std::iter::repeat_n 0u8 (entries.len ())).collect ()
  mut path = Vec::new ()
  n = entries.len ()
  mut it = (0..n).into_iter ()
  loop
    Some start = it.next () else break
    | state[start] == 0 && walk start (&graph) (&mut state) (&mut path) is Some found =
      return Some $ (found.iter ().filter_map (\i -> entries[*i].where_entry_name ())).collect ()
  None
```

`walk` is the depth-first search, marking each entry as on the path or finished.

```voltaic
pub(crate) walk : usize -> &[Vec usize] -> &mut [u8] -> &mut Vec usize -> Option (Vec usize)
walk at graph state path =
  state[at] := 1
  path.push at
  mut it = (&graph[at]).into_iter ()
  loop
    Some next = it.next () else break
    | state[*next] == 1 =
      from = (path.iter ().position (\i -> *i == *next)).unwrap_or 0
      end  = path.len ()
      return Some $ path[from..end].to_vec ()

    | state[*next] == 0 && walk (*next) graph state path is Some found =
      return Some found
  ~path.pop ()
  state[at] := 2
  None

pub where_edges : &[Stmt] -> Vec (Vec usize)
where_edges entries =
  named : Vec (usize, String) = (entries.iter ().enumerate ().filter_map (\pair ->
    | &pair.1.expr is Expr::Binding b =
      | b.pattern.binders ().as_slice () is [one] = Some (pair.0, one.clone ())
      | _                                         = None
    | _                               = None)).collect ()

  (entries.iter ().map (\entry ->
    | &entry.expr is Expr::Binding b =
      mut found = Vec::new ()
      mentions (&b.value) (&named) $ &mut found
      found.sort_unstable ()
      found.dedup ()
      found
    | _                              = Vec::new ())).collect ()
```

`mentions` collects the entries an expression names, descending through `operands`, the
direct subexpressions of each form.

```voltaic
pub(crate) mentions : &Expr -> &[(usize, String)] -> &mut Vec usize -> ()
mentions e named into =
  | e is Expr::Ident name && named.iter ().find (\pair -> pair.1 == name.text) is Some found = into.push found.0
  mut it = (operands e).into_iter ()
  loop
    Some child = it.next () else break
    mentions child named into
  ()

pub(crate) operands : &Expr -> Vec (&Expr)
operands e =
  | e is Expr::Call { callee, args, .. }                                                                                                                                              =
    mut out = [callee.as_ref ()] : Vec (&Expr)
    out.extend (args.iter ())
    out
  | e is Expr::Binary { lhs, rhs, .. }                                                                                                                                                = [lhs.as_ref (), rhs.as_ref ()] : Vec (&Expr)
  | e is Expr::Unary { operand, .. }                                                                                                                                                  = [operand.as_ref ()] : Vec (&Expr)
  | e is Expr::Paren { inner, .. } or Expr::Is { inner, .. } or Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. } or Expr::ModeAscribe { inner, .. } or Expr::Try { inner, .. } = [inner.as_ref ()] : Vec (&Expr)
  | e is Expr::Field { recv, .. }                                                                                                                                                     = [recv.as_ref ()] : Vec (&Expr)
  | e is Expr::Index { recv, index, .. }                                                                                                                                              = [recv.as_ref (), index.as_ref ()] : Vec (&Expr)
  | e is Expr::Lambda { body, .. }                                                                                                                                                    = [body.as_ref ()] : Vec (&Expr)
  | e is Expr::Tuple { items, .. } or Expr::List { items, .. }                                                                                                                        = items.iter ().collect ()
  | e is Expr::ArrayRepeat { value, count, .. }                                                                                                                                       = [value.as_ref (), count.as_ref ()] : Vec (&Expr)
  | e is Expr::BinaryBuild { fields, tail, .. }                                                                                                                                       =
    mut found : Vec (&Expr) = (fields.iter ().map (\f -> &f.value)).collect ()
    | tail is Some rest = found.push (rest.as_ref ())
    found
  | e is Expr::MacroCall { args, .. }                                                                                                                                                 = args.iter ().collect ()
  | e is Expr::StrInterp { parts, .. }                                                                                                                                                = (parts.iter ().filter_map (\p ->
    | p is StrInterpPart::Interp { expr, .. } = Some expr
    | p is StrInterpPart::Text _              = None)).collect ()
  | e is Expr::Record { fields, base, .. }                                                                                                                                            =
    mut found : Vec (&Expr) = (fields.iter ().filter_map (\f -> f.value.as_ref ())).collect ()
    | base is Some spread = found.push (spread.as_ref ())
    found
  | _                                                                                                                                                                                 = Vec::new ()
```
