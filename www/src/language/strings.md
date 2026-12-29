# Strings

{{#include ../../../examples/strings.vlt.md:2:}}

## Interpolation

`{expr}` interpolates, in every string literal. A format specification follows
the expression after a ` | ` (a pipe with whitespace on both sides), so
`{x | >8.2}` is width, alignment and precision in Rust's own mini-language
rather than a second one invented here.

```voltaic
{{#include ../../../examples/strings.vlt.md:15}}
{{#include ../../../examples/strings.vlt.md:23}}
{{#include ../../../examples/strings.vlt.md:30}}
```

A literal brace is written doubled, `{{` and `}}`; a lone `}` is literal. A hole
may hold a string of its own.

```voltaic
{{#include ../../../examples/strings.vlt.md:37}}
{{#include ../../../examples/strings.vlt.md:44}}
```

The `#{x:spec}` spelling is **removed in 3.0**; `voltaic migrate
--interpolation` rewrites it (see `docs/MIGRATION.md` section 3.11).

## `print`

{{#include ../../../examples/print.vlt.md:2:}}

`print` takes a string literal and prints it as a line. A literal with no hole
stays a `&'static str`, a literal with a hole is a `format!`, and one passed
straight to `print` becomes `println!` with no intermediate `String`. `print` is
a macro called like a function, as every macro is in Voltaic 4: `format "…"`,
`assert_eq a b`, `write f "…"`. Rust's newline-less `print!` is `std.print`. To
print a `String` you already hold, interpolate it, `print "{line}"`.

## Literal kinds

Plain, raw, and byte literals, matching Rust's set. A raw literal keeps its
backslashes: `r#"back\slash"#` is eight characters and a backslash is one of
them.

## Fences are verbatim

The triple-quoted form used by the inline-Rust escape hatch emits its body
**undecoded** — a `\n` inside it stays two characters rather than becoming a
newline. That is what makes it usable for embedding Rust that itself contains
string literals. A brace is still a brace: write `{{` and `}}` for the literal
ones, as `examples/reachability.vlt.md` does around its function body.

## A literal is a `&str` until you say otherwise

A plain string literal is a `&str`. Where a `String` is expected, as in `Err "fixed text"` in a
function returning `Result _ String`, Voltaic does not convert it, and rustc reports the
mismatch. Write `Err "fixed text".to_string!`, or interpolate (`Err "fixed {name}"`), which
builds a `String`. This is declined on purpose: see `docs/DECLINED.md`, *A plain string
literal is not converted to `String`*.

## The string macros have types

`format` is a `String`, and `concat` and `stringify` are `&'static str`, so a function
whose result is one of them needs no signature.

{{#include ../../../examples/macro_types.vlt.md:2:}}

## No string sigils

Deliberate. A surface that grows a sigil per string flavour becomes
unreadable, and every flavour Rust has is reachable by a literal kind instead.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 11, *Strings*.
