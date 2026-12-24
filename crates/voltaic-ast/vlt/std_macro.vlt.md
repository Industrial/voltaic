# The standard macros

A name in callee position is a macro when nothing nearer binds it and it names one of
Rust's standard macros: rule 4 of
[doc 139 §7.1](<../../../docs/139 - Voltaic 4 Tokens.md#71-the-40-spelling-and-the-recognition-rule>)'s
recognition order. This page is that table, and the one place the compiler keeps what it
knows about each macro, so the four lists that used to say it separately cannot drift from
each other: the printing macros a `const` cannot call (`const_eval`) and whose effect row
is `io` (Lattice's `infer_row`), the macros with no value a `do` row cannot bind
(`unit_row`), and the argument the emitter splices a format string into (`expr`).

It lives here, not beside the resolver that applies rule 1 in `voltaic-driver` as §7.1
proposed, because the emitter and Lattice read it too, and the one crate all three depend
on is this one. The table
is written out rather than read from the toolchain's std JSON, so the bootstrap does not
depend on that file.

`StdMacro` is one row: the macro's name, whether it performs `io`, whether it has no value,
and which argument, if any, is its format string. `std_macro` finds a row by the macro's
own name, with no path in front of it.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data StdMacro
  pub name        &'static str
  pub io          bool
  pub unit        bool
  pub format_slot (Option usize)

pub const STD_MACROS : &[StdMacro] = &[StdMacro {
  name = "assert",
  io = false,
  unit = true,
  format_slot = Some 1,
}, StdMacro {
  name = "assert_eq",
  io = false,
  unit = true,
  format_slot = Some 2,
}, StdMacro {
  name = "assert_ne",
  io = false,
  unit = true,
  format_slot = Some 2,
}, StdMacro {
  name = "cfg",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "column",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "compile_error",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "concat",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "dbg",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "debug_assert",
  io = false,
  unit = true,
  format_slot = Some 1,
}, StdMacro {
  name = "debug_assert_eq",
  io = false,
  unit = true,
  format_slot = Some 2,
}, StdMacro {
  name = "debug_assert_ne",
  io = false,
  unit = true,
  format_slot = Some 2,
}, StdMacro {
  name = "env",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "eprint",
  io = true,
  unit = true,
  format_slot = Some 0,
}, StdMacro {
  name = "eprintln",
  io = true,
  unit = true,
  format_slot = Some 0,
}, StdMacro {
  name = "file",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "format",
  io = false,
  unit = false,
  format_slot = Some 0,
}, StdMacro {
  name = "format_args",
  io = false,
  unit = false,
  format_slot = Some 0,
}, StdMacro {
  name = "include",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "include_bytes",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "include_str",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "line",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "matches",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "module_path",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "option_env",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "panic",
  io = false,
  unit = false,
  format_slot = Some 0,
}, StdMacro {
  name = "print",
  io = true,
  unit = true,
  format_slot = Some 0,
}, StdMacro {
  name = "println",
  io = true,
  unit = true,
  format_slot = Some 0,
}, StdMacro {
  name = "stringify",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "thread_local",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "todo",
  io = false,
  unit = false,
  format_slot = Some 0,
}, StdMacro {
  name = "unimplemented",
  io = false,
  unit = false,
  format_slot = Some 0,
}, StdMacro {
  name = "unreachable",
  io = false,
  unit = false,
  format_slot = Some 0,
}, StdMacro {
  name = "vec",
  io = false,
  unit = false,
  format_slot = None,
}, StdMacro {
  name = "write",
  io = false,
  unit = false,
  format_slot = Some 1,
}, StdMacro {
  name = "writeln",
  io = false,
  unit = false,
  format_slot = Some 1,
}]

pub std_macro : &str -> Option (&'static StdMacro)
std_macro name = STD_MACROS.iter ().find (\row -> row.name == name)
```

The rows each list held before the table replaced them, so a row edited here is a
behaviour changed on purpose.

```voltaic
test "the table answers what the four lists it replaced answered"
  io : Vec (&str) = ((STD_MACROS.iter ().filter (\row -> row.io)).map (\row -> row.name)).collect ()
  assert_eq! \-> io \-> ["eprint", "eprintln", "print", "println"].to_vec ()
  unit : Vec (&str) = ((STD_MACROS.iter ().filter (\row -> row.unit)).map (\row -> row.name)).collect ()
  assert_eq! \-> unit \-> ["assert", "assert_eq", "assert_ne", "debug_assert", "debug_assert_eq", "debug_assert_ne", "eprint", "eprintln", "print", "println"].to_vec ()
  assert_eq! \-> (std_macro "write").and_then (\row -> row.format_slot) \-> Some 1
  assert_eq! \-> (std_macro "vec").and_then (\row -> row.format_slot) \-> None
  assert! \-> (std_macro "anyhow").is_none ()
```
