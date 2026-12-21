# TypeScript declarations

`voltaic ts` prints TypeScript types and guards for the `data`, `type` and
`const` declarations of a `.vlt` file. The types describe the JSON that serde's
default encoding writes for the Rust `voltaic build` emits, so a browser client
shares a server's contracts from one source.

```text
$ voltaic ts src/contract.vlt --out web/src/contract.ts
ts: 3 printed, 1 not printed
  not printed: fn total: a function is not printed: the TypeScript backend prints types and schemas only
$ tsc --strict --noEmit web/src/contract.ts
```

The TypeScript goes to standard output, or to `--out`. The summary goes to
standard error, and the same reasons are comments at the end of the file.

## What it prints

For this source:

```text
pub data Point
  pub x f64
  pub y f64

pub data Shape
  = Dot
  | Circle f64
  | Segment Point Point

pub data Page
  pub items (Vec a)
  pub next  (Option u32)
```

it prints a type and a guard for each declaration:

```ts
export type Point = {
  x: number;
  y: number;
};

export function isPoint(value: unknown): value is Point { … }

export type Shape =
  | "Dot"
  | { Circle: number }
  | { Segment: [Point, Point] };

export function isShape(value: unknown): value is Shape { … }

export type Page<A> = {
  items: Array<A>;
  next: number | null;
};

export function isPage<A>(value: unknown, __vlt_A: (value: unknown) => boolean): value is Page<A> { … }
```

A guard checks a decoded value against the encoding: `isPoint(JSON.parse(text))`
is true exactly when `text` is JSON that serde would decode to a `Point`. The
guard of a generic type takes one guard per type parameter, so a `Page Point`
is checked with `isPage(value, isPoint)`.

The output is plain TypeScript. It imports nothing: a small guard prelude is
copied into every file, with names that start `__vlt_` and are not exported.
It needs ES2015.

## The encoding

One encoding: serde's default, externally tagged JSON, which is what
`@derive Serialize Deserialize` gives with no `@serde` attribute.

| Voltaic | TypeScript | JSON |
|---|---|---|
| `data` with named fields | `{ x: number; y: number }` | an object |
| `data` with one positional field | the field's type | the bare value |
| `data` with several positional fields | `[A, B]` | an array |
| `data T = T` | `null` | `null` |
| a ranged `data Percent = 0..=100` | `number`, and a guard that checks the range | the integer |
| a variant with no fields | `"Low"` | the name as a string |
| a variant with one field | `{ Circle: number }` | an object with one key |
| a variant with several fields | `{ Segment: [Point, Point] }` | one key, an array |
| a variant with named fields | `{ Rect: { wide: number; tall: number } }` | one key, an object |
| a generic `data` or `type` | a generic type; the guard takes a guard per parameter | the same shapes |
| `const` with a literal value | `export const NAME: T = value;` | |
| the integer and float types | `number` | a number |
| `bool`, `String`, `&str`, `char`, `()` | `boolean`, `string`, `string`, `string`, `null` | |
| `Option<T>` | `T \| null` | `null` or the value |
| `Vec<T>`, `[T]` | `Array<T>` | an array |
| `BTreeMap<String, V>`, `HashMap<String, V>` | `{ [key: string]: V }` | an object |
| `(A, B)` | `[A, B]` | an array |
| `Box<T>`, `&T` | `T` | the value |

**Integers are checked to be safe.** `JSON.parse` rounds an integer above
2⁵³ − 1, so an integer's guard requires `Number.isSafeInteger` and the type's
bounds. A `u64` above that range is rejected, not accepted as a different
number.

## What it leaves out

A declaration outside this fragment is listed with its reason and skipped. The
rest of the file is still printed, and a type that names a skipped type is
skipped with it, so nothing printed refers to something absent.

| Declaration | Reason |
|---|---|
| a function, an instance, a class, an `errors` declaration | types and schemas only |
| a `data` with a lifetime or a phantom parameter, or a field over a type constructor | no JSON shape of its own |
| a refined `data` | its guard would need the predicate |
| a `union` | serde does not derive for one |
| a `data` or field with a `@serde` attribute | it changes the encoding |
| `Option<Option<T>>` | serde writes `Some(None)` and `None` both as `null` |
| a map whose key is not `String` | serde_json writes other keys as strings |
| `[T; N]`, `&mut T`, a function or trait-object type | no stable JSON shape |
| a `const` whose value is not a literal | it would need an expression printer |

## What checks it

`voltaic ts` does no type checking: `tsc --strict` is the checker, as rustc is
for the Rust. Function bodies are never printed, with or without effects. The
repository's gate compiles one contract both ways and sends values across:
serde encodes with the generated Rust and the generated guards accept every
value, then TypeScript encodes values typed by the generated types and serde
decodes each one to the same Rust value. `docs/TYPESCRIPT.md` in the repository
has the charter note and the full account.
