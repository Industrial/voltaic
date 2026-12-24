# The SMT solver

Refinements are discharged by an SMT solver, Z3, run as a separate process. This module
starts the process, keeps one running for a whole build, and speaks SMT-LIB to it: a
proof obligation is the hypotheses asserted, the goal negated, and `check-sat`, so only
`unsat` proves the goal. Why Z3 is a process and only `unsat` counts is
[doc 95 §10.5](<../../../docs/95 - 97 - Refinements.md#105-leaf-2-z3-as-a-process-and-only-unsat-is-a-proof>);
one process per build is
[§10.12](<../../../docs/95 - 97 - Refinements.md#1012-one-z3-process-per-build-and-the-cold-threshold-now-holds-247>);
how machine integers are encoded is
[doc 134 §7.2](<../../../docs/134 - The Invisible Solver.md#72-what-the-solver-is-now-told>).

```voltaic
import std::io::{BufRead, BufReader, Write}
import std::process::{Child, ChildStdin, ChildStdout, Command, Stdio}
import std::sync::mpsc::{Receiver, RecvTimeoutError, Sender, channel}

import crate::predicate::integer_kind
```

`VOLTAIC_SOLVER` names the solver program, `z3` when it is unset. A query has
`TIMEOUT_MS` to answer, and the process `GRACE_MS` more before it counts as silent.
`LOGIC` opens an integer session with uninterpreted functions, and `LOGIC_BITS` a
bit-vector one.

```voltaic
pub const SOLVER_VARIABLE : &str = "VOLTAIC_SOLVER"
pub const DEFAULT_SOLVER : &str = "z3"
pub const TIMEOUT_MS : u64 = 2000
pub const GRACE_MS : u64 = 1000
pub const LOGIC : &str = "(set-logic QF_UFLIA)\n"
pub const LOGIC_BITS : &str = "(set-logic QF_BV)\n"
```

A `Verdict` is the solver's answer: proved, refuted, unanswered with the reason, or
missing when the solver could not be run. A verdict is settled when it is proved or
refuted.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Verdict
  = Proved
  | Refuted
  | Unanswered String
  | Missing String

  pub is_proved : bool
  is_proved = *it == Verdict::Proved

  pub is_settled : bool
  is_settled = *it == Verdict::Proved || *it == Verdict::Refuted
```

A `Solver` is the program and its timeout. `prove` opens a session for one question.
`Solver::discover` reads the program from the environment.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Solver
  pub program    PathBuf
  pub timeout_ms u64

  pub prove : &Self -> &[Predicate] -> &Predicate -> Verdict
  prove held goal = (Session::open it).prove held goal

pub Solver::discover : Self
Solver::discover =
  program = (std::env::var_os SOLVER_VARIABLE).map_or_else (\-> PathBuf::from DEFAULT_SOLVER) PathBuf::from
  Solver {
    program,
    timeout_ms = TIMEOUT_MS,
  }
```

A `Session` is a solver with, once it has been asked something, a running process and
the logic it opened with. `ask` starts the process on first use and sends the logic,
then wraps each script in `push` and `pop` so the assertions of one question do not
reach the next. It waits for one answer line within the timeout and the grace. An
answer that is not settled stops the process, so the next question starts a fresh one.
`prove` asks the query of some hypotheses and a goal.

```voltaic
pub data Session
  pub solver Solver
  running    (Option Running)
  logic      &'static str

  pub serves : &Self -> &Solver -> bool
  serves solver_local = solver == *solver_local

  pub opening : &Self -> &'static str
  opening = logic

  pub prove : &mut Self -> &[Predicate] -> &Predicate -> Verdict
  prove held goal = it.ask $ &query held goal

  pub ask : &mut Self -> &str -> Verdict
  ask script =
    shown       = solver.program.display ().to_string ()
    timeout_ms  = solver.timeout_ms
    mut opening = ""
    | running.is_none () =
      | start (&solver) is Ok fresh   =
        running := Some fresh
        opening := logic
      | start (&solver) is Err reason =
        return Verdict::Missing reason
    wait = Duration::from_millis $ timeout_ms + GRACE_MS
    sent = format! \-> "{opening}(push)\n{script}(pop)\n"
    answer =
      | &mut running is Some running_local = running_local.exchange (&sent) wait
      | _                                       = Err RecvTimeoutError::Disconnected
    verdict =
      | answer is Ok line                              = verdict_of $ &line
      | answer is Err (RecvTimeoutError::Timeout)      = Verdict::Unanswered $ format! \-> "`{shown}` did not answer within {timeout_ms} ms"
      | answer is Err (RecvTimeoutError::Disconnected) = Verdict::Unanswered $ format! \-> "`{shown}` ended without answering"
    | !verdict.is_settled () = it.stop ()
    verdict

  stop : &mut Self -> ()
  stop =
    | running.take () is Some running_local = halt running_local
    ()
```

`Session::open` opens an integer session and `Session::open_bits` a bit-vector one;
dropping a session stops its process.

```voltaic
pub Session::open : &Solver -> Self
Session::open solver = Session {
  solver = solver.clone (),
  running = None,
  logic = LOGIC,
}

pub Session::open_bits : &Solver -> Self
Session::open_bits solver = Session {
  solver = solver.clone (),
  running = None,
  logic = LOGIC_BITS,
}

instance Drop Session
  drop : &mut Self -> ()
  drop it =
    it.stop ()
    ()
```

`Running` is a live process: its handle, its input, and the channel its output lines
arrive on. `exchange` writes a script and waits for the next line. `start` spawns the
solver reading SMT-LIB from its input with the timeout passed on, and a thread running
`forward` sends each output line to the channel. `halt` closes the input and kills the
process. `verdict_of` reads the first answer line.

```voltaic
data Running
  child   Child
  input   ChildStdin
  answers (Receiver String)

  exchange : &mut Self -> &str -> Duration -> Result String RecvTimeoutError
  exchange sent wait =
    | (input.write_all (sent.as_bytes ())).is_err () =
      return Err RecvTimeoutError::Disconnected
    answers.recv_timeout wait

start : &Solver -> Result Running String
start solver =
  shown      = solver.program.display ().to_string ()
  timeout_ms = solver.timeout_ms
  spawned    = (((((((Command::new $ &solver.program).arg "-in").arg "-smt2").arg (format! \-> "-t:{timeout_ms}")).stdin (Stdio::piped ())).stdout (Stdio::piped ())).stderr (Stdio::null ())).spawn ()
  mut child =
    | spawned is Ok started = started
    | spawned is Err e      =
      return Err $ format! \-> "cannot run the solver `{shown}`: {e}"
  Some input = child.stdin.take () else return Err $ format! \-> "cannot write to the solver `{shown}`"
  Some output = child.stdout.take () else return Err $ format! \-> "cannot read from the solver `{shown}`"
  pair    = channel ()
  sender  = pair.0
  _reader = std::thread::spawn $ move \-> forward output sender
  Ok (Running {
    child,
    input,
    answers = pair.1,
  })

forward : ChildStdout -> Sender String -> ()
forward output answers =
  mut lines = (BufReader::new output).lines ()
  loop
    Some read = lines.next () else break
    Ok line = read else break
    | (answers.send line).is_err () =
      break
  ()

halt : Running -> ()
halt running =
  mut child = running.child
  drop running.input
  _ = child.kill ()
  _ = child.wait ()
  ()

verdict_of : &str -> Verdict
verdict_of answer =
  first = answer.lines ().next ().unwrap_or ""
  | first.trim () is "unsat"                = Verdict::Proved
  | first.trim () is "sat"                  = Verdict::Refuted
  | first.trim () is "unknown" or "timeout" = Verdict::Unanswered $ "the solver answered `unknown` within its time limit, which is not a proof".to_string ()
  | first.trim () is other                  = Verdict::Unanswered $ format! \-> "the solver answered `{other}`, which is not a verdict"
```

`encode` is a whole script for one question, with the logic, and `query` the part
inside `push` and `pop`. `query` drops bitwise hypotheses, then declares each
uninterpreted function the predicates apply, the bounds of every integer kind they
mention, and each name, as integers. It asserts the hypotheses and the negated goal,
and ends with `check-sat`.

```voltaic
pub encode : &[Predicate] -> &Predicate -> String
encode held goal = format! \-> "{LOGIC}{(query held goal)}"

pub query : &[Predicate] -> &Predicate -> String
query held goal =
  kept = (held.iter ().filter (\p -> !p.is_bitwise ())).collect () : Vec (&Predicate)
  mut names : Vec String = Vec::new ()
  mut it = kept.iter ()
  loop
    Some p = it.next () else break
    mut it1 = p.mentions ().into_iter ()
    loop
      Some name = it1.next () else break
      | !names.contains (&name) = names.push name
  mut it = goal.mentions ().into_iter ()
  loop
    Some name = it.next () else break
    | !names.contains (&name) = names.push name
  mut functions : Vec (String, usize) = Vec::new ()
  mut it = kept.iter ().copied ().chain (std::iter::once goal)
  loop
    Some p = it.next () else break
    mut it1 = p.functions ().into_iter ()
    loop
      Some entry = it1.next () else break
      | !functions.contains (&entry) = functions.push entry
  mut kinds : Vec String = Vec::new ()
  mut it = kept.iter ().copied ().chain (std::iter::once goal)
  loop
    Some p = it.next () else break
    mut it1 = p.fits ().into_iter ()
    loop
      Some fit = it1.next () else break
      | integer_kind (&fit.kind) && !kinds.contains (&fit.kind) = kinds.push fit.kind
  mut it = names.iter ()
  loop
    Some name = it.next () else break
    | bound_kind name is Some kind && !kinds.iter ().any (\k -> k.as_str () == kind) = kinds.push (kind.to_string ())
  mut out = String::new ()
  mut it = functions.iter ()
  loop
    Some entry = it.next () else break
    sorts = ((std::iter::repeat_n "Int" entry.1).collect () : Vec (&str)).join " "
    out.push_str (&format! \-> "(declare-fun {(function_symbol (&entry.0))} ({sorts}) Int)\n")
  out.push_str (&ranges (kinds.as_slice ()))
  mut it = names.iter ()
  loop
    Some name = it.next () else break
    | (bound_kind name).is_some () =
      continue
    out.push_str (&format! \-> "(declare-const {(symbol name)} Int)\n")
  mut it = kept.iter ()
  loop
    Some p = it.next () else break
    out.push_str (&format! \-> "(assert {(formula p false)})\n")
  out.push_str (&format! \-> "(assert (not {(formula goal true)}))\n(check-sat)\n")
  out
```

`POINTER` declares the bounds of `isize` and `usize`, which depend on the target, as
constants between the widths Rust allows. `bound_kind` reads a `kind::MAX` or
`kind::MIN` name, and `lowest` and `highest` build those names as terms. `fixed` gives
the bounds of a fixed-width kind, and `ranges` defines the bounds of every kind a query
uses.

```voltaic
const POINTER : &str = "(declare-const |isize::MAX| Int)\n(assert (>= |isize::MAX| 32767))\n(assert (<= |isize::MAX| 9223372036854775807))\n(define-fun |isize::MIN| () Int (- (- |isize::MAX|) 1))\n(define-fun |usize::MIN| () Int 0)\n(define-fun |usize::MAX| () Int (+ (* 2 |isize::MAX|) 1))\n"

pub bound_kind : &str -> Option (&str)
bound_kind name =
  kind = ((name.strip_suffix "::MAX").or_else (\-> name.strip_suffix "::MIN"))?
  | integer_kind kind =
    return Some kind
  None

pub lowest : &str -> Term
lowest kind = Term::variable $ &format! \-> "{kind}::MIN"

pub highest : &str -> Term
highest kind = Term::variable $ &format! \-> "{kind}::MAX"

fixed : &str -> Option (String, String)
fixed kind =
  signed = kind.starts_with 'i'
  digits = ((kind.strip_prefix 'i').or_else (\-> kind.strip_prefix 'u'))?
  parsed = digits.parse () : Result u32 std::num::ParseIntError
  Ok bits = parsed else return None
  | bits == 0 || bits > 128 =
    return None

  spare = 128 - bits
  top = bits - 1
  | !signed =
    return Some ("0".to_string (), (u128::MAX >> spare).to_string ())
  half = 1u128 << top
  Some (format! \-> "(- {half})", (half - 1).to_string ())

ranges : &[String] -> String
ranges kinds =
  mut out = String::new ()
  | kinds.iter ().any (\k -> k == "usize" || k == "isize") = out.push_str POINTER
  mut it = kinds.iter ()
  loop
    Some kind = it.next () else break
    | fixed kind is Some pair = out.push_str (&format! \-> "(define-fun |{kind}::MIN| () Int {pair.0})\n(define-fun |{kind}::MAX| () Int {pair.1})\n")
  out
```

These render predicates and terms as SMT-LIB. A comparison that carries side
conditions, the requirement that a term fit its integer kind, implies the comparison
from those conditions as a hypothesis, and conjoins them with it as a goal, so the
proof covers every value the kind can hold ([doc 134 §7.1](<../../../docs/134 - The Invisible Solver.md#71-side-conditions-not-bit-vectors>)).
`!=` is the negation of `=`. A bitwise predicate is `false` in the integer logic.

```voltaic
fitted : &Fit -> String
fitted fit =
  | !integer_kind (&fit.kind) =
    return "false".to_string ()
  shown = term $ &fit.term
  format! \-> "(and (<= |{fit.kind}::MIN| {shown}) (<= {shown} |{fit.kind}::MAX|))"

conjoined : Vec String -> String
conjoined every =
  mut parts = every
  | parts.len () == 1 =
    return parts.remove 0
  format! \-> "(and {(.join " " (.as_slice parts))})"

symbol : &str -> String
symbol name = format! \-> "|{name}|"

function_symbol : &str -> String
function_symbol name = format! \-> "|fn {name}|"

application : &Application -> String
application call =
  | call.args.is_empty () =
    return function_symbol $ &call.function
  args = (call.args.iter ().map term).collect () : Vec String
  format! \-> "({(function_symbol (&call.function))} {(.join " " (.as_slice args))})"

literal : i64 -> String
literal n =
  | n < 0 =
    return format! \-> "(- {(n.unsigned_abs ())})"
  n.to_string ()

term : &Term -> String
term t =
  mut parts = Vec::new ()
  mut it = t.weights.iter ()
  loop
    Some pair = it.next () else break
    | *pair.1 == 1 = parts.push (symbol pair.0)
    | _            = parts.push (format! \-> "(* {(literal (*pair.1))} {(symbol pair.0)})")
  mut it = t.applied.iter ()
  loop
    Some pair = it.next () else break
    | *pair.1 == 1 = parts.push (application pair.0)
    | _            = parts.push (format! \-> "(* {(literal (*pair.1))} {(application pair.0)})")
  | t.constant != 0 || parts.is_empty () = parts.push (literal t.constant)

  | parts.len () == 1 =
    return parts.remove 0
  format! \-> "(+ {(.join " " (.as_slice parts))})"

relation : Comparison -> &'static str
relation op =
  | op is Comparison::Below                         = "<"
  | op is Comparison::AtMost                        = "<="
  | op is Comparison::Same or Comparison::Different = "="
  | op is Comparison::AtLeast                       = ">="
  | op is Comparison::Above                         = ">"

joined : &str -> &[Predicate] -> &str -> bool -> String
joined connective every empty goal =
  | every.is_empty () =
    return empty.to_string ()
  mut parts = (every.iter ().map (\p -> formula p goal)).collect () : Vec String
  | parts.len () == 1 =
    return parts.remove 0
  format! \-> "({connective} {(.join " " (.as_slice parts))})"

compared : &Term -> Comparison -> &Term -> String
compared left op right =
  shown = format! \-> "({(relation op)} {(term left)} {(term right)})"
  | op == Comparison::Different =
    return format! \-> "(not {shown})"
  shown

formula : &Predicate -> bool -> String
formula p goal =
  | p is Predicate::Compare { left, op, right } =
    shown    = compared left (*op) right
    mut fits = (p.fits ().iter ().map fitted).collect () : Vec String
    | fits.is_empty () =
      return shown

    | goal =
      fits.push shown
      return conjoined fits
    format! \-> "(=> {(conjoined fits)} {shown})"
  | p is Predicate::Bitwise { .. }              = "false".to_string ()
  | p is Predicate::All every                   = joined "and" (every.as_slice ()) "true" goal
  | p is Predicate::Any every                   = joined "or" (every.as_slice ()) "false" goal
```

`encode_bits` and `query_bits` are the same for the bit-vector logic, at one width and
signedness per query ([doc 95 §10.17](<../../../docs/95 - 97 - Refinements.md#1017-bit-vectors-a-second-logic-one-per-query-134>)).
Only the bitwise predicates that do no arithmetic are kept. `bits_fit` says whether
every constant in a predicate fits the width. The rest render bitwise predicates,
operators and constants, masked to the width, with signed or unsigned comparisons and
shifts.

```voltaic
pub encode_bits : &[Predicate] -> &Predicate -> u32 -> bool -> String
encode_bits held goal width signed = format! \-> "{LOGIC_BITS}{(query_bits held goal width signed)}"

pub query_bits : &[Predicate] -> &Predicate -> u32 -> bool -> String
query_bits held goal width signed =
  kept      = (held.iter ().filter (\p -> p.is_bitwise () && !p.is_arithmetic ())).collect () : Vec (&Predicate)
  mut names = Vec::new ()
  mut it = kept.iter ().copied ().chain (std::iter::once goal)
  loop
    Some p = it.next () else break
    mut it1 = p.mentions ().into_iter ()
    loop
      Some name = it1.next () else break
      | !names.contains (&name) = names.push name
  mut out = String::new ()
  mut it = names.iter ()
  loop
    Some name = it.next () else break
    out.push_str (&format! \-> "(declare-const {(symbol name)} (_ BitVec {width}))\n")
  mut it = kept.iter ()
  loop
    Some p = it.next () else break
    out.push_str (&format! \-> "(assert {(bits_formula p width signed)})\n")
  out.push_str (&format! \-> "(assert (not {(bits_formula goal width signed)}))\n(check-sat)\n")
  out

pub bits_fit : &Predicate -> u32 -> bool -> bool
bits_fit p width signed =
  mut found = Vec::new ()
  constants p $ &mut found
  shift = width.saturating_sub 1
  half  = i128::checked_shl 1 shift
  whole = i128::checked_shl 1 width
  low =
    | signed && width < 128 && half is Some h = 0 - h
    | signed                                  = i128::MIN
    | _                                       = 0
  high =
    | signed && width < 128 && half is Some h   = h - 1
    | !signed && width < 127 && whole is Some w = w - 1
    | _                                         = i128::MAX
  found.iter ().all (\v -> low <= *v && *v <= high)

constants : &Predicate -> &mut Vec i128 -> ()
constants p out =
  | p is Predicate::Bitwise { left, right, .. }       =
    bits_constants left out
    bits_constants right out
  | p is Predicate::All every or Predicate::Any every =
    mut it = every.iter ()
    loop
      Some q = it.next () else break
      constants q out
  | _                                                 = ()
  ()

bits_constants : &Bits -> &mut Vec i128 -> ()
bits_constants b out =
  | b is Bits::Constant value                = out.push (*value)
  | b is Bits::Operation { left, right, .. } =
    bits_constants left out
    bits_constants right out
  | _                                        = ()
  ()

bits_formula : &Predicate -> u32 -> bool -> String
bits_formula p width signed =
  | p is Predicate::Bitwise { left, op, right } =
    shown = format! \-> "({(bits_relation (*op) signed)} {(bits_term left width signed)} {(bits_term right width signed)})"
    | *op == Comparison::Different =
      return format! \-> "(not {shown})"
    shown
  | p is Predicate::All every                   = bits_joined "and" (every.as_slice ()) "true" width signed
  | p is Predicate::Any every                   = bits_joined "or" (every.as_slice ()) "false" width signed
  | _                                           = "false".to_string ()

bits_joined : &str -> &[Predicate] -> &str -> u32 -> bool -> String
bits_joined connective every empty width signed =
  | every.is_empty () =
    return empty.to_string ()
  parts = (every.iter ().map (\p -> bits_formula p width signed)).collect () : Vec String
  format! \-> "({connective} {(.join " " (.as_slice parts))})"

bits_relation : Comparison -> bool -> &'static str
bits_relation op signed =
  | op is Comparison::Same or Comparison::Different = "="
  | op is Comparison::Below && signed               = "bvslt"
  | op is Comparison::Below                         = "bvult"
  | op is Comparison::AtMost && signed              = "bvsle"
  | op is Comparison::AtMost                        = "bvule"
  | op is Comparison::AtLeast && signed             = "bvsge"
  | op is Comparison::AtLeast                       = "bvuge"
  | signed                                          = "bvsgt"
  | _                                               = "bvugt"

bits_term : &Bits -> u32 -> bool -> String
bits_term b width signed =
  | b is Bits::Word name                     = symbol name
  | b is Bits::Constant value                = format! \-> "(_ bv{(masked (*value) width)} {width})"
  | b is Bits::Operation { op, left, right } = format! \-> "({(bits_operator op signed)} {(bits_term left width signed)} {(bits_term right width signed)})"

bits_operator : &str -> bool -> &'static str
bits_operator op signed =
  | op == "&"            = "bvand"
  | op == "|"            = "bvor"
  | op == "^"            = "bvxor"
  | op == "<<"           = "bvshl"
  | op == ">>" && signed = "bvashr"
  | op == ">>"           = "bvlshr"
  | op == "wrapping_add" = "bvadd"
  | op == "wrapping_sub" = "bvsub"
  | _                    = "bvmul"

masked : i128 -> u32 -> u128
masked value width =
  raw = value.cast_unsigned ()
  | width >= 128 =
    return raw
  top  = 1u128 << width
  mask = top - 1
  raw & mask
```
