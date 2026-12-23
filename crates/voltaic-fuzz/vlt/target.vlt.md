# One function per fuzz target

Each function takes arbitrary bytes, reads them as text with invalid UTF-8 replaced,
and runs one stage of the compiler over the result. A target passes by returning: the
property under test is that no input makes a stage panic, hang or overflow its stack.
Some targets also return what they found, so a test can assert more than survival.

```voltaic
@!voltaic::propagate
```

`FUZZ_TIMEOUT_MS` is the solver timeout `refine_program` asks for, in milliseconds.
It is short so that a sweep over many inputs stays quick.

`refine_program` parses the input and discharges its refinements with the discovered
solver under that timeout. It answers `None` for input that does not parse, and
otherwise the number of questions asked, the time taken, and whether any diagnostic
was the "solver gave no answer" one, code 802.

```voltaic
pub const FUZZ_TIMEOUT_MS : u64 = 200

pub refine_program : &[u8] -> Option (usize, std::time::Duration, bool)
refine_program bytes =
  text    = String::from_utf8_lossy bytes
  program = (voltaic_parser::parse_source $ &text).ok ()
  solver = voltaic_lattice::Solver {
    program = (voltaic_lattice::Solver::discover ()).program,
    timeout_ms = FUZZ_TIMEOUT_MS,
  }
  started    = std::time::Instant::now ()
  found      = voltaic_driver::refine_in (&program) (&solver) None
  took       = started.elapsed ()
  unanswered = found.0.iter ().any (\one -> one.code.number () == 802)
  Some (found.1.asked, took, unanswered)
```

`emit_program` parses, analyses and emits, and discards the Rust. It returns early
when the input does not parse or when analysis leaves something open, because the
emitter is only ever given a program analysis has closed. The method table analysis
produced is entered as a scope for the length of the emit.

```voltaic
pub emit_program : &[u8] -> ()
emit_program bytes =
  text = String::from_utf8_lossy bytes
  mut program =
    | (voltaic_parser::parse_source $ &text) is Ok p  = p
    | (voltaic_parser::parse_source $ &text) is Err _ =
      return ()
  analysis = voltaic_driver::analyse_with (&mut program) (std::path::Path::new "") false
  | !analysis.open.is_empty () =
    return ()
  scope    = voltaic_emit::MethodScope::enter $ voltaic_emit::MethodTable::from_spans $ analysis.methods.as_slice ()
  _dropped = voltaic_emit::emit $ &program
  drop scope
  ()
```

`lex_source` runs the lexer alone, and `parse_program` the lexer and the parser.

```voltaic
pub lex_source : &[u8] -> ()
lex_source bytes =
  text     = String::from_utf8_lossy bytes
  _dropped = voltaic_lexer::lex $ &text
  ()

pub parse_program : &[u8] -> ()
parse_program bytes =
  text     = String::from_utf8_lossy bytes
  _dropped = voltaic_parser::parse_source $ &text
  ()
```

`roundtrip` is `emit_program` returning the Rust, or `None` where that one returns
early. The sweep hands the text to rustc's parser, which is the oracle that the
emitter never writes invalid Rust
([doc 37 §1.4](<../../../docs/37 - 42 - Fuzzing.md#14-the-real-oracle-the-emitter-never-produces-invalid-rust>)).

```voltaic
pub roundtrip : &[u8] -> Option String
roundtrip bytes =
  text        = String::from_utf8_lossy bytes
  mut program = (voltaic_parser::parse_source $ &text).ok ()
  analysis    = voltaic_driver::analyse_with (&mut program) (std::path::Path::new "") false
  | !analysis.open.is_empty () =
    return None
  scope    = voltaic_emit::MethodScope::enter $ voltaic_emit::MethodTable::from_spans $ analysis.methods.as_slice ()
  rendered = voltaic_emit::emit $ &program
  drop scope
  Some rendered
```

`solve_program` parses the input, walks it into a constraint store with
`voltaic_lattice::walk`, solves the store, and answers how many rounds the solver
took. `None` is input that does not parse.

```voltaic
pub solve_program : &[u8] -> Option u32
solve_program bytes =
  text    = String::from_utf8_lossy bytes
  program = (voltaic_parser::parse_source $ &text).ok ()
  found   = voltaic_lattice::walk $ &program
  outcome = voltaic_lattice::solve $ &found.store
  Some outcome.rounds
```
