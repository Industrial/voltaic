# 105 — Plan 107: Inferred error unions

Industrial/voltaic#140. A function with no written error type that fails in several ways
gets one generated error `enum`, with a variant per failure, a `From` impl per member so `?`
works unchanged at every call site, and `Display` and `std::error::Error` impls. The idea is
Zig's inferred error sets; Rust's own answer is a hand-written wrapper enum and its `From`
impls, or a `thiserror` dependency, and this row writes them instead.

## 1. Rulings this plan implements

| Date | Ruling | Where it lands |
|---|---|---|
| 2026-12-12, triage 1 | The union is emitted whenever **no** error type is written. #45's diagnostic applies only to a **declared** type that lacks a `From`, so the two never overlap | §2, §6 |
| 2026-12-12, triage 2 | One enum per function, `<FnName>Error`, variants named after their member types; no sharing in v1 | §3 |
| 2026-12-12, triage 3 | A callee's union is one member of the caller's union (`Load(LoadError)`), not flattened | §4 |
| 2026-12-12, triage 4 | A function whose `fail` row holds an effect variable gets no union in v1; its error stays generic | §2 |

## 2. When a function gets one

```voltaic
load text =
  present = (nonblank text)?
  n       = (number (&present))?
  m       = (bounded n)?
  Ok $ m * 2
```

`load` writes no signature. Lattice types its body as `Result<u16, ?e>`: the `Ok` fixes the
value, and nothing fixes the error. Its `fail` row is what its `?` sites can raise, here
`fail ParseError + fail RangeError + fail std::num::ParseIntError`. A definition gets a
union when all of these hold:

- it has no written return type, and is a free function (not an instance member);
- its inferred return type is a `Result` whose error is still unconstrained, so a body that
  writes `Err "x".to_string ()` has its error from that and gets no union;
- its row's `fail` members are all concrete types and its row holds no effect variable
  (ruling 4).

With two or more members the error becomes the generated `LoadError`. With exactly one, the
error is that member's own type and no enum is made: `checked n = Ok $ (bounded n)? + 1` is
`u16 -> Result<u16, RangeError>`. A one-variant wrapper would be boilerplate in the `.vrs`
for no gain, and a second failure changes the signature either way.

### 2.1 What reaches the row

Before this row a `?` discharged its operand's failure from the row, which was right for
generation 1's `try` block. `try` is retired, so a `?` returns from the function, and in a
definition with no written return type the row now keeps what each `?` raises
(`infer_row::tried_row`). A binding, a `case` scrutinee or a pattern condition still
discharges the value it consumes, but not what a `?` inside it already propagated.

A definition **with** a written return type is unchanged: its row is its declared error, and
the `?` sites convert into it. This kept every sidecar in the compiler's own source
byte-identical.

### 2.2 Typing `?`

Lattice used to give `e?` a fresh hole and skip `e`. It now walks `e` and requires, through
two `Payload` obligations, that `e?` is the `Ok` payload when `e` is a `Result` and the `Some`
payload when it is an `Option`. `Ok` and `Err` are now known constructors outside the
higher-kinded mode too, which is what types `Ok $ m * 2`, except in a file that opens with
`@!voltaic::propagate`: there a bare fallible call's value is its payload, which Lattice does
not model, and knowing `Ok` made eight written signatures in the compiler disagree with the
inferred ones (`Result<Result<Expr, ParseError>, ?>`). Their scheme quantifies variables
outside the store's range, so no other hole is renumbered. `Some` and `None` stay as they
were: giving them schemes everywhere exposed a reference-precision gap in member receivers
(a `Some block` bound from `&self` typed as `Option<Block>`), which is out of this row.

## 3. Naming

`<FnName>Error`, the function's name in PascalCase: `load` is `LoadError`, `read_config`
is `ReadConfigError`. A variant is its member type's last path segment with a trailing
`Error` removed: `ParseError` is `Parse`, `std::num::ParseIntError` is `ParseInt`, `String`
stays `String`. Variants are in the row's order, which is sorted by type, so they do not
move when the body is reordered.

No union is generated, and the error stays unresolved (`VLT0128`), when:

- the file already declares a type of that name;
- a member's own name is the union's name;
- two members would give the same variant name, or a member is not a named type (`&str`).

The enum is emitted through the `errors` emitter (`ErrorsDecl` with `inferred = true`),
`#[derive(Debug)]`, with each variant's `Display` writing its member's `Display`. It has no
`use LoadError::*` import, unlike a declared error type: nothing constructs its variants by
name, and a glob would shadow `String` with a variant of that name.

Every name in the generated code is the program's own or under `std::`, as the
no-implied-dependency rule requires. A member type with no `Display` impl, such as a plain
record, is rustc's error against the generated impl; an error `data` with messages
(doc 86 §4.4) has one.

## 4. Nesting

When Lattice raises rows, a definition with a union presents its row to its callers with
the members replaced by the union: `load` is `fail LoadError` from where `total` stands. So

```voltaic
total text n =
  a = (load text)?
  b = (bounded n)?
  Ok $ a + b
```

is `Result<u16, TotalError>` with `Load(LoadError)` and `Range(RangeError)`. Flattening
would reorder `total`'s variants whenever `load` changed, which `--semver` would report as
breaking for `total` too. Unions are found by a fixed point (`generate::unite`): rows raised,
unions found, rows raised again with the unions presented, until the set stops changing. A
caller of a union-bearing function sees its type only once the error is bound, so the
global rounds run again while a round binds a new union.

## 5. The sidecar and `--semver`

The sidecar line names the union and keeps its members in the row:

```
load : &str -> Result<u16, LoadError> ! fail ParseError + fail RangeError + fail std::num::ParseIntError @ text shared
```

A new failure source grows the row, and `voltaic sig --semver` already reports a grown row
as `narrowed`, so it is breaking although the type text is unchanged
(`crates/voltaic-cli/tests/semver/union_member.vlt.md`).

## 6. Not in this row

- **A declared error type missing a member.** Ruling 1 gives this to #45: a declared
  `Result<_, ParseError>` whose body `?`s a `RangeError` is still rustc's `E0277` on that `?`,
  reported against the `.vlt`, until #45 can answer "does a `From` exist?".
- **Implicit propagation.** A file with `@!voltaic::propagate` gets no unions: Lattice does
  not know `Ok` there (§2.2), so the return type stays unresolved and `VLT0128` asks for the
  signature, as before. Making it work needs Lattice to model bare propagation.
- **Instance members and nested modules.** Only top-level free functions get a union.
- **Across files.** A row does not carry `fail` from an imported function, so a caller in
  another file sees no member for it, and the missing `From` is rustc's error.
- **Sharing.** Equal unions are separate enums (ruling 2).

## 7. Evidence

- `examples/error_union.vlt.md`, its golden `tests/golden/error_union.vrs` and `.stdout`: three
  failures, one union with three variants, a single-member function and a nested union,
  compiled and run.
- `crates/voltaic-cli/tests/error_union.rs`: the example's generated Rust against the
  hand-written twin `tests/error_union/twin.rs`.
- `crates/voltaic-lattice/tests/rows.rs` with `tests/rows/error_unions.vlt`: the row, the
  nesting, the naming, a written type respected, and ruling 4.
- `crates/voltaic-cli/tests/sidecar.rs`: the `--semver` verdict.
