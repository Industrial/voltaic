# Postconditions

A `where result …` on a function's signature is a postcondition: a predicate about the
result, and about the parameters, that every caller may assume after the call. This
module reads a function's postcondition, refuses one outside the decidable fragment, and
turns it into a hypothesis at each call site, for calls in the same file and for calls
to a dependency that published it in its sidecar. The design, with `@checked`, is
[doc 95 §10.14](<../../../docs/95 - 97 - Refinements.md#1014-design-by-contract-postconditions-and-checked-155>).

```voltaic
import voltaic_ast.Span

import crate.contract.Problem
import crate.fragment.{read, term_of}
import crate.predicate.{Comparison, LEN, integer_kind}
import crate.sidecar.{Judgement, Sidecar}
```

`RESULT` is the name a postcondition gives the function's result.

```voltaic
pub RESULT : &str = "result"
```

A `Promise` is a function's postcondition as read, with its span and whether it is
checked at run time.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Promise
  pub function  String
  pub predicate Predicate
  pub span      Span
  pub checked   bool
```

A `Stated` is one conjunct of a precondition or postcondition, in text, which the
sidecar publishes.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Stated
  pub function  String
  pub ensures   bool
  pub predicate String
```

An `Ensured` is a postcondition ready to apply at a call: the function, its arity, the
parameters it names with their positions, and the predicate. `at_call` substitutes a
call's binder for `result` and the call's arguments for the parameters. It answers
nothing when the arity differs, an argument has no linear model, an argument mentions
the binder itself, or the predicate names something the call does not supply.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Ensured
  pub function  String
  pub arity     usize
  pub names     (Vec (String, usize))
  pub predicate Predicate

  pub at_call : &Self -> &str -> &[Expr] -> Option Predicate
  at_call binder args = 'done
    | args.len! != arity = None
    | _                       =
      mut map = BTreeMap.new!
      _       = map.insert RESULT.to_string! (Term.variable binder)
      _       = map.insert (format "{LEN}{RESULT}") (Term.length_of binder)
      each = names.iter!
      loop
        Some pair = each.next! else break
        arg  = args.get pair.1
        term = modelled arg
        | term.mentions!.iter!.any (m -> mention_root m == binder) =
          break 'done None
        | named (&term) is Some name and not name.starts_with LEN  =
          _ = map.insert (format "{LEN}{pair.0}") (Term.length_of $ &name)
        _ = map.insert pair.0.clone! term
      | not predicate.mentions!.iter!.all (m -> map.contains_key m) = None
      | _                                                                = Some $ predicate.substituted $ &map
```

`ensured_of` builds the `Ensured` of a free function with a well-formed postcondition.
A checked postcondition carries the integer kinds of the parameters and the result,
from `promise_kinds`, so it is held to their ranges; an unchecked one is trusted as it
stands.

```voltaic
pub ensured_of : &FnDecl -> Option Ensured
ensured_of f =
  | f.owner.is_some! = None
  | _                =
    | promise_of f is Some (Ok promise) =
      names : Vec (String, usize) = Vec.new!
      it = promise.predicate.mentions!.into_iter!
      loop
        Some mention = it.next! else break
        root = mention_root $ &mention
        | root == RESULT or names.iter!.any (n -> n.0 == root) = ()
        | _                                                    =
          at = (~parameter_at f $ &root)?
          names.push (root, at)
      predicate =
        | promise.checked = promise.predicate.typed $ (promise_kinds f).as_slice!
        | _               = promise.predicate.trusted!
      Some (Ensured
        function: f.name.text.clone!
        arity: f.clauses.first!.map_or 0 (c -> c.patterns.len!)
        names: names
        predicate: predicate)
    | _                                 = None

promise_kinds : &FnDecl -> Vec (String, String)
promise_kinds f =
  found = f.clauses.first!.map_or_else Vec.new (c -> crate.hypothesis.kinds f c)
  | &f.sig.ret is Some ret and integer_kind (&ret.text) = found.push (RESULT.to_string!, ret.text.trim!.to_string!)
  found
```

`plain` says whether a predicate is one comparison between constants and single names,
which is all a published postcondition is trusted to be.

```voltaic
plain : &Predicate -> bool
plain p =
  | p is Predicate.Compare { left, right, .. } = (left.is_constant! or (named left).is_some!) and (right.is_constant! or (named right).is_some!)
  | _                                          = false
```

`ensured_in` collects the `Ensured` of every function in a program.
`ensured_published` rebuilds them from a dependency's sidecar: the plain conjuncts of
each function's published postconditions, with the parameter positions read from the
published judgement's modes.

```voltaic
pub ensured_in : &Program -> Vec Ensured
ensured_in program =
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and ensured_of f is Some one = found.push one
  found

pub ensured_published : &Sidecar -> Vec Ensured
ensured_published sidecar =
  found : Vec Ensured = Vec.new!
  it = sidecar.published.iter!
  loop
    Some row = it.next! else break
    params : Vec String   = ((Judgement.read $ &row.judgement).modes.iter!.map (m -> m.0.clone!)).collect!
    parts : Vec Predicate = (((sidecar.contracts.iter!.filter (c -> c.ensures and c.function == row.name)).filter_map (c -> read_linear $ &c.predicate)).filter plain).collect!
    | parts.is_empty! or found.iter!.any (e -> e.function == row.name) = ()
    | _                                                                =
      predicate = Predicate.All parts
      mut names : Vec (String, usize) = Vec.new!
      mut known = true
      it1 = predicate.mentions!.into_iter!
      loop
        Some mention = it1.next! else break
        root = mention_root $ &mention
        | root == RESULT or names.iter!.any (n -> n.0 == root) = ()
        | params.iter!.position (p -> *p == root) is Some at   = names.push (root, at)
        | _                                                    =
          known = false
      | known = found.push (Ensured function: row.name.clone! arity: params.len! names: names predicate: predicate)
  found
```

`read_linear` parses the published text of a conjunct back into a comparison of two
linear terms: one comparison operator, and on each side a sum of integer literals,
names, `len name` and `k*name`. `comparison_of`, `linear_term` and `linear_part` are
its pieces, and `plain_name` accepts a name, with dots for field paths.

```voltaic
pub read_linear : &str -> Option Predicate
read_linear text =
  words : Vec (&str) = text.split_whitespace!.collect!
  at = None
  op = Comparison.Same
  'done
    it = words.iter!.enumerate!
    loop
      Some pair = it.next! else break
      | comparison_of pair.1 is Some found =
        | at.is_some! =
          break 'done None
        at = Some pair.0
        op = found
    split = at?
    left  = linear_term $ &words[0..split]
    right = linear_term $ &words[split + 1..words.len!]
    Some $ Predicate.compare left op right

comparison_of : &str -> Option Comparison
comparison_of "<"  = Some Comparison.Below
comparison_of "<=" = Some Comparison.AtMost
comparison_of "==" = Some Comparison.Same
comparison_of "!=" = Some Comparison.Different
comparison_of ">=" = Some Comparison.AtLeast
comparison_of ">"  = Some Comparison.Above
comparison_of _    = None

linear_term : &[&str] -> Option Term
linear_term words =
  | words.is_empty! = None
  | _               =
    total             = Term.literal 0
    part : Vec (&str) = Vec.new!
    it = words.iter!.chain (std.iter.once $ &"+")
    loop
      Some word = it.next! else break
      | *word != "+" =
        part.push (*word)
        ()
      | _            =
        one   = linear_part $ part.as_slice!
        total = total.plus (&one)
        part.clear!
    Some total

linear_part : &[&str] -> Option Term
linear_part words =
  | words.len! == 2 and words[0] == "len" and plain_name words[1] = Some $ Term.length_of words[1]
  | words.len! != 1                                               = None
  | _                                                             =
    word   = words[0]
    parsed = word.parse! : Result i64 std.num.ParseIntError
    | parsed is Ok value                 = Some $ Term.literal value
    | word.split_once '*' is Some halves =
      scale = halves.0.parse! : Result i64 std.num.ParseIntError
      | scale is Ok weight =
        | not plain_name halves.1 = None
        | _                       = Some $ (Term.variable halves.1).scaled weight
      | _                  = None
    | plain_name word                    = Some $ Term.variable word
    | _                                  = None

plain_name : &str -> bool
plain_name word = word.chars!.next!.is_some_and (c -> c.is_alphabetic! or c == '_') and word.chars!.all (c -> c.is_alphanumeric! or c == '_' or c == '.')
```

`named` answers the name a term is when it is exactly one name with weight one.
`modelled` models a call argument as a term, through parentheses and a borrow, when it
is a constant or a single name.

```voltaic
named : &Term -> Option String
named term =
  | term.constant != 0 or not term.applied.is_empty! or term.weights.len! != 1 = None
  | _                                                                          =
    pair = term.weights.iter!.next!
    | *pair.1 != 1 = None
    | _            = Some $ pair.0.clone!

modelled : &Expr -> Option Term
modelled e = 'done
  | e is Expr.Paren { inner, .. }                              =
    break 'done ~modelled inner
  | e is Expr.Unary { op, operand, .. } and *op == UnaryOp.Ref =
    break 'done ~modelled operand
  | _                                                          = ()
  | term_of e is Ok term =
    | term.applied.is_empty! and (term.weights.is_empty! or (named $ &term).is_some!) = Some term
    | _                                                                               = None
  | _                    = None
```

`promise_of` reads a function's `where result`. It refuses a predicate outside the
fragment, one that mentions anything other than `result` and the parameters, and one
that names a `mut` or `&mut` parameter, which the function may change.

```voltaic
pub promise_of : &FnDecl -> Option (Result Promise Problem)
promise_of f = 'done
  | &f.sig.ensures is Some stated =
    name = &f.name.text
    | read (&stated.predicate) is Err refusal = Some $ Err $ refused (format "the `where result` on `{name}` is outside the decidable fragment at `{refusal.subterm}`: {refusal.rule}") refusal.span
    | _                                       =
      predicate = (read $ &stated.predicate).unwrap_or_else (_ -> Predicate.always!)
      it = predicate.mentions!.into_iter!
      loop
        Some mention = it.next! else break
        root = mention_root $ &mention
        | root == RESULT = ()
        | _              =
          Some at = ~parameter_at f $ &root else break 'done Some $ Err $ refused (format "the `where result` on `{name}` is outside the decidable fragment at `{mention}`: a postcondition may mention only `result` and the parameters of the function it states") stated.span
          | mutable_at f at =
            break 'done Some $ Err $ refused (format "the `where result` on `{name}` names `{root}`, which the function may change: a postcondition has no pre-state, so it may not name a `mut` or `&mut` parameter") stated.span
      Some $ Ok (Promise function: name.clone! predicate: predicate span: stated.span checked: (is_checked f))
  | _                             = None
```

`is_checked` says whether a function carries `@checked`, and `checks_at_run_time`
whether it then has a contract to check. `mention_root` strips a length prefix and a
field path from a mention to the name it starts with, and `parameter_at` answers the
position of the parameter a clause binds to that name. `mutable_at` reads whether that
parameter's written type is mutable, and `refused` builds the fragment problem.

```voltaic
pub is_checked : &FnDecl -> bool
is_checked f = f.leading.iter!.any (t -> t.is_checked_contract!)

pub checks_at_run_time : &FnDecl -> bool
checks_at_run_time f = is_checked f and (f.sig.ensures.is_some! or f.clauses.iter!.any (c -> not c.refinements.is_empty!))

pub mention_root : &str -> String
mention_root mention =
  bare = (mention.strip_prefix LEN).unwrap_or mention
  ((bare.split '.').next!.unwrap_or bare).to_string!

pub parameter_at : &FnDecl -> &str -> Option usize
parameter_at f name = 'done
  it = f.clauses.iter!
  loop
    Some clause = it.next! else break
    it1 = clause.patterns.iter!.enumerate!
    loop
      Some pair = it1.next! else break
      | pair.1 is Pattern.Binding bound and bound.text == name =
        break 'done Some pair.0
  None

mutable_at : &FnDecl -> usize -> bool
mutable_at f at =
  | (f.sig.params.get at).and_then (p -> p.ty.as_ref!) is Some written =
    text = written.text.trim!
    text.starts_with "&mut" or text.starts_with "mut "
  | _                                                                  = false

refused : String -> Span -> Problem
refused message span = Problem message: message span: span fragment: true
```

`stated_contracts` lists every conjunct of every precondition and postcondition in a
program, except on opaque functions, without repeats; `stated` and `conjuncts` split a
predicate into its conjuncts.

```voltaic
pub stated_contracts : &Program -> Vec Stated
stated_contracts program =
  mut found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f =
      | f.leading.iter!.any (t -> t.is_opaque!) = ()
      | _                                       =
        it1 = f.clauses.iter!
        loop
          Some clause = it1.next! else break
          it2 = clause.refinements.iter!
          loop
            Some refinement = it2.next! else break
            | (read $ &refinement.predicate) is Ok predicate = stated f false (&predicate) $ found
        | promise_of f is Some (Ok promise) = stated f true (&promise.predicate) $ found
  found

stated : &FnDecl -> bool -> &Predicate -> &mut Vec Stated -> ()
stated f ensures predicate found =
  it = (conjuncts predicate).into_iter!
  loop
    Some part = it.next! else break
    row = Stated function: f.name.text.clone! ensures: ensures predicate: part
    | not found.contains (&row) = found.push row

conjuncts : &Predicate -> Vec String
conjuncts predicate =
  | predicate is Predicate.All parts =
    found = Vec.new!
    it = parts.iter!
    loop
      Some part = it.next! else break
      found.extend (conjuncts part)
    found
  | _                                = vec predicate.to_string!
```
