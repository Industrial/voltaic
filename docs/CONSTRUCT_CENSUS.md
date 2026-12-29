# Construct census

**Generated** by `crates/voltaic-cli/tests/construct_coverage/census.rs`. A measurement,
not a gate: nothing here is asserted, and the budget it informs is enforced later.

```bash
VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test construct_coverage census -- --nocapture
```

A **construct** is a reachable row of `docs/GRAMMAR.md` (`SUGARED` or `PASSTHROUGH`), and
its **witness** is the one `construct_coverage.rs` already uses to demand an example: a
pattern over the lexer's tokens, or a shape predicate. A cell is the **number of source files**
in the corpus where the witness holds, not the number of occurrences. The third corpus is the
nixos-dotfiles Voltaic tools (`~/.dotfiles/rust/tools`, read only); it is absent where that
directory is, and its column then reads `n/a`. Files that fail to lex are counted in the
corpus size and not in any cell.

| Corpus | Source files | Lexed |
|---|---:|---:|
| compiler's own source | 305 | 305 |
| examples | 102 | 102 |
| nixos-dotfiles | 252 | 189 |

| Construct | compiler's own source | examples | nixos-dotfiles |
|---|---:|---:|---:|
| Integer, float, bool literals | 0 | 1 | 11 |
| String literals, escapes | 276 | 102 | 188 |
| String interpolation | 223 | 99 | 181 |
| Raw strings r"…", r#"…"# | 1 | 3 | 1 |
| Byte and byte-string literals | 0 | 1 | 1 |
| C-string literals c"…" | 0 | 2 | 0 |
| Char literals | 184 | 3 | 60 |
| Multi-line strings """…""" | 11 | 7 | 34 |
| Identifiers | 305 | 102 | 189 |
| Raw identifiers r#type | 86 | 1 | 0 |
| Line and block comments | 0 | 1 | 0 |
| Doc comments | 305 | 102 | 0 |
| Functions | 255 | 101 | 174 |
| const fn | 0 | 2 | 0 |
| async fn | 2 | 2 | 6 |
| unsafe fn | 0 | 2 | 0 |
| extern "C" fn (export) | 0 | 2 | 0 |
| Structs (braced) | 0 | 0 | 0 |
| Tuple structs | 1 | 5 | 20 |
| Unit structs | 3 | 2 | 4 |
| Enums, variants, discriminants | 46 | 5 | 33 |
| Unions | 0 | 1 | 2 |
| Typestate: state-indexed types | 0 | 1 | 0 |
| Open records | 0 | 1 | 0 |
| Data over a type constructor | 0 | 1 | 0 |
| Type aliases | 14 | 4 | 26 |
| Generic type aliases | 0 | 2 | 0 |
| A prefix operator after a callee | 26 | 1 | 13 |
| A bare nullary name is a call | 287 | 96 | 189 |
| A list after a leading-dot method | 55 | 0 | 29 |
| const items | 46 | 8 | 115 |
| static items | 4 | 1 | 0 |
| Traits | 5 | 9 | 18 |
| unsafe trait | 0 | 1 | 0 |
| Generic traits | 0 | 2 | 0 |
| Impls, inherent and trait | 28 | 7 | 38 |
| unsafe impl | 0 | 1 | 0 |
| Two impls of one trait for one type | 0 | 1 | 3 |
| Items in a function body | 0 | 1 | 0 |
| Visibility modifiers | 183 | 2 | 0 |
| Turbofish x.parse::<T>() | 128 | 3 | 1 |
| A block's value | 0 | 1 | 2 |
| let … else | 32 | 1 | 0 |
| Modules, inline and nested | 18 | 2 | 0 |
| use declarations, groups, globs, aliases | 0 | 1 | 0 |
| extern blocks | 0 | 3 | 0 |
| Attributes, inner and outer | 135 | 2 | 0 |
| The voltaic::lowering attribute | 0 | 1 | 0 |
| The voltaic::export attribute | 0 | 0 | 0 |
| The voltaic::provide attribute | 0 | 0 | 0 |
| A typed hole, ?name | 0 | 1 | 0 |
| The lazy attribute | 0 | 2 | 0 |
| A hole in a written signature, _ | 0 | 0 | 0 |
| Paths and generic arguments | 0 | 3 | 57 |
| References, &mut | 195 | 4 | 47 |
| Raw pointers | 0 | 1 | 0 |
| Tuples | 165 | 8 | 112 |
| Arrays and slices | 2 | 6 | 8 |
| Trait objects dyn Trait | 7 | 2 | 25 |
| impl Trait, argument and return | 5 | 6 | 1 |
| Function pointers and Fn bounds | 5 | 6 | 12 |
| Lifetimes | 56 | 22 | 34 |
| Generic parameters and bounds | 2 | 5 | 2 |
| where clauses | 2 | 6 | 2 |
| do .method — the named bind | 1 | 1 | 0 |
| Plain do — do-notation over a specialised class | 0 | 1 | 0 |
| The composed selector, (.a.b.c) | 0 | 1 | 0 |
| Parallel comprehension par [...] | 0 | 1 | 0 |
| Borrow, mutable borrow and clone at a use | 0 | 1 | 0 |
| Receiver patterns | 14 | 3 | 35 |
| as casts | 14 | 6 | 6 |
| A pattern test as a value, e is P | 3 | 1 | 0 |
| ref and ref mut | 0 | 1 | 0 |
| \| or-patterns | 0 | 0 | 0 |
| Raw borrows &raw const, &raw mut | 0 | 2 | 0 |
| Units of measure | 0 | 1 | 0 |
| Ranged integers | 0 | 1 | 0 |
| A bare constructor as a clause's whole pattern | 19 | 17 | 56 |
| Parameter names of a multi-equation function | 0 | 1 | 0 |
| The application hole, _ | 0 | 1 | 0 |
| A method awaiting its receiver | 0 | 1 | 0 |
| Assignment to _ | 0 | 1 | 4 |
| Blanket impls | 0 | 2 | 0 |
| Higher-kinded classes | 0 | 1 | 0 |
| Instances over a type constructor, instance C (T a) | 0 | 1 | 0 |
| The verbatim binder, given <…> | 0 | 2 | 59 |
| A bound whose trait has type arguments | 0 | 1 | 18 |
| A projection predicate | 0 | 1 | 0 |
| A relaxed bound ?Sized | 0 | 1 | 0 |
| A bound between two lifetimes | 0 | 1 | 0 |
| Const generic parameters | 0 | 1 | 0 |
| Higher-ranked bounds for<'a> | 0 | 1 | 0 |
| The receiver, marked in a type | 62 | 9 | 26 |
| Associated functions | 4 | 2 | 6 |
| Associated types and constants | 0 | 1 | 0 |
| Operators and precedence | 0 | 1 | 0 |
| Boolean words and or not | 118 | 0 | 0 |
| Chained comparisons | 0 | 0 | 0 |
| Method calls, field access | 0 | 0 | 0 |
| Function calls | 7 | 6 | 13 |
| Argument labels | 3 | 1 | 0 |
| Indexing | 3 | 1 | 3 |
| Tuple indexing .0 | 226 | 8 | 92 |
| Ranges | 3 | 3 | 3 |
| Struct and record literals | 37 | 1 | 30 |
| Record update with a base | 0 | 0 | 0 |
| Array literals and repeats | 0 | 3 | 2 |
| Closures | 60 | 13 | 171 |
| move closures | 6 | 1 | 59 |
| Blocks as expressions | 191 | 7 | 46 |
| async blocks | 0 | 1 | 0 |
| unsafe blocks | 0 | 3 | 2 |
| ? operator | 127 | 6 | 113 |
| .await | 3 | 4 | 6 |
| Macro invocations | 67 | 95 | 169 |
| Macro invocation with a non-expression argument | 1 | 7 | 73 |
| Nested fn items | 0 | 1 | 0 |
| Inline Rust | 11 | 6 | 36 |
| Literal and wildcard patterns | 1 | 2 | 1 |
| Identifier and binding patterns | 262 | 23 | 142 |
| @ bindings | 0 | 4 | 0 |
| Struct and record patterns | 25 | 1 | 0 |
| Tuple patterns | 65 | 1 | 85 |
| Slice patterns, with .. | 0 | 1 | 0 |
| Binary patterns | 0 | 4 | 0 |
| Binary construction | 0 | 1 | 0 |
| Range patterns | 1 | 1 | 0 |
| let bindings, let mut | 145 | 17 | 94 |
| Assignment | 0 | 1 | 0 |
| Compound assignment | 0 | 1 | 0 |
| Shadowing | 229 | 19 | 156 |
| if / else | 252 | 21 | 120 |
| if let | 197 | 11 | 101 |
| let chains | 4 | 1 | 1 |
| while, while let | 10 | 1 | 39 |
| loop | 259 | 9 | 97 |
| for | 250 | 3 | 93 |
| break, continue, with value | 0 | 1 | 0 |
| Labelled loops and blocks | 0 | 1 | 0 |
| match | 38 | 1 | 60 |
| Guards | 38 | 8 | 19 |
| return | 249 | 6 | 43 |
| std and crate paths | 50 | 18 | 152 |
| Error types and conversions | 0 | 3 | 26 |
| Tests | 114 | 2 | 161 |
| User-declared effects | 0 | 1 | 1 |
| One-shot effects and resume | 0 | 0 | 0 |
| Refined parameters | 0 | 0 | 0 |
| Refined types at the boundary | 0 | 0 | 0 |
| Refinement measures | 0 | 0 | 0 |
| Postconditions | 0 | 0 | 0 |
