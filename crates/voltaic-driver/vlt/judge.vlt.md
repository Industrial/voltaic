# Lattice's judgement as a warning

When Lattice's constraints contradict each other, rustc will very likely reject the
program too, and Lattice can say why in the program's own terms. `judge` reports each
contradiction as a warning; [`check`](check.vlt.md) keeps it only if rustc then fails.
[doc 99, Diagnostics Without Signatures](<../../../docs/99 - 101 - Diagnostics Without Signatures.md>) is the design.

`judge` walks and solves the program and builds one diagnostic per contradiction: a
message from `stated`, the span from `reported`, both sides of the conflict as related
spans, the enclosing definition's inferred signature as a note, and `advice` as help.

```voltaic
import voltaic_ast::Span

pub judge : &Path -> &str -> &Program -> Vec Diagnostic
judge path source program =
  shown   = path.display ().to_string ()
  found   = voltaic_lattice::walk program
  outcome = voltaic_lattice::solve_with (&found.store) (&found.known)

  mut diagnostics = Vec::new ()
  mut it = (outcome.contradictions (&found.store)).into_iter ()
  loop
    Some failure = it.next () else break
    | found.store.at failure.at is Some held =
      owner = enclosing (found.definitions.as_slice ()) held.provenance.span
      diagnostics.push (Diagnostic {
        code = DiagnosticCode::from Code::LatticeConflict,
        severity = Severity::Warning,
        message = stated owner (&held.obligation) (&failure.mismatch) (&outcome) source held.provenance.span,
        span = reported owner (&held.obligation) held.provenance.span,
        related = sides (&found.store) failure.at (&held.obligation) (&outcome) held.provenance.span,
        notes = inferred_signature owner $ &outcome,
        help = Some $ advice owner (&held.obligation) (&held.provenance) $ &outcome,
        path = shown.clone (),
        source = source.to_string (),
      })
  diagnostics
```

`enclosing` finds the innermost definition around a span. `boundary` and `reported`
choose the span to report at, and `called_name` reads the name being called there.

```voltaic
enclosing : &[Inferred] -> Span -> Option (&Inferred)
enclosing definitions at =
  mut best : Option (&Inferred) = None
  mut it = definitions.iter ()
  loop
    Some definition = it.next () else break
    | definition.span.0 <= at.0 && at.1 <= definition.span.1 =
      | best is Some held =
        | definition.span.1 - definition.span.0 < held.span.1 - held.span.0 =
          best := Some definition
      | _                 =
        best := Some definition
  best

boundary : Option (&Inferred) -> Span -> Span
boundary owner at =
  | owner is Some definition =
    return definition.span
  at

reported : Option (&Inferred) -> &Obligation -> Span -> Span
reported owner obligation at =
  | obligation is Obligation::Callable { .. } =
    return at
  boundary owner at

called_name : &str -> Span -> String
called_name source at =
  end           = at.1.min (source.len ())
  head : String = (source[at.0..end].chars ().take_while (\c -> c.is_alphanumeric () || *c == '_' || *c == '.' || *c == ':')).collect ()
  | head.is_empty () =
    return "the callee".to_string ()
  format! \-> "`{head}`"
```

`stated` words the message, and `sides` and `opposing` find the constraint the failed
one disagrees with, by a shared variable.

```voltaic
stated : Option (&Inferred) -> &Obligation -> &voltaic_lattice::Mismatch -> &voltaic_lattice::Outcome -> &str -> Span -> String
stated owner obligation mismatch outcome source at =
  named =
    | owner is Some definition = format! \-> "`{definition.name}` "
    | _                        = String::new ()
  | obligation is Obligation::Unify { left, right, .. }           = format! \-> "{named}cannot be both {(.resolved left outcome)} and {(.resolved right outcome)}"
  | obligation is Obligation::Arithmetic { lhs, rhs, result, .. } =
    first  = format! \-> "{(.resolved lhs outcome)}"
    second = format! \-> "{(.resolved rhs outcome)}"
    | first == second = format! \-> "{named}cannot be both {(.resolved result outcome)} and {first}"
    | _               = format! \-> "{named}cannot be both {first} and {second}"
  | obligation is Obligation::Callable { args, .. }               = format! \-> "{named}calls {(called_name source at)} with {(.len args)} argument(s), which needs {(.resolved (&mismatch.left) outcome)} and {(.resolved (&mismatch.right) outcome)} to be one type"
  | _                                                             = format! \-> "{named}{(voltaic_lattice::contradicted obligation mismatch)}"

sides : &voltaic_lattice::Store -> usize -> &Obligation -> &voltaic_lattice::Outcome -> Span -> Vec (Span, String)
sides store at_index obligation outcome at =
  mut found = Vec::new ()
  | obligation is Obligation::Unify { left, right, .. } =
    found.push (at, format! \-> "required {(.resolved right outcome)} here")
    | opposing store at_index is Some other = found.push (other.0, format! \-> "inferred {(.resolved left outcome)} here, {other.1}")
  found

opposing : &voltaic_lattice::Store -> usize -> Option (Span, String)
opposing store at_index =
  failing = (store.at at_index)?
  wanted  = failing.holes ()
  mut it = store.all ().iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | pair.0 == at_index =
      continue

    | pair.1.provenance.span != failing.provenance.span && shares (&wanted) pair.1 =
      return Some (pair.1.provenance.span, pair.1.provenance.reason.phrasing ().to_string ())
  None

shares : &[voltaic_lattice::Variable] -> &voltaic_lattice::Constraint -> bool
shares wanted candidate =
  mut it = candidate.holes ().into_iter ()
  loop
    Some hole = it.next () else break
    | wanted.contains (&hole) =
      return true
  false
```

`signature` prints a definition's inferred type, and `advice` words the help.

```voltaic
signature : &Inferred -> &voltaic_lattice::Outcome -> String
signature definition outcome =
  resolved = definition.judged outcome
  | definition.row.is_empty () =
    return resolved.to_string ()
  format! \-> "{resolved} ! {definition.row}"

inferred_signature : Option (&Inferred) -> &voltaic_lattice::Outcome -> Vec String
inferred_signature owner outcome =
  mut found = Vec::new ()
  | owner is Some definition = found.push (format! \-> "`{definition.name}`'s inferred signature is `{(signature definition outcome)}`")
  found

advice : Option (&Inferred) -> &Obligation -> &voltaic_lattice::Provenance -> &voltaic_lattice::Outcome -> String
advice owner obligation provenance outcome =
  reason = provenance.reason.phrasing ()
  why =
    | owner is Some definition = format! \-> "Run `voltaic sig --why {definition.name}` for the constraint chain."
    | _                        = "Run `voltaic sig --why` for the constraint chain.".to_string ()
  | provenance.reason == Reason::Ascribed && obligation is Obligation::Unify { left, right, .. } =
    return format! \-> "{reason}. Either change `{(.resolved right outcome)}` in the ascription to `{(.resolved left outcome)}`, or change the expression it pins to a value of type `{(.resolved right outcome)}`. {why}"
  format! \-> "{reason}. {why}"
```

`judgements` returns every definition's name with its inferred signature.

```voltaic
pub judgements : &Program -> Vec (String, String)
judgements program =
  found     = voltaic_lattice::walk program
  outcome   = voltaic_lattice::solve_with (&found.store) (&found.known)
  mut shown = Vec::new ()
  mut it = found.definitions.iter ()
  loop
    Some definition = it.next () else break
    shown.push (definition.name.clone (), signature definition $ &outcome)
  shown

test "a program with no contradiction gets no judgement diagnostic"
  source  = "twice : u64 -> u64\ntwice n = n + n\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  assert! \-> (judge (Path::new "probe.vlt") source $ &program).is_empty ()

test "a body contradicting its signature is reported as a warning, not an error"
  source  = "wrong : u64\nwrong = true\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = judge (Path::new "probe.vlt") source $ &program
  assert_eq! \-> found.len () \-> 1
  assert_eq! \-> found[0].severity \-> Severity::Warning \-> "rustc is the authority; Lattice advises"

test "a judgement names the enclosing definition in its message"
  source  = "wrong : u64\nwrong = true\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = judge (Path::new "probe.vlt") source $ &program
  assert! \-> found[0].message.contains "`wrong`" \-> "{found[0].message}"

test "a judgement is reported against the definition's span, not the constraint's"
  source     = "wrong : u64\nwrong = true\n"
  program    = (voltaic_parser::parse_source source).expect "should parse"
  tree       = voltaic_lattice::walk $ &program
  definition = (tree.find "wrong").expect "wrong"
  found      = judge (Path::new "probe.vlt") source $ &program
  assert_eq! \-> found[0].span \-> definition.span

test "a judgement carries two spans, because a unification failure has two sides"
  source  = "wrong : u64\nwrong = true\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = judge (Path::new "probe.vlt") source $ &program
  assert_eq! \-> found[0].related.len () \-> 2 \-> "one span makes inference feel arbitrary"

test "the two spans are different places in the program"
  source  = "wrong : u64\nwrong = true\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = judge (Path::new "probe.vlt") source $ &program
  assert! \-> found[0].related[0].0 != found[0].related[1].0 \-> "{found[0].related | ?}"

test "neither secondary span repeats the primary"
  source  = "wrong : u64\nwrong = true\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = judge (Path::new "probe.vlt") source $ &program
  mut it = found[0].related.iter ()
  loop
    Some other = it.next () else break
    assert! \-> other.0 != found[0].span \-> "a repeated snippet reads as two findings"

test "the help names the definition and the command that explains it"
  source  = "wrong : u64\nwrong = true\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = judge (Path::new "probe.vlt") source $ &program
  help    = found[0].help.clone ().expect "a help line"
  assert! \-> help.contains "sig --why wrong" \-> "{help}"

test "an ascription conflict names both edits that would resolve it"
  source  = "wrong : u64\nwrong = true\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = judge (Path::new "probe.vlt") source $ &program
  help    = found[0].help.clone ().expect "a help line"
  assert! \-> help.contains "change `u64` in the ascription to `bool`" \-> "{help}"
  assert! \-> help.contains "change the expression it pins to a value of type `u64`" \-> "{help}"

test "a judgement states the inferred signature the author did not write"
  source  = "wrong : u64\nwrong = true\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = judge (Path::new "probe.vlt") source $ &program
  assert_eq! \-> found[0].notes \-> vec! \-> "`wrong`'s inferred signature is `bool`".to_string ()

test "a function's inferred signature is stated whole"
  source  = "f : u64 -> u64\nf n = true\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  found   = judge (Path::new "probe.vlt") source $ &program
  assert! \-> found[0].notes[0].starts_with "`f`'s inferred signature is `u64 -> bool" \-> "{found[0].notes | ?}"

test "judgements are reported per definition"
  source  = "twice : u64 -> u64\ntwice n = n + n\nthrice : u64 -> u64\nthrice n = n + n + n\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  named   = judgements $ &program
  assert_eq! \-> named.len () \-> 2
  assert_eq! \-> named[0].0 \-> "twice"
  assert_eq! \-> named[0].1 \-> "u64 -> u64"

test "the innermost enclosing definition wins when two spans nest"
  source  = "data Box = Box {{ side : f64 }}\nouter : &Box -> f64\nouter b = b.side\ninner : &Box -> f64\ninner b = b.side\n"
  program = (voltaic_parser::parse_source source).expect "should parse"
  tree    = voltaic_lattice::walk $ &program
  held    = (tree.find "inner").expect "inner"
  assert_eq! \-> (enclosing (tree.definitions.as_slice ()) held.span).map (\d -> d.name.clone ()) \-> Some $ "inner".to_string ()

test "a span inside no definition has no enclosing one"
  program = (voltaic_parser::parse_source "a : u64\na = 1\n").expect "should parse"
  tree    = voltaic_lattice::walk $ &program
  assert! \-> (enclosing (tree.definitions.as_slice ()) (9000, 9001)).is_none ()
```
