# Stability and editions

Voltaic 4.0 froze the surface. For every 4.x release:

- a file that parses keeps parsing, in the same edition;
- a program that builds keeps building and does the same thing;
- a diagnostic code keeps its meaning and is never reassigned;
- the interface file stays at major version 1.

The Rust a program generates is **not** frozen: its bytes may change in any release, as
long as it does the same thing.

A later change to the surface is a new **edition**, not a major release, and every 4.x
compiler reads every edition 4.x has shipped. A file states its edition before its first
item:

```text
@!voltaic.edition "4.0"
```

or a crate states a default for all its files in `Cargo.toml`:

```toml
[package.metadata.voltaic]
edition = "4.0"
```

A file's own marker wins over its crate's default. Writing neither means `4.0`, forever, so
no 4.0 file ever needs a marker. An edition is named after the release that introduced it,
and one this compiler does not read is `VLT0152`.

Voltaic 3 is not an edition: a 3.x file moves to 4.0 with `voltaic migrate`. The full policy
is [`docs/STABILITY.md`](https://github.com/Industrial/voltaic/blob/main/docs/STABILITY.md).
