# TypeScript declarations

`voltaic ts` prints TypeScript types and guards for the `data`, `type` and `const`
declarations of a `.vlt` file. The types describe the JSON that serde's default
encoding writes for the Rust that `voltaic build` emits, so a browser client can share a
server's contracts from the same source. Industrial/voltaic#56 built it, and
`docs/128 - 130 - TypeScript Declarations.md` is the plan.

```bash
voltaic ts crates/app/vlt/contract.vlt --out web/src/contract.ts
tsc --strict --noEmit web/src/contract.ts
```

The output goes to standard output, or to `--out`. A summary goes to standard error:
how many declarations were printed, and one line with a reason for each that was not.
The same reasons are written as comments at the end of the file.

## The charter note

The owner ruled on 2026-12-12 (#56) that TypeScript is admitted **the way `voltaic lean`
was** (`docs/LEAN.md`), and on the same terms:

- **It is a printer over the parser's tree.** It runs before Lattice, beside `build` and
  never instead of it. The Rust that `build` emits is unchanged by this backend, and still
  names nothing outside `core`, `alloc` and `std`.
- **`tsc --strict` is its checker.** The printer does no type checking of its own. If it
  prints something ill-typed, tsc rejects it, as rustc rejects bad Rust and Lean rejects a
  bad model. Voltaic never decides whether a program is correct.
- **It prints types and schemas, and nothing else.** A schema here is the generated
  guard, `isT(value: unknown): value is T`, that checks a decoded value against the
  encoding. Function bodies are **not** printed, with or without effects. Bodies in the
  browser belong to id_effect's wasm route (Industrial/id_effect#133, #134, #137); this
  backend is for the *types* the two sides exchange, which are needed whichever runtime
  the browser uses.
- **It may not grow** a TypeScript runtime library, an import of any package, a second
  encoding chosen per declaration, or function bodies. Each of those is a new ruling, not
  a patch. The output is plain TypeScript with a small guard prelude copied into every
  file, so the compiler's source names no TypeScript library, and the output needs none.
- **Outside the fragment, a declaration is listed and skipped,** as `lean` does. It is
  not a refusal of the module (the ticket's AC 3 said "refused"; the ruling dropped that).
  A declaration that names a skipped type is skipped with it, so nothing printed refers to
  something absent.

## The encoding

One encoding: **serde's default, externally tagged JSON**, the one `#[derive(Serialize,
Deserialize)]` produces with no attributes.

| Voltaic | TypeScript type | JSON serde writes |
|---|---|---|
| `data` with named fields | `{ x: number; y: number }` | an object |
| `data` with one positional field (a newtype) | the field's type | the bare value |
| `data` with several positional fields | `[A, B]` | an array |
| `data T = T` (a unit struct) | `null` | `null` |
| a ranged `data Percent = 0..=100` (#156) | `number`, and a guard that checks the range | the integer |
| a variant with no fields | `"Low"` | the name as a string |
| a variant with one field | `{ Circle: number }` | an object with one key |
| a variant with several fields | `{ Segment: [Point, Point] }` | one key, an array |
| a variant with named fields | `{ Rect: { wide: number; tall: number } }` | one key, an object |
| `type` alias | `export type` | the aliased type's |
| `const` with a literal value | `export const NAME: T = value;` | |
| `u8` … `i64`, `usize`, `isize`, `f32`, `f64` | `number` | a number |
| `bool`, `String`, `&str`, `char`, `()` | `boolean`, `string`, `string`, `string`, `null` | |
| `Option<T>` | `T \| null` | `null` or the value |
| `Vec<T>`, `[T]`, `&[T]` | `Array<T>` | an array |
| `BTreeMap<String, V>`, `HashMap<String, V>` | `{ [key: string]: V }` | an object |
| `(A, B)` | `[A, B]` | an array |
| `Box<T>`, `&T` | `T` | the value |

Every printed type gets a guard, `export function isT(value: unknown): value is T`. The
guards are built from the prelude in `crates/voltaic-ts/prelude/guards.ts`, whose names
carry the `__vlt_` prefix and are not exported.

**Integers are checked to be safe.** An integer's guard requires
`Number.isSafeInteger` and the type's bounds, clamped to ±(2⁵³ − 1). A `u64` above that
still serializes exactly, but `JSON.parse` rounds it, so the guard **rejects** it rather
than accepting a different number. A value that the guard accepts is the value serde
wrote.

The output needs ES2015 (`Number.isSafeInteger`, `Array.from`). `scripts/ts-check.sh`
checks it at `--target es2015`.

## What is not printed, and why

| Declaration | Reason |
|---|---|
| a function, an instance, a class, an `errors` declaration | types and schemas only (the charter note) |
| a generic `data` or alias | its guard would need a guard per parameter; not built yet |
| a refined `data` | its guard would need the predicate, which is an expression |
| a `union` | serde does not derive for one |
| a `data` or field with a `@serde` attribute | it changes the encoding, and the printer reads only the default |
| `Option<Option<T>>` | serde writes `Some(None)` and `None` both as `null` |
| a map whose key is not `String` | serde_json writes other keys as strings, and the guard cannot tell |
| a fixed-size array `[T; N]`, `&mut T`, a function or trait-object type | no stable JSON shape here |
| a `const` whose value is not a literal, or is named like a TypeScript reserved word or a generated guard | it would not print as valid TypeScript, or would collide |

## Checking

| Check | Command | Needs |
|---|---|---|
| The printed text of each fixture | `cargo test -p voltaic-ts` | nothing extra; in the gate |
| The command end to end | `cargo test -p voltaic-cli --test ts_command` | nothing extra; in the gate |
| tsc accepts every golden output, and the guards decode serde-shaped JSON | `moon run :ts-check` | tsc and node; in the push gate and CI |

`:ts-check` compiles `crates/voltaic-ts/tests/golden/*.ts` and
`crates/voltaic-ts/tests/decode/*.check.ts` with `tsc --strict`, then runs each decode
check with node. A decode check feeds the guards JSON written the way serde writes the
matching Rust value, and JSON serde would never write, and fails on a wrong answer. The
devenv shell pins `pkgs.typescript`; CI's `ts` job builds the same package from the
nixpkgs revision in `devenv.lock`. It fails when tsc or node is missing; it does not skip.

**Not done yet: the Rust half of the round trip.** The decode checks' JSON is written by
hand to serde's rules, not produced by serde. The ruling calls for a test crate that
encodes with the generated Rust plus serde and decodes with the guards, and the reverse.
That is the remaining work on #56 (plan §6).
