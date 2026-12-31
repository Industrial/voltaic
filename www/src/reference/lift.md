# Lifting Rust

`voltaic lift` turns a Rust file into Voltaic. It is how an existing crate starts
moving: the `.rs` you have and the `.vlt` you get are two views of one program.

```text
$ voltaic lift src/shapes.rs --out src/shapes.vlt
lift: 5 item(s), 1 kept whole in `rust` blocks, 2 kept in all
warning[VLT0197]: src/shapes.rs:6:1: kept trait Shape in a `rust` block: `trait Shape` has no lifted form yet
warning[VLT0197]: src/shapes.rs:17:3: kept statement in a `rust` block: a turbofish has no lifted form: Voltaic pins the type with an ascription instead
lift: the lifted file builds to the same Rust
$ voltaic migrate src/shapes.vlt
```

Without `--out` the Voltaic goes to standard output and the report to standard
error.

**`lift` still writes the Voltaic 3 spelling**: `::` paths, `f ()` for a call with
no arguments, `println! \-> …` for a macro call. Voltaic 4 refuses those with
`VLT0118`, so a lifted file is not finished until `voltaic migrate` has respelled
it, which is the second command above. The migrator holds each of its rewrites to
the same Rust in the same way `lift` does (see [Migrating to
Voltaic 4](https://github.com/Industrial/voltaic/blob/main/docs/MIGRATION.md)). The
samples on this page show the file after both commands.

## The guarantee

The lifted file is built, in process, exactly as `voltaic build` would build it.
Every item of your Rust must then equal an item of the generated Rust, token for
token. Layout and `//` comments are not compared. So the last line of the report
is a fact about the file, not a hope:

- `the lifted file builds to the same Rust` means the `.vlt` is your program.
- `VLT0198` means it is not, and says how many items differ. `--check` turns
  that into a failing exit status.

Nothing is dropped. What `lift` cannot write in Voltaic stays in a `rust` block,
verbatim, and each one is reported as `VLT0197` with its line, its column and
the reason. A file that is not Rust at all is `VLT0199`.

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

instance given <T: Clone, U> (Pair T U)
  pub left : &Self -> T
  left it = it.first.clone!

instance std.fmt.Display Holder
  fmt : &Self -> &mut std.fmt.Formatter '_ -> std.fmt.Result
  fmt it f =
    count = it.items.len!
    write!(f, "holder of {count}")

pub largest : given <'a, T> &'a [T] -> &'a T where T: PartialOrd
largest xs = &xs[0]
```

The two `instance` blocks and the `given <…>` binders are spellings Voltaic 4
retires (#523) but still builds. On this file `voltaic migrate`'s `headers`
rewrite refuses at the `Pair` block, because moving `T: Clone` out of the `impl`
header changes the Rust, so it leaves both blocks as they are and keeps the
rewrites before it. In a file whose only instance is the `Display` one, it moves
the block under `data Holder`, but writes the class as `std::fmt::Display`; respell
that path `std.fmt.Display` by hand.

- Functions, with `pub`, `const`, `async` and `unsafe`, attributes and `///`
  comments.
- Structs and enums that derive something, as `data`. A plain type parameter
  becomes a lowercase name.
- Inherent impls, as members under their `data`. Trait impls and generic impls,
  as `instance` blocks.
- Generic functions. The parameter list goes into `given <…>` and the predicates
  into a trailing `where`, both exactly as you wrote them.
- `use`, `const` and `type` items.
- `let`, assignment, `if`, `match`, `loop`, `while` and `for`; calls, method
  calls, closures, struct literals, `?`, casts and macro calls on one line.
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
a macro call over several lines, and a comment in the middle of a statement.

A statement is also kept when its lifted form does not build, or builds to
different Rust. `lift` finds those itself, by building, and tells you which.

## `--idiomatic`

By default the lift is literal: a `?` stays a `?`. With `--idiomatic`, three
shapes are rewritten into what you would have written in Voltaic.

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
import std.num.ParseIntError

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
