# Callees whose effects cannot be read

In a module that propagates errors by default, a call gets its `?` from the callee's
published row. A callee that no sidecar publishes cannot be read, and propagation
silently does nothing for it. `unread_listing` reports those calls, one line each with
the file and line, so the gap is visible.

`unread_names` lists the imported functions that neither a sidecar nor a sibling
source describes, and `unread_site` is the hook that records each call of one.

```voltaic
import std.path.{Path, PathBuf}

import voltaic_ast.Span

import crate.visit.{Pass, rewrite_program}

pub unread_listing : &Program -> &Path -> &str -> Vec String
unread_listing program from source =
  | not crate.discharge.opted_in program = Vec.new!
  | _                                    =
    names = unread_names program from
    | names.is_empty! = Vec.new!
    | _               =
      plan = UnreadPlan
        names: names
        found: RefCell.new $ Vec.new!
      copy = program.clone!
      rewrite_program (&mut copy) $ Pass.Unread $ &plan
      mut calls = plan.found.into_inner!
      calls.sort_by_key (c -> c.1)
      shown = from.display!.to_string!
      (calls.iter!.map (c -> format "{shown}:{(line_of source c.1.0)}: the callee row of `{c.0}` cannot be read (no `.vlt.sig` publishes it), so propagation does not see whether it can fail")).collect!

pub(crate) unread_site : &Expr -> &UnreadPlan -> ()
unread_site e plan = 'done
  Expr::Call {
    callee,
    ..
  } = e else break 'done ()
  | callee.as_ref! is Expr.Ident id =
    | plan.names.contains (&id.text) = plan.found.borrow_mut!.push (id.text.clone!, id.span)
    ()
  | _                               = ()

unread_names : &Program -> &Path -> Vec String
unread_names program from =
  found : Vec String = Vec.new!
  root = crate.resolve.workspace_above from
  unpublished = crate.resolve.unpublished_fns from
  it = (crate.dependency.imported_paths program).iter!
  loop
    Some pair = it.next! else break
    head = (pair.0.split "::").next!.unwrap_or ""
    last = (pair.0.rsplit "::").next!.unwrap_or ""
    | not last.chars!.next!.is_some_and char.is_lowercase = ()
    | _                                                   =
      mut paths : Vec PathBuf = Vec.new!
      mut located             = true
      | head == "crate"                                                                                                                    =
        | crate.resolve.vlt_above from is Some dir = crate.resolve.gather (&dir) $ &mut paths
      | crate.resolve.crate_of (&pair.0) is Some named and (root.is_some! or (crate.packages.crate_vlt_dir from $ named.as_str!).is_some!) =
        paths = crate.packages.crate_interfaces from $ named.as_str!
      | _                                                                                                                                  =
        located = false
      mut readable = unpublished.iter!.any (u -> u.0 == last)
      | located =
        each = paths.iter!
        loop
          Some path = each.next! else break
          | std.fs.read_to_string path is Ok text =
            published = voltaic_lattice.read_sidecar $ &text
            | (published.find last).is_some! or published.lazies.iter!.any (n -> n == last) =
              readable = true
        | not readable = found.push $ pair.1.clone!
  found

line_of : &str -> usize -> usize
line_of source at = 1 + ((source.bytes!.take at).filter (b -> *b == b'\n')).count!

@derive Debug PartialEq Eq
pub data UnreadPlan
  pub names (Vec String)
  pub found (RefCell (Vec (String, Span)))
```
