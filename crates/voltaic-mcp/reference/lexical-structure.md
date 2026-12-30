# Voltaic reference: 1.1 Lexical structure

Section `lexical-structure` of the Voltaic language reference, `docs/GRAMMAR.md` §1.1 Lexical structure. `voltaic_reference` with no `section` lists every section. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

A grade of `PASSTHROUGH` means the Rust construct is written unchanged; `SUGARED` means it is reached through a different spelling, given in the note.

## Constructs that work

| Construct | Grade | Evidence and note |
|---|---|---|
| Integer, float, bool literals | `PASSTHROUGH` | `examples/expressions.vlt.md` — written through unchanged, suffixes included |
| String literals, escapes | `PASSTHROUGH` | `examples/strings.vlt.md` |
| String interpolation | `SUGARED` | **Batch 10 retires** the `\->` arguments after the format string (#510), as `VLT0118`. `examples/strings.vlt.md` — `"{x}"` (`"{x \| .2}"` with a format spec; #315) becomes `format!`'s `{}` with the expression as an argument. An empty hole `{}` or `{:?}` is a positional placeholder filled by the later arguments (#629). A hole holding a bare integer, `{0}` or `{1:>3}`, is Rust's indexed placeholder when the format string is followed by more `\->` arguments than its `{}` holes take, the case rustc rejected as *argument never used*; otherwise it is still the expression, so `println! \-> "{1}"` prints `1` (#636, `crates/voltaic-cli/tests/run/format_positional.vlt.md`). The two kinds mix: the arguments reach Rust in the order the holes are written, so `"{} {x + 1}" \-> a` is `"{} {}", a, x + 1` (#666, `crates/voltaic-cli/tests/run/format_hole_order.vlt.md`); it used to group the computed holes first and print the values swapped |
| Raw strings `r"…"`, `r#"…"#` | `PASSTHROUGH` | `examples/lexical.vlt` |
| Byte and byte-string literals | `PASSTHROUGH` | `examples/lexical.vlt` |
| C-string literals `c"…"` | `PASSTHROUGH` | `examples/lexical.vlt` |
| Char literals | `PASSTHROUGH` | `examples/lexical.vlt` |
| Multi-line strings `"""…"""` | `SUGARED` | `examples/strings.vlt.md` — no Rust equivalent; dedented per doc 01 §7.2 and emitted as one literal |
| Identifiers | `PASSTHROUGH` | `examples/hello.vlt.md` |
| Raw identifiers `r#type` | `PASSTHROUGH` | `examples/reachability.vlt.md` — plan 45 leaf 4; the `r#` spelling was already taken by raw strings. **The emitter also writes `r#` itself**: any name a program binds, reads or defines that Rust reserves and Voltaic does not — a binder, a member, a path segment, and since Industrial/voltaic#183 a function, parameter, field, method, constructor or type — reaches rustc as a raw identifier (`crates/voltaic-cli/tests/run/keyword_definitions.vlt.md`, doc 97 §10.47–§10.48). That is what let `struct`, `enum`, `trait` and `await` stop being Voltaic keywords |
| Line and block comments | `SUGARED` | `examples/comments.vlt.md` — `--` and `{- -}`, emitted as `//` and `/* */`; comments are trivia and reach the `.vrs` (doc 02 §10.1) |
| Doc comments | `SUGARED` | `examples/comments.vlt.md` — `---` becomes `///` |

## Examples

One program per construct, as cited by the rows above first.

### `examples/expressions.vlt.md`

```voltaic
main : ()
main =
  precedence = 2 + 3 * 4
  println! \-> "{precedence}"
  associativity = 10 - 3 - 2
  println! \-> "{associativity}"
  overridden = (2 + 3) * 4
  println! \-> "{overridden}"
  compared = 1 + 1 == 2
  println! \-> "{compared}"
  conjoined = 1 == 1 && 2 == 2
  println! \-> "{conjoined}"
  shifted = 1 << 1 + 1
  println! \-> "{shifted}"
  negated = -3 + 10
  println! \-> "{negated}"
  total : i32 = 40 + 2
  println! \-> "{total}"
  println! \-> "{(.len "done")}"
  println! \-> "{(i32::max 1 9)}"
  ()
```

### `examples/strings.vlt.md`

```voltaic
sum_line : i32 -> i32 -> String
sum_line a b = "{a} + {b} = {a + b}"

money : f64 -> String
money amount = "total: {amount | .2}"

shapes : i32 -> String
shapes n = "|{n | >5}|{n | 05}|{n | #x}|"

braces : i32 -> String
braces n = "{{}} is not a hole, but {n} is"

nested : String
nested = "outer {String::from("inner")} done"

pattern_text : &'static str
pattern_text = r"^\d+\.\d+$"

quoted : &'static str
quoted = r#"he said "yes""#

initial : char
initial = 'R'

tag : u8
tag = b'x'

magic : &'static [u8; 4]
magic = b"\x7fELF"

ffi_name : &'static core::ffi::CStr
ffi_name = c"voltaic"

block : &'static str
block = """
  first
    indented
  last
  """

main : ()
main =
  println! \-> "{(sum_line 2 3)}"
  println! \-> "{(money 1.5)}"
  println! \-> "{(shapes 42)}"
  println! \-> "{(braces 7)}"
  println! \-> "{(nested ())}"
  println! \-> "{(pattern_text ())}"
  println! \-> "{(quoted ())}"
  println! \-> "{(initial ())}"
  println! \-> "{(tag ())}"
  println! \-> "{(.len (magic ()))}"
  println! \-> "{(.count_bytes (ffi_name ()))}"
  println! \-> "{block}"
  println! \-> "plain, unchanged"
  ()
```

### `examples/lexical.vlt`

```voltaic
{- A fenced comment,
   spanning lines, and nesting: {- like this -} -}

main : ()
main =
  count = 1_000_000
  hexed = 0xDEAD_beef
  ratio = 2.5e-3
  ch = 'x'
  byte = b'\n'
  raw = r#"no \escapes here"#
  cstr = c"nul terminated"
  repeated = [0u8; 4]
  greeting = "hi {name}, you owe {amount | .2}"
  block = """
    indented
      relative
  """
  chain = items.map (+1) .filter (> 0)
  maybe = (lookup id else "none")
  guarded = (parse s else 0)
  spread = [0, ...rest, 9]
  range = 1..10
  closed = 1..=10
  label = 'outer
  ascribed = total : u64
  lambda = \n -> n + 1
  applied = twice $ show 7
  field = it.name
  static_call = Self::create
  method_ref = .name
```

### `examples/hello.vlt.md`

```voltaic
main : ()
main =
  println! \-> "hello"
  ()
```

### `examples/reachability.vlt.md`

```voltaic
extern "C"
  abs : i32 -> i32

union Word
  whole  u32
  halves u16

low_half : u32 -> u16
low_half n =
  w = Word {
    whole = n,
  }
  unsafe
    w.halves

read_through : *mut u8 -> u8
read_through p = unsafe
  *p

unsafe_double : unsafe u32 -> u32
unsafe_double n = n * 2

r#type : &'static str
r#type = "a name that is a Rust keyword"

raw_pattern : &'static str
raw_pattern = r#"back\slash"#

rust """
  pub fn escaped() -> String {{
      String::from("two\nlines")
  }}
"""

main : ()
main =
  println! \-> "{(low_half 65537)}"
  n = unsafe
    unsafe_double 21
  println! \-> "{n}"
  println! \-> "{(read_through (&mut 200))}"
  println! \-> "{(r#type ())}"
  println! \-> "{(raw_pattern ())}"
  println! \-> "{(.len (escaped ()))}"
  d = unsafe
    abs $ -7
  println! \-> "{d}"
  ()
```

### `examples/comments.vlt.md`

```voltaic
main : ()
main =
  println! \-> "one"  -- an inline comment
  println! \-> "two"
  ()
```
