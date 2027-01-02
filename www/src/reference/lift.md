# Lifting Rust

`voltaic lift` turns a Rust file into Voltaic. It is how an existing crate starts
moving: the `.rs` you have and the `.vlt` you get are two views of one program.
What it writes is Voltaic 4, so the lifted file passes `voltaic check` as it is, with
no `voltaic migrate` step after it.

```text
$ voltaic lift src/shapes.rs --out src/shapes.vlt
lift: 5 item(s), 1 kept whole in `rust` blocks, 2 kept in all
warning[VLT0197]: src/shapes.rs:6:1: kept trait Shape in a `rust` block: `trait Shape` has no lifted form yet
warning[VLT0197]: src/shapes.rs:17:3: kept statement in a `rust` block: a turbofish has no lifted form: Voltaic pins the type with an ascription instead
lift: the lifted file builds to the same Rust
```

Without `--out` the Voltaic goes to standard output and the report to standard
error.

## The guarantee

The lifted file is built, in process, exactly as `voltaic build` would build it,
through the same parser `voltaic check` uses, which refuses every spelling
Voltaic 4 retired. Every item of your Rust must then equal an item of the
generated Rust, token for token. Layout and `//` comments are not compared. So
the last line of the report is a fact about the file, not a hope:

- `the lifted file builds to the same Rust` means the `.vlt` is your program.
- `VLT0198` means it is not, and says how many items differ. `--check` turns
  that into a failing exit status.

Nothing is dropped. What `lift` cannot write in Voltaic stays in a `rust` block,
verbatim, and each one is reported as `VLT0197` with its line, its column and
the reason. A file that is not Rust at all is `VLT0199`.

What Voltaic 4 infers, `lift` leaves out once the file is built: the `mut` on a
binding, a `?` the compiler supplies, `main : ()` and a closing `()`, and a
function's `!` where the call is to a function of the file. Each of those is
`voltaic migrate`'s own rewrite, run on the lifted file and kept only when the
file still builds to the same Rust.

## What lifts

```rust
#[derive(Debug, Clone)]
pub struct Pair<T, U> {
    pub first: T,
    pub second: U,
}

impl<T: Clone, U> Pair<T, U> {
    pub fn left(&self) -> T {
        self.first.clone()
    }
}

#[derive(Debug)]
pub struct Holder {
    items: Vec<u32>,
}
impl std::fmt::Display for Holder {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        let count = self.items.len();
        write!(f, "holder of {count}")
    }
}

pub fn largest<'a, T>(xs: &'a [T]) -> &'a T
where
    T: PartialOrd,
{
    &xs[0]
}
```

becomes

```text
@derive Debug Clone
pub data Pair
  pub first  t
  pub second u

rust
  impl<T: Clone, U> Pair<T, U> {
    pub fn left(&self) -> T {
      self.first.clone()
    }
  }

@derive Debug
pub data Holder
  items (Vec u32)

  std.fmt.Display
    fmt : &Self -> &mut std.fmt.Formatter '_ -> std.fmt.Result
    fmt it f =
      count = it.items.len!
      write f "holder of {count}"

pub largest : given <'a, T> &'a [T] -> &'a T where T: PartialOrd
largest xs = &xs[0]
```

- Functions, with `pub`, `const` and `async`, attributes and `///` comments.
  An `unsafe` function is kept, since Voltaic 4 writes one in a `rust` block.
- Structs and enums that derive something, as `data`. A plain type parameter
  becomes a lowercase name.
- Inherent impls, as members under their `data`. A trait impl for a type of the
  file, as a class block under its `data`. A trait impl for any other type, or
  one with no members, as a top-level class block with no keyword. An impl with
  bounds outside a `data`, or an inherent impl for a type with a lifetime, has
  no Voltaic 4 spelling, since the `instance` header is removed, and is kept as
  Rust.
- Generic functions. The parameter list goes into `given <…>` and the predicates
  into a trailing `where`, both as you wrote them; a bound that names a path
  with `::` keeps its item as Rust.
- `use`, `const` and `type` items, with paths written `a.b.c`.
- `let`, assignment, `if`, `match`, `loop`, `while` and `for`; calls (`f!` with
  no arguments), method calls, closures (`x -> x + 1`), struct literals, `?`,
  casts and macro calls on one line.
- `//` comments between items and between statements.

## What is kept

The unit is as small as it can be: one statement of a function that is otherwise
lifted, or else the whole item.

```text
pub total : &str -> Option i32
total text =
  rust
    let n = text.trim().parse::<i32>().ok()?
  doubled = n * 2
  Some doubled
```

The common reasons are a trait declaration, a module, a `macro_rules!`, a type
with no `#[derive]`, a type with a lifetime parameter, an impl whose head has a
type argument that is more than a name (`impl Add<Vec<T>> for S`), a turbofish,
a macro call over several lines, a `continue` (Voltaic 4 has none), a path from
the crate root (`::name`), and a comment in the middle of a statement.

A statement is also kept when its lifted form does not build, or builds to
different Rust. `lift` finds those itself, by building, and tells you which.

## `--idiomatic`

By default the lift is literal, apart from what Voltaic 4 requires: a `?` the
compiler supplies is deleted, and a `println!` with positional arguments is
written `print` with interpolation. With `--idiomatic`, three shapes are
rewritten into what you would have written in Voltaic.

```rust
pub fn pair(a: &str, b: &str) -> Result<(u32, u32), ParseIntError> {
    let x = a.parse()?;
    let y = b.parse()?;
    Ok((x, y))
}

pub fn doubled(xs: Vec<u32>) -> Vec<u32> {
    let out: Vec<u32> = xs.into_iter().map(|n| n * 2).collect();
    out
}

pub fn describe(xs: &[u32], name: &str) {
    println!("{} has {} items", name.trim(), xs.len());
}
```

```text
pub pair : &str -> &str -> Result (u32, u32) ParseIntError
pair a b = do
  x <- a.parse!
  y <- b.parse!
  Ok (x, y)

pub doubled : Vec u32 -> Vec u32
doubled xs =
  out : Vec u32 = [n * 2 | n in xs]
  out

pub describe : &[u32] -> &str -> ()
describe xs name = print "{(name.trim!)} has {(xs.len!)} items"
```

- **`?` chains become `do`**, in a function that returns `Option` or `Result`
  and whose body is `let` statements and a final value.
- **`into_iter().map(…).collect()` becomes a comprehension**, and the
  `filter_map` form becomes one with a guard.
- **Positional format arguments become interpolation**, in `format!`, `print!`,
  `println!`, `eprint!`, `eprintln!`, `write!` and `writeln!`.

Each rewrite is held to the same guarantee. If a rewritten statement does not
build to the same Rust, `lift` withdraws the rewrite for that statement and
writes it literally. That is why `format!("{}", name)` is left alone: Voltaic
would build `"{(name)}"` to `format!("{name}")`, which is not what you wrote.
It is also why `--idiomatic` cannot be combined with `--unverified`.

A file that gains a `do` block also gains a `Monad` class and two instances at
its top. They describe how `do` binds through `Option` and `Result`, and they
generate no Rust.

## Flags

| Flag | Meaning |
|---|---|
| `--out <file>`, `-o <file>` | write the Voltaic to a file instead of standard output |
| `--idiomatic` | also rewrite `?` chains, comprehensions and format arguments, where the round trip proves them |
| `--check` | exit with an error if the lifted file does not build to the same Rust |
| `--unverified` | write the first literal lift without building it; the result is not checked |
