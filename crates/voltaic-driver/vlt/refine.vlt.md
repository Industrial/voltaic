# Refinements, proved

A refinement is a predicate on a parameter, as in `n : u64 where n > 0`, and a call
must establish it. This module collects the refined functions and checked types of a
program, finds every use, and asks an SMT solver whether the facts known at the use
imply the predicate. A use the solver refutes or cannot decide is refused.
[doc 95, Refinements](<../../../docs/95 - 97 - Refinements.md>) is the design, and [doc 134, The Invisible Solver](<../../../docs/134 - The Invisible Solver.md>) covers how the solver is found and run.

A `Use` is one call of a refined name, with its arguments. `Refined` is what a name
demands: one goal per parameter, with the widths and kinds of the parameters for the
bit-vector reading.

```voltaic
@!voltaic::propagate

import voltaic_ast::Span
import voltaic_lattice::{Bits, Checked, Ensured, Inferred, LEN, Measure, Problem, RULE_ARITY, RULE_IMPURE, Session, Verdict, bits_fit, checked_types, checks_at_run_time, ensured_in, hypotheses_known, is_checked, is_constructor, kinds_at, measures, promise_of, query, query_bits, ranges_at, read_predicate, term_of}

import crate::assertion::Assertions
import crate::visit::rewrite_item

@derive Debug Clone PartialEq Eq
pub data Use
  pub name String
  pub span Span
  pub args (Option (Vec Expr))
  pub at   usize

@derive Debug Clone PartialEq Eq
pub data Refined
  pub name    String
  pub arity   usize
  pub goals   (Vec Predicate)
  pub written (Vec String)
  pub widths  (Vec (Option (u32, bool)))
  pub kinds   (Vec String)
```

Verdicts are remembered on disk, keyed by the query's text, so a second build asks
nothing. `Queries` counts how many were asked and how many remembered, and `cache_dir`
places the store. One solver `Session` is kept open across files.

```voltaic
pub const RULE_PARAMETER : &str = "a predicate may mention only the parameters of the function it refines"
pub const RULE_METHOD : &str = "a refinement may only refine a parameter of a top-level function"
pub const CACHE_VARIABLE : &str = "VOLTAIC_REFINE_CACHE"

static SESSION : Mutex (Option Session) = Mutex::new None

@derive Debug Clone Copy Default PartialEq Eq
pub data Queries
  pub asked      usize
  pub remembered usize

pub cache_dir : Option PathBuf
cache_dir =
  | std::env::var_os CACHE_VARIABLE is Some dir =
    return Some $ PathBuf::from dir

  | std::env::var_os "XDG_CACHE_HOME" is Some dir =
    return Some $ (PathBuf::from dir).join "voltaic/refine"
  (std::env::var_os "HOME").map (\home -> (PathBuf::from home).join ".cache/voltaic/refine")
```

The entry points differ in what they return. `refine` and `refine_in` return refusals;
`refine_planned` also returns the plan of runtime assertions for what was not proved.

```voltaic
pub refine : &Program -> &Solver -> &[Inferred] -> Vec Unresolved
refine program solver definitions = (refine_with program solver (cache_dir ()) $ Some definitions).0

pub refine_in : &Program -> &Solver -> Option PathBuf -> (Vec Unresolved, Queries)
refine_in program solver cache = refine_with program solver cache None

pub refine_planned : &Program -> &Solver -> &[Inferred] -> &[Ensured] -> (Vec Unresolved, Assertions)
refine_planned program solver definitions upstream =
  found = planned_with program solver (cache_dir ()) (Some definitions) upstream
  (found.0, found.2)
```

`pure_functions` lists the functions a predicate may call, which are those Lattice
found to have an empty effect row. `admits` tests a predicate against that list.

```voltaic
refine_with : &Program -> &Solver -> Option PathBuf -> Option (&[Inferred]) -> (Vec Unresolved, Queries)
refine_with program solver cache definitions =
  found = planned_with program solver cache definitions $ &[]
  (found.0, found.1)

known_ensures : &Program -> &[Ensured] -> Vec Ensured
known_ensures program upstream =
  mut found = ensured_in program
  local : Vec String = (program.items.iter ().filter_map (\item ->
    | item is Item::Fn f && f.owner.is_none () = Some $ f.name.text.clone ()
    | _                                        = None)).collect ()
  mut it = upstream.iter ()
  loop
    Some one = it.next () else break
    | !local.contains (&one.function) && !found.iter ().any (\e -> e.function == one.function) = found.push (one.clone ())
  found

pure_functions : &Program -> &[Inferred] -> Vec (String, usize)
pure_functions program definitions =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && f.owner.is_none () && definitions.iter ().any (\d -> d.name == f.name.text && d.owner.is_none () && d.row.is_empty ()) =
      arity = f.clauses.first ().map_or 0 (\c -> c.patterns.len ())
      found.push (f.name.text.clone (), arity)
    | item is Item::Data d                                                                                                                         =
      mut each = d.constructors.iter ()
      loop
        Some constructor = each.next () else break
        | &constructor.fields is ConstructorFields::Tuple fields = found.push (constructor.name.text.clone (), fields.len ())
    | _                                                                                                                                            = ()
  found

names_a_function : &Program -> bool
names_a_function program =
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && f.clauses.iter ().any (\c -> c.refinements.iter ().any (\r -> (read_predicate $ &r.predicate).is_ok_and (\p -> !p.functions ().is_empty ()))) =
      return true

    | item is Item::Fn f && f.leading.iter ().any (\t -> t.kind == voltaic_ast::TriviaKind::Attribute && t.text.trim () == "voltaic::measure") =
      return true
    | _                                                                                                                                        = ()
  false

pub(crate) admits : &[(String, usize)] -> &Predicate -> bool
admits pure predicate = predicate.functions ().iter ().all (\entry -> pure.contains entry)
```

`planned_with` is the whole procedure:

1. Collect what is promised: `ensures` clauses, measures, checked types and the
   refinements of each top-level function. A refinement on a member is refused.
2. Prove each promised exit through [`assertion`](assertion.vlt.md).
3. Walk every function to record the uses of refined names.
4. For each use, substitute the arguments into the goal and ask for a verdict with
   the hypotheses in scope at the use.

```voltaic
planned_with : &Program -> &Solver -> Option PathBuf -> Option (&[Inferred]) -> &[Ensured] -> (Vec Unresolved, Queries, Assertions)
planned_with program solver cache definitions upstream =
  ensured = known_ensures program upstream
  mut pure =
    | definitions is Some known = pure_functions program known
    | names_a_function program  = pure_functions program $ &(voltaic_lattice::walk program).definitions
    | _                         = Vec::new ()
  mut queries = Queries::default ()
  mut plan    = Assertions::default ()
  mut open    = Vec::new ()
  guarded     = guarded_functions program $ &mut open
  promised    = crate::assertion::promised program
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && promise_of f is Some (Err problem) = open.push $ refused $ &problem
  mut sizes : Vec Measure = Vec::new ()
  mut it = (measures program).into_iter ()
  loop
    Some pair = it.next () else break
    | pair.1 is Err problem                                                 =
      open.push $ refused $ &problem
      | !pure.iter ().any (\p -> p.0 == pair.0) = pure.push (pair.0.clone (), 1)
    | pair.1 is Ok measure && !pure.iter ().any (\p -> p.0 == measure.name) = open.push (outside (&measure.name) (&measure.name) RULE_IMPURE measure.span)
    | pair.1 is Ok measure                                                  = sizes.push measure
  mut table : BTreeMap String Refined = BTreeMap::new ()
  mut checks : Vec Checked            = Vec::new ()
  mut it = (checked_types program).into_iter ()
  loop
    Some found = it.next () else break
    | found is Err problem = open.push $ refused $ &problem
    | found is Ok vouched  =
      table.insert (vouched.constructor.clone ()) (constructed $ &vouched)
      checks.push vouched
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f           =
      | declared f (pure.as_slice ()) (&mut open) is Some refined = table.insert (f.name.text.clone ()) refined
      ()
    | item is Item::Instance block =
      mut it1 = block.members.iter ()
      loop
        Some member = it1.next () else break
        | member is ClassMember::Method f =
          mut it2 = f.clauses.iter ()
          loop
            Some clause = it2.next () else break
            mut it3 = clause.refinements.iter ()
            loop
              Some refinement = it3.next () else break
              open.push (outside (&f.name.text) (&refinement.name.text) RULE_METHOD refinement.span)
          | &f.sig.ensures is Some stated = open.push (outside (&f.name.text) (&stated.name.text) RULE_METHOD stated.span)
      ()
    | _                            = ()
  | table.is_empty () && promised.is_empty () =
    return (open, queries, plan)
  mut shared = SESSION.lock ().unwrap_or_else std::sync::PoisonError::into_inner
  | !shared.as_ref ().is_some_and (\s -> s.serves solver) =
    _ = shared.replace $ Session::open solver
  Some session = shared.as_mut () else return (open, queries, plan)
  mut fresh = 0
  mut it = promised.iter ()
  loop
    Some f = it.next () else break
    failed       = crate::assertion::prove_exits f (checks.as_slice (), ensured.as_slice ()) (pure.as_slice ()) session (&mut fresh) (cache.as_deref ()) (&mut queries)
    checked_here = guarded.contains (&f.name.text)
    mut it1 = failed.into_iter ()
    loop
      Some problem = it1.next () else break
      | checked_here && problem.code != Code::RefinementOutsideFragment = plan.exits.push (f.name.text.clone (), problem.span)
      | _                                                               = open.push problem
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    mut copy = item.clone ()
    found    = RefCell::new $ Vec::new ()
    rewrite_item (&mut copy) (Pass::Uses $ &found)
    uses = found.into_inner ()
    called : Vec Span = ((uses.iter ().filter (\u -> u.args.is_some ())).map (\u -> u.span)).collect ()
    mut it1 = uses.iter ()
    loop
      Some one = it1.next () else break
      Some refined = table.get (&one.name) else continue
      | one.args.is_none () && called.contains (&one.span) =
        continue
      fresh += 1
      mut held =
        | ~owner_at item one.at is Some f = hypotheses_known f one.at (checks.as_slice ()) (ensured.as_slice ())
        | _                               = Vec::new ()
      held.retain (\p -> admits (pure.as_slice ()) p)
      typing =
        | ~owner_at item one.at is Some f = kinds_at f one.at (checks.as_slice ())
        | _                               = Vec::new ()
      | ~owner_at item one.at is Some f = held.extend (ranges_at f one.at (checks.as_slice ()))
      known = Known {
        held,
        pure = pure.clone (),
        sizes = sizes.clone (),
        kinds = typing,
      }
      | checked one refined (&known) session fresh (cache.as_deref ()) (&mut queries) is Some problem =
        | !guarded.contains (&one.name)      = open.push problem
        | !plan.entries.contains (&one.name) = plan.entries.push (one.name.clone ())
  (open, queries, plan)
```

`guarded_functions` lists the functions whose contracts are checked when the program
runs and not proved.

```voltaic
guarded_functions : &Program -> &mut Vec Unresolved -> Vec String
guarded_functions program open =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Fn f = item else continue
    | !is_checked f =
      continue

    | checks_at_run_time f =
      found.push (f.name.text.clone ())
      continue
    open.push (Unresolved {
      name = f.name.text.clone (),
      shown = format! \-> "`@checked` lets a contract the solver cannot prove be checked at run time instead, and `{f.name.text}` states none: refine a parameter, `(n where n > 0)`, or its result, `: u64 where result <= n`, or remove the attribute",
      span = f.name.span,
      code = Code::RefinementCheckShape,
      related = Vec::new (),
    })
  found

owner_at : &Item -> usize -> Option (&FnDecl)
owner_at (Item::Fn f) _ = Some f
owner_at (Item::Instance block) at = ~member_at (block.members.as_slice ()) at
owner_at _ _ = None

member_at : &[ClassMember] -> usize -> Option (&FnDecl)
member_at members at =
  mut it = members.iter ()
  loop
    Some member = it.next () else break
    | member is ClassMember::Method f && f.span.0 <= at && at < f.span.1 =
      return Some f
    | _                                                                  = ()
  None
```

`remembered_verdict` answers a query from the store, or asks the session and stores
the answer.

```voltaic
pub(crate) remembered_verdict : &mut Session -> &str -> Option (&Path) -> &mut Queries -> Verdict
remembered_verdict session body cache queries =
  script = format! \-> "{(session.opening ())}{body}"
  key    = (blake3::hash $ script.as_bytes ()).to_string ()
  | cache is Some dir && (std::fs::read_to_string $ dir.join (&key)).ok () is Some text =
    | text == PROVED =
      queries.remembered += 1
      return Verdict::Proved

    | text == REFUTED =
      queries.remembered += 1
      return Verdict::Refuted
  queries.asked += 1
  verdict = session.ask body
  | cache is Some dir =
    word =
      | &verdict is Verdict::Proved  = Some PROVED
      | &verdict is Verdict::Refuted = Some REFUTED
      | _                            = None
    | word is Some text && (std::fs::create_dir_all dir).is_ok () =
      _ = std::fs::write (dir.join (&key)) text
  verdict

const PROVED : &str = "proved"
const REFUTED : &str = "refuted"
```

`record` is the hook that collects uses.

```voltaic
pub(crate) record : &mut Expr -> &RefCell (Vec Use) -> ()
record e found =
  | e is Expr::Call { callee, args, span, .. } =
    | callee.as_ref () is Expr::Ident name = found.borrow_mut ().push (Use {
      name = name.text.clone (),
      span = name.span,
      args = Some $ args.clone (),
      at = span.0,
    })
    ()
  | e is Expr::Ident name                      =
    found.borrow_mut ().push (Use {
      name = name.text.clone (),
      span = name.span,
      args = None,
      at = name.span.0,
    })
    ()
  | _                                          = ()
  ()
```

`declared` reads a function's refinements into a `Refined`, refusing a predicate that
mentions anything but the function's parameters and pure functions. `width_of` finds
the integer width a predicate should be read at.

```voltaic
declared : &FnDecl -> &[(String, usize)] -> &mut Vec Unresolved -> Option Refined
declared f pure open =
  mut goals   = Vec::new ()
  mut written = Vec::new ()
  mut widths  = Vec::new ()
  mut arity   = 0
  mut it = f.clauses.iter ()
  loop
    Some clause = it.next () else break
    arity := clause.patterns.len ()
    mut it1 = clause.refinements.iter ()
    loop
      Some refinement = it1.next () else break
      | (read_predicate $ &refinement.predicate) is Err refusal  = open.push (outside (&f.name.text) (&refusal.subterm) refusal.rule refusal.span)
      | (read_predicate $ &refinement.predicate) is Ok predicate =
        | unnamed pure (&predicate) is Some refusal =
          open.push (outside (&f.name.text) (&refusal.0) refusal.1 $ refinement.predicate.span ())
          continue

        | placed clause (&predicate) is Some goal && width_of f (&goal) is Err rule =
          open.push (outside (&f.name.text) (&predicate.to_string ()) rule $ refinement.predicate.span ())
          continue

        | placed clause (&predicate) is Some goal =
          written.push (predicate.to_string ())
          widths.push ((width_of f $ &goal).unwrap_or_default ())
          goals.push (goal.trusted ())
        | _                                       = open.push (outside (&f.name.text) (&predicate.to_string ()) RULE_PARAMETER refinement.span)
  | goals.is_empty () =
    return None
  Some (Refined {
    name = f.name.text.clone (),
    arity,
    goals,
    written,
    widths,
    kinds = (f.sig.params.iter ().map (\p -> p.ty.as_ref ().map_or_else String::new (\t -> t.text.trim ().to_string ()))).collect (),
  })

pub const RULE_WIDTH : &str = "a predicate with a bit operation compares parameters of one integer type, so that its width is known, and literals that fit it"

width_of : &FnDecl -> &Predicate -> Result (Option (u32, bool)) (&'static str)
width_of f goal =
  | !goal.is_bitwise () =
    return Ok None
  mut found : Option (u32, bool) = None
  mut it = goal.mentions ().into_iter ()
  loop
    Some mention = it.next () else break
    index = (mention.strip_prefix "__vlt_p").and_then (\rest -> (rest.parse () : Result usize std::num::ParseIntError).ok ())
    Some at = index else return Err RULE_WIDTH
    Some param = f.sig.params.get at else return Err RULE_WIDTH
    Some written = &param.ty else return Err RULE_WIDTH
    Some width = integer_width $ &written.text else return Err RULE_WIDTH
    | found.is_some_and (\w -> w != width) =
      return Err RULE_WIDTH
    found := Some width
  Some width = found else return Err RULE_WIDTH
  | !bits_fit goal (narrowest width.0) width.1 =
    return Err RULE_WIDTH
  Ok found

const POINTER : u32 = 0
const POINTER_WIDTHS : [u32; 3] = [16, 32, 64]

narrowest : u32 -> u32
narrowest width =
  | width == POINTER = 16
  | _                = width

integer_width : &str -> Option (u32, bool)
integer_width text =
  | text.trim () is "u8"    = Some (8, false)
  | text.trim () is "u16"   = Some (16, false)
  | text.trim () is "u32"   = Some (32, false)
  | text.trim () is "u64"   = Some (64, false)
  | text.trim () is "u128"  = Some (128, false)
  | text.trim () is "usize" = Some (POINTER, false)
  | text.trim () is "i8"    = Some (8, true)
  | text.trim () is "i16"   = Some (16, true)
  | text.trim () is "i32"   = Some (32, true)
  | text.trim () is "i64"   = Some (64, true)
  | text.trim () is "i128"  = Some (128, true)
  | text.trim () is "isize" = Some (POINTER, true)
  | _                       = None
```

`constructed` is the `Refined` of a checked type's constructor, and `refused` and
`outside` word the refusals.

```voltaic
constructed : &Checked -> Refined
constructed vouched = Refined {
  name = vouched.constructor.clone (),
  arity = 1,
  goals = vec! \-> vouched.demanded $ &placeholder 0,
  written = vec! \-> vouched.predicate.to_string (),
  widths = vec! \-> None,
  kinds = Vec::new (),
}

refused : &Problem -> Unresolved
refused problem =
  code =
    | problem.fragment = Code::RefinementOutsideFragment
    | _                = Code::RefinementCheckShape
  Unresolved {
    name = String::new (),
    shown = problem.message.clone (),
    span = problem.span,
    code,
    related = Vec::new (),
  }

outside : &str -> &str -> &str -> Span -> Unresolved
outside function subterm rule span = Unresolved {
  name = function.to_string (),
  shown = format! \-> "the refinement on `{function}` is outside the decidable fragment at `{subterm}`: {rule}",
  span,
  code = Code::RefinementOutsideFragment,
  related = Vec::new (),
}
```

How a goal is instantiated at a use. `placeholder` names the nth parameter, `reroot`
re-bases a path, and `argument` turns an argument expression into a solver term, or
into an opaque term when it is not one the solver reads.

```voltaic
pub(crate) placeholder : usize -> String
placeholder index = format! \-> "__vlt_p{index}"

root_of : &str -> &str
root_of mention =
  bare = (mention.strip_prefix LEN).unwrap_or mention
  (bare.split '.').next ().unwrap_or bare

pub(crate) reroot : &str -> &str -> String
reroot mention to =
  is_length = mention.starts_with LEN
  bare      = (mention.strip_prefix LEN).unwrap_or mention
  rest      = (bare.strip_prefix (root_of mention)).unwrap_or ""
  | is_length =
    return format! \-> "{LEN}{to}{rest}"
  format! \-> "{to}{rest}"

placed : &Clause -> &Predicate -> Option Predicate
placed clause predicate =
  mut map = BTreeMap::new ()
  mut it = predicate.mentions ().into_iter ()
  loop
    Some mention = it.next () else break
    root = root_of $ &mention
    | is_constructor root =
      continue
    mut found = None
    mut it1 = clause.patterns.iter ().enumerate ()
    loop
      Some pair = it1.next () else break
      | pair.1 is Pattern::Binding name && name.text == root =
        found := Some pair.0
    index = found?
    map.insert (mention.clone ()) (Term::variable $ &reroot (&mention) (&placeholder index))
  Some $ substituted predicate $ &map

pub(crate) unnamed : &[(String, usize)] -> &Predicate -> Option (String, &'static str)
unnamed pure predicate =
  mut it = predicate.functions ().into_iter ()
  loop
    Some entry = it.next () else break
    | pure.contains (&entry) =
      continue

    | pure.iter ().any (\known -> known.0 == entry.0) =
      return Some (entry.0, RULE_ARITY)
    return Some (entry.0, RULE_IMPURE)
  None

pub(crate) substituted : &Predicate -> &BTreeMap String Term -> Predicate
substituted predicate map = predicate.substituted map

path_of : &Expr -> Option String
path_of e =
  | e is Expr::Ident name                                                                   = Some $ name.text.clone ()
  | e is Expr::Paren { inner, .. }                                                          = ~path_of inner
  | e is Expr::Unary { op, operand, .. } && (*op == UnaryOp::Ref || *op == UnaryOp::RefMut) = ~path_of operand
  | e is Expr::Field { recv, name, .. }                                                     =
    root = path_of recv
    Some $ format! \-> "{root}.{name.text}"
  | _                                                                                       = None

length_of : &Expr -> Option i64
length_of e =
  | e is Expr::Paren { inner, .. }                              = ~length_of inner
  | e is Expr::Unary { op, operand, .. } && *op == UnaryOp::Ref = ~length_of operand
  | e is Expr::List { items, .. }                               = ~(i64::try_from $ items.len ()).ok ()
  | _                                                           = None

unreferenced : &Expr -> &Expr
unreferenced e =
  | e is Expr::Unary { op, operand, .. } && *op == UnaryOp::Ref = unreferenced operand
  | e is Expr::Paren { inner, .. }                              = unreferenced inner
  | _                                                           = e

pub(crate) argument : &str -> &Expr -> usize -> usize -> &[(String, usize)] -> Term
argument mention arg index fresh pure =
  | path_of arg is Some path =
    return Term::variable $ &reroot mention (&path)
  is_length = mention.starts_with LEN
  | is_length && length_of arg is Some n =
    return Term::literal n

  | !is_length && mention == placeholder index && term_of (unreferenced arg) is Ok term && term.functions ().iter ().all (\entry -> pure.contains entry) =
    return term
  Term::variable $ &reroot mention (&format! \-> "__vlt_c{fresh}_{index}")
```

`checked` decides one use, goal by goal. It substitutes the arguments for the
parameters and asks for a verdict: as bit-vectors when the parameter has a width, so
wrapping arithmetic is judged as it behaves, and over integers otherwise. A refuted
goal is a refusal that says what is not ruled out, from `refuted_why`. A goal the
solver did not answer is also a refusal, since an unchecked refinement is never a
pass.

```voltaic
data Known
  held  (Vec Predicate)
  pure  (Vec (String, usize))
  sizes (Vec Measure)
  kinds (Vec (String, String))

  instantiated : &Self -> &Predicate -> Vec Predicate
  instantiated wanted =
    mut among = held.clone ()
    among.push (wanted.clone ())
    mut out = held.clone ()
    mut each = sizes.iter ()
    loop
      Some measure = each.next () else break
      out.extend (measure.instances $ among.as_slice ())
    out

checked : &Use -> &Refined -> &Known -> &mut Session -> usize -> Option (&Path) -> &mut Queries -> Option Unresolved
checked one refined known session fresh cache queries =
  pure = known.pure.as_slice ()
  Some args = &one.args else return Some $ unchecked one refined
  | args.len () < refined.arity =
    return Some $ unchecked one refined
  mut it = refined.goals.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    goal    = pair.1
    mut map = BTreeMap::new ()
    mut it1 = goal.mentions ().into_iter ()
    loop
      Some mention = it1.next () else break
      index = ((root_of $ &mention).trim_start_matches "__vlt_p").parse () : Result usize std::num::ParseIntError
      Ok at = index else continue
      Some arg = args.get at else continue
      kind = (refined.kinds.get at).map_or "" (\k -> k.as_str ())
      map.insert (mention.clone ()) ((argument (&mention) arg at fresh pure).typed (known.kinds.as_slice ()) kind)
    wanted  = substituted goal $ &map
    written = &refined.written[pair.0]
    verdict =
      | refined.widths.get pair.0 is Some (Some width) = bits_verdict (&known.held) (&wanted) (*width) (&session.solver) cache queries
      | _                                              =
        all = known.instantiated $ &wanted
        remembered_verdict session (&query (all.as_slice ()) (&wanted)) cache queries
    | verdict is Verdict::Proved                                       = ()
    | verdict is Verdict::Refuted                                      =
      among = known.instantiated $ &wanted
      why   = refuted_why (among.as_slice ()) (&wanted) session cache queries
      return Some (Unresolved {
        name = refined.name.clone (),
        shown = format! \-> "this call does not establish `{written}`, which `{refined.name}` requires: {why}",
        span = one.span,
        code = Code::RefinementUnproved,
        related = Vec::new (),
      })
    | verdict is Verdict::Unanswered reason or Verdict::Missing reason =
      return Some (Unresolved {
        name = refined.name.clone (),
        shown = format! \-> "the refinement `{written}` of `{refined.name}` could not be checked at this call, and an unchecked refinement is never a pass: {reason}",
        span = one.span,
        code = Code::RefinementUnanswered,
        related = Vec::new (),
      })
  None

pub(crate) refuted_why : &[Predicate] -> &Predicate -> &mut Session -> Option (&Path) -> &mut Queries -> String
refuted_why held wanted session cache queries =
  plain    = format! \-> "what is known here does not rule out `{(wanted.negated ())}`"
  mut fits = wanted.fits ()
  mut it = held.iter ()
  loop
    Some p = it.next () else break
    mut it1 = p.fits ().into_iter ()
    loop
      Some fit = it1.next () else break
      | !fits.contains (&fit) = fits.push fit
  | fits.is_empty () || wanted.is_bitwise () =
    return plain
  bare : Vec Predicate = (held.iter ().map (\p -> p.trusted ())).collect ()
  | remembered_verdict session (&query (bare.as_slice ()) (&wanted.trusted ())) cache queries is Verdict::Proved =
    shown = (fits.iter ().map (\f -> f.described ())).collect () : Vec String
    return format! \-> "it would follow if this arithmetic could not overflow, and nothing known here rules that out: {(.join ", " (.as_slice shown))}"
  plain

static BITS : Mutex (Option Session) = Mutex::new None
```

The bit-vector reading of a goal.

```voltaic
bits_verdict : &[Predicate] -> &Predicate -> (u32, bool) -> &Solver -> Option (&Path) -> &mut Queries -> Verdict
bits_verdict held wanted width solver cache queries =
  | width.0 != POINTER =
    return bits_at held wanted width solver cache queries
  mut last = Verdict::Proved
  mut it = POINTER_WIDTHS.iter ()
  loop
    Some bits = it.next () else break
    verdict = bits_at held wanted (*bits, width.1) solver cache queries
    | verdict is Verdict::Refuted =
      return verdict
    | verdict is Verdict::Proved  = ()
    | _                           = last := verdict
  last

bits_at : &[Predicate] -> &Predicate -> (u32, bool) -> &Solver -> Option (&Path) -> &mut Queries -> Verdict
bits_at held wanted width solver cache queries =
  words    = wanted.mentions ()
  mut kept = Vec::new ()
  mut it = held.iter ()
  loop
    Some p = it.next () else break
    | p.mentions ().iter ().any (\m -> !words.contains m) =
      continue

    | as_bits p is Some q && bits_fit (&q) width.0 width.1 = kept.push q
  body       = query_bits (kept.as_slice ()) wanted width.0 width.1
  mut shared = BITS.lock ().unwrap_or_else std::sync::PoisonError::into_inner
  | !shared.as_ref ().is_some_and (\s -> s.serves solver) =
    _ = shared.replace $ Session::open_bits solver
  Some session = shared.as_mut () else return Verdict::Missing $ "the bit-vector session could not be opened".to_string ()
  remembered_verdict session (&body) cache queries

as_bits : &Predicate -> Option Predicate
as_bits p =
  | p.is_bitwise () && !p.is_arithmetic () =
    return Some $ p.clone ()

  | p is Predicate::Compare { left, op, right } && atom left && atom right =
    return Some (Predicate::Bitwise {
      left = Bits::of_term left,
      op = *op,
      right = Bits::of_term right,
    })
  None

atom : &Term -> bool
atom term = term.applied.is_empty () && (term.weights.is_empty () || term.constant == 0 && term.weights.len () == 1 && term.weights.values ().all (\w -> *w == 1))

unchecked : &Use -> &Refined -> Unresolved
unchecked one refined = Unresolved {
  name = refined.name.clone (),
  shown = format! \-> "`{refined.name}` refines a parameter, so it must be called directly with all {refined.arity} of its arguments: used any other way its refinement could not be checked",
  span = one.span,
  code = Code::RefinementUnproved,
  related = Vec::new (),
}
```
