# Holes

A name that starts with `?` is a hole: a place the author has not filled in. The
language server offers what fits one, and a build refuses it. `refusals` finds every
mention of such a name and reports it with the type Lattice solved for that place, or
says that none was solved. `solved` looks the type up by the mention's span.
[doc 126, Hole Filling](<../../../docs/126 - 128 - Hole Filling.md>) is the design.

```voltaic
@!voltaic::propagate

import voltaic_ast.Span
import voltaic_lattice.{Outcome, Site, Store}

pub MARK : &str = "?"

pub refusals : &mut Program -> &Store -> &Outcome -> Vec Unresolved
refusals program store outcome =
  named = RefCell.new $ Vec.new!
  copy  = program.clone!
  crate.visit.rewrite_program (&mut copy) (Pass.Mentions $ &named)
  found           = Vec.new!
  seen : Vec Span = Vec.new!
  mut each = named.into_inner!.into_iter ()
  loop
    Some mention = each.next () else break
    | not mention.0.starts_with MARK or seen.contains (&mention.1) = ()
    | _                                                            =
      seen.push mention.1
      shown = (solved store outcome mention.1).unwrap_or "a type Lattice did not solve".to_string!
      found.push (Unresolved
        name: mention.0.clone!
        shown: format "`{mention.0}` is a hole of type `{shown}`: the language server offers what fits it, and a build refuses it"
        span: mention.1
        code: Code.HoleUnfilled
        related: Vec.new!)
  found

solved : &Store -> &Outcome -> Span -> Option String
solved store outcome at =
  local = store.locals!.iter!.find (l -> l.site == Site.Reference and l.span == at)
  shown = outcome.resolved (&local.ty)
  Some $ shown.to_string!
```
