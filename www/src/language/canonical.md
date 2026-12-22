# Canonical forms

Voltaic has one spelling for each thing, and `voltaic fmt` produces it.

```voltaic
{{#include ../../../examples/draw_condition.vlt}}
```

## What canonical means here

Where the surface admits two spellings of the same construct, one is canonical
and the formatter rewrites the other into it. Parenless application is
canonical: `scaled (n)` is rewritten to `scaled n`.

What the formatter deliberately does **not** decide is which of two *equally
valid* constructs you meant. Method-call direction is left as written — both
`xs.len ()` and `.len xs` survive `fmt` — and so is the spelling of a unit,
`m/s²` or `m/s^2`. Those are choices about what a line says, not about how it
is laid out, and a formatter that rewrote them would be editing rather than
formatting.

What it does rewrite, because the two spellings mean exactly the same thing:
`count := count + 1` becomes `count += 1`, `add 1 (twice n)` becomes
`add 1 $ twice n`, a type is printed juxtaposed (`Vec i32`), and blank lines
between items are its decision, not yours.

This is not a style preference with a tool attached. A language with two
spellings has two things to read, two things to search for, and two things for
a reviewer to argue about.

## The formatter is in the gate

`voltaic fmt` existed for a long time in no gate at all — `treefmt` has no
`.vlt` formatter and the only `fmt --check` among the build tasks was Rust's.
The result was 50 of 53 files in one crate non-canonical, and a formatter bug
that **deleted a member's visibility** surviving unnoticed.

It is now `moon run :vlt-format-check`, and it is the *check* rather than the
write, placed beside the lint. A gate that rewrites the source it is grading
cannot fail.

## The generated Rust is canonical too

The `.vrs` is laid out the way rustfmt would lay it out, and
`generated_rust_is_rustfmt_clean` checks every example. Long method chains go one
link per line, and a format macro's plain arguments share a line after the format
string:

```voltaic
{{#include ../../../examples/rustfmt_shapes.vlt}}
```

## A larger worked example

```voltaic
{{#include ../../../examples/phase1.vlt}}
```

That file is the repository's phase-one example and has a recorded `.stdout`
beside it, so what it prints is asserted rather than described.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 16, *Canonical forms*.
