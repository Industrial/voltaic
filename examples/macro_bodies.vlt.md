# Macro bodies in Rust

`name! { … }`, `name!( … )`, `name![ … ]`, and an indented block under a bare `name!` at
the end of a line, pass their body through as Rust. A macro whose input is not a Voltaic
expression, such as a pattern, an item or a DSL like `rsx!`, is reachable this way without
the inline-Rust hatch. Inside a body nothing is Voltaic: `--`, `~` and `{…}` mean what
Rust says they mean, and a `//` comment is a Rust comment that reaches the `.vrs`.

```voltaic
main : ()
main =
  -- The bracket kind is preserved: `vec![…]`, `matches!(…)`, `format! {…}`.
  sizes = vec![1, 2, 3]
  ready  = matches!(Some(3), Some(n) if n > 2)
  braced = format! { "{}{}", 4, 5 }
  n      = sizes.len ()
  m      = braced.len ()
  println! \-> "{n} {ready} {m}"

  -- An item, which `\->` cannot carry because an argument is an expression.
  thread_local! { static MODE: std::cell::Cell<u8> = const { std::cell::Cell::new(7) }; }
  mode = MODE.get ()
  println! \-> "{mode}"

  -- The indented form becomes `format! { … }`, its comment kept.
  indented = format!
    // a Rust comment inside the body
    "{}-{}",
    6,
    7
  k = indented.len ()
  println! \-> "{k}"
  ()
```
