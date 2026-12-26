# The probe rewrite

`probe_rename` exists so the framework can be exercised end to end before any real
rewrite is registered: it renames the local `probe_local` to `probe_renamed` wherever the
name is spelled on a code line, and declares that rename, so it is gated by alpha-identity
([doc 142 §2.6](<../../../../docs/142 - 142 - The Turn to Voltaic 4.md#26-tests-batch-2-a-adds>)).
It leaves a comment line alone, as every rewrite must, so a page's prose stays the
author's. It is lexical, which is enough for the fixtures it runs on, and it is outside
the default pass: only `voltaic migrate --only probe_rename` runs it.

```voltaic
import std::path::Path

import crate::migrate4::page::{GateShape, Reads, Refusal, Rewrite, Rewritten}
import crate::migrate::rust_tokens

pub const PROBE_RENAME : Rewrite = Rewrite {
  name = "probe_rename",
  ticket = 505,
  reads = Reads::Syntax,
  gate = GateShape::AlphaIdentical,
  admits = &[],
  run = probe_rename,
}

probe_rename : &Path -> &str -> Result Rewritten Refusal
probe_rename _path text =
  lines : Vec String = ((text.split '\n').map renamed_line).collect ()
  Ok (Rewritten {
    text = lines.join "\n",
    renames = [("probe_local".to_string (), "probe_renamed".to_string ())].to_vec (),
    dropped = Vec::new (),
  })

renamed_line : &str -> String
renamed_line line =
  | line.trim_start ().starts_with "--" =
    return line.to_string ()
  words : Vec (&str) = ((rust_tokens line).into_iter ().map respelled).collect ()
  words.concat ()

respelled : &str -> &str
respelled word =
  | word == "probe_local" = "probe_renamed"
  | _                     = word
```
