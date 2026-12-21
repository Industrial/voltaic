# Strings

```voltaic
{{#include ../../../examples/strings.vlt}}
```

## Interpolation

`{expr}` interpolates, in every string literal. A format specification follows
the expression after a ` | ` (a pipe with whitespace on both sides), so
`{x | >8.2}` is width, alignment and precision in Rust's own mini-language
rather than a second one invented here.

```voltaic
{{#include ../../../examples/strings.vlt:20}}
{{#include ../../../examples/strings.vlt:30}}
{{#include ../../../examples/strings.vlt:35}}
```

A literal brace is written doubled, `{{` and `}}`; a lone `}` is literal. A hole
may hold a string of its own.

```voltaic
{{#include ../../../examples/strings.vlt:41}}
{{#include ../../../examples/strings.vlt:46}}
```

Source written with the old `#{x:spec}` spelling is rewritten by
`voltaic migrate --interpolation` (see `docs/MIGRATION.md` section 3.11).

## Literal kinds

Plain, raw, and byte literals, matching Rust's set. A raw literal keeps its
backslashes: `r#"back\slash"#` is eight characters and a backslash is one of
them.

## Fences are verbatim

The triple-quoted form used by the inline-Rust escape hatch emits its body
**undecoded** — a `\n` inside it stays two characters rather than becoming a
newline. That is what makes it usable for embedding Rust that itself contains
string literals.

## A literal is a `&str` until you say otherwise

A plain string literal is a `&str`. Where a `String` is expected, as in `Err "fixed text"` in a
function returning `Result _ String`, Voltaic does not convert it, and rustc reports the
mismatch. Write `Err "fixed text".to_string ()`, or interpolate (`Err "fixed {name}"`), which
builds a `String`. This is declined on purpose: see `docs/DECLINED.md`, *A plain string
literal is not converted to `String`*.

## The string macros have types

`format!` is a `String`, and `concat!` and `stringify!` are `&'static str`, so a function
whose result is one of them needs no signature.

```voltaic
{{#include ../../../examples/macro_types.vlt}}
```

## No sigils beyond `%w`

Deliberate. A surface that grows a sigil per string flavour becomes
unreadable, and every flavour Rust has is reachable by a literal kind instead.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 11, *Strings*.
