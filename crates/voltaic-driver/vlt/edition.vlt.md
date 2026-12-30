# A file's edition

A file is read in the edition its own `@!voltaic.edition "…"` marker states, else in its
crate's default, else in `4.0`. The crate's default is written in its `Cargo.toml`:

```toml
[package.metadata.voltaic]
edition = "4.0"
```

`manifest_edition` finds the nearest `Cargo.toml` above a source that has a `[package]`
table and reads that key, answering `None` when there is no manifest, no table or no key. A
single-file program has no manifest and uses the marker. `parse_at` parses a source in its
edition, and is what the driver's paths through a crate call in place of
`voltaic_parser.parse_source`, refusing each 3.x spelling Voltaic 4 retired
([`retired`](retired.vlt.md)); `parse_at_accepting` parses the same way and reads those
spellings, for a sidecar written while `voltaic migrate` still has 3.x on disk. `edition_key` is the manifest's part of a cache key, empty
when the manifest states nothing so no existing key moves. An edition the manifest names that this voltaic does not read
is `VLT0152`, reported at the top of the file it governs, since the manifest has no span of
its own here. [Doc 143 §3.2](<../../../docs/143 - The Workspace and the Freeze.md>) is the
design.

```voltaic
import voltaic_lexer.{DEFAULT_EDITION, Edition}
import voltaic_parser.{ParseFailure, edition_named, parse_in_seeded}

pub manifest_edition : &Path -> Option String
manifest_edition source = 'done
  start = source.canonicalize!.unwrap_or_else (_ -> source.to_path_buf!)
  it = start.ancestors!.skip 1
  loop
    Some dir = it.next! else break
    text = (std.fs.read_to_string $ dir.join "Cargo.toml").unwrap_or_default!
    | text.lines!.any (l -> l.trim! == "[package]") =
      break 'done ~metadata_edition $ &text
  None

pub metadata_edition : &str -> Option String
metadata_edition manifest = 'done
  inside = false
  it = manifest.lines!
  loop
    Some line = it.next! else break
    trimmed = line.trim!
    | trimmed.starts_with '['                  =
      inside = trimmed == "[package.metadata.voltaic]"
    | inside and trimmed.starts_with "edition" =
      rest = trimmed["edition".len!..trimmed.len!].trim_start!
      | rest.strip_prefix '=' is Some value =
        break 'done Some $ (value.trim!.trim_matches '"').to_string!
  None

pub crate_edition : &Path -> Result Edition ParseFailure
crate_edition source =
  | manifest_edition source is Some named = (edition_named (&named) (0, 0)).map_err (error -> ParseFailure.Parse $ vec error)
  | _                                     = Ok DEFAULT_EDITION

pub edition_key : &Path -> String
edition_key source = (manifest_edition source).map_or_else String.new (named -> format "edition {named}\n")

pub parse_at : &Path -> &str -> Result Program ParseFailure
parse_at source text =
  program = parse_at_accepting source text
  refused = crate.retired.retired (&program) text
  | refused.is_empty! = Ok program
  | _                 = Err $ ParseFailure.Parse refused

pub parse_at_accepting : &Path -> &str -> Result Program ParseFailure
parse_at_accepting source text =
  fallback = crate_edition source
  seeds    = crate.units.seeds_for source text
  ~parse_in_seeded text fallback seeds.as_slice!

test "the metadata table's edition is read, and no other table's"
  assert_eq (metadata_edition "[package]\nname = \"a\"\nedition = \"2024\"\n\n[package.metadata.voltaic]\nedition = \"test\"\n") (Some "test".to_string!)
  assert_eq (metadata_edition "[package]\nname = \"a\"\nedition = \"2024\"\n") None
  assert_eq (metadata_edition "[package.metadata.voltaic]\neditions = 1\n") None
```
