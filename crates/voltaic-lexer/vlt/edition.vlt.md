# Editions

An edition names one frozen surface of the language. `4.0` is the surface 4.0.0 froze, and
every later edition is named after the minor release that shipped it, so the name tells a
reader the oldest voltaic that reads the file. A file states its edition with
`@!voltaic::edition "4.0"` before its first item, a crate states a default for its files in
`Cargo.toml` under `[package.metadata.voltaic]`, and a file that states neither is `4.0`.
[Doc 143 §3](<../../../docs/143 - The Workspace and the Freeze.md>)
is the design and [`docs/STABILITY.md`](<../../../docs/STABILITY.md>) the promise it keeps.

`Edition` is every edition this compiler reads. `name` spells one, `Edition.from_name`
reads a name back, and `is_shipped` is false for `Test`, the edition that exists only so the
compiler's own tests can exercise the dispatch before a real second edition does. A parser
accepts `Test` only when `VOLTAIC_TEST_EDITION=1` is set.

`reserved` is an edition's keyword table, written as what it reserves on top of `4.0`'s
[`Keyword`](keyword.vlt.md) list. An edition may differ from the one before it in exactly
three places: this table, a parser branch registered in
[the parser's edition page](../../voltaic-parser/vlt/edition.vlt.md), and a lowering
registered in the same page. `every_edition_difference_is_registered` in `voltaic-cli`'s
tests holds the code to that, by refusing a named edition anywhere else.

```voltaic
@!voltaic::propagate

@derive Debug Clone Copy PartialEq Eq PartialOrd Ord Hash
pub data Edition
  = FourZero
  | Test

  pub name : Self -> &'static str
  name =
    | it is FourZero = "4.0"
    | it is Test     = "test"

  pub reserved : Self -> &'static [&'static str]
  reserved =
    | it is FourZero = &[]
    | it is Test     = &["probe"]

  pub is_shipped : Self -> bool
  is_shipped =
    | it is FourZero = true
    | it is Test     = false

pub Edition.from_name : &str -> Option Self
Edition.from_name "4.0"  = Some FourZero
Edition.from_name "test" = Some Test
Edition.from_name _      = None

pub DEFAULT_EDITION : Edition = Edition.FourZero
pub NEWEST_EDITION : Edition = Edition.FourZero
pub EDITIONS : &[Edition] = &[Edition.FourZero, Edition.Test]
pub TEST_EDITION_VARIABLE : &str = "VOLTAIC_TEST_EDITION"

test "every edition round trips its name"
  mut it = EDITIONS.iter!
  loop
    Some edition = it.next () else break
    assert_eq (Edition.from_name edition.name!) (Some $ *edition)

test "an unwritten edition is the frozen one, and it is the newest shipped"
  assert_eq DEFAULT_EDITION.name! "4.0"
  assert $ NEWEST_EDITION.is_shipped!
  assert $ not Edition.Test.is_shipped!

test "4.0 reserves nothing beyond its keyword list"
  assert $ Edition.FourZero.reserved!.is_empty!

test "the test edition reserves a word 4.0 leaves free"
  assert $ Edition.Test.reserved!.contains (&"probe")
  assert $ (crate.Keyword.from_text "probe").is_none!

test "no other name is an edition"
  assert_eq (Edition.from_name "4.7") None
  assert_eq (Edition.from_name "2024") None
  assert_eq (Edition.from_name "") None
  assert_eq (Edition.from_name "TEST") None
```
