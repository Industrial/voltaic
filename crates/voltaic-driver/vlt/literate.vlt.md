# Literate sources

A source is either a plain `.vlt` or a literate `.vlt.md`, whose code is the content of
its `voltaic` blocks. The lexer crate owns the rules, because the formatter and the
language server need them below the driver. This module re-exports them under the
driver's name, so the tools above depend on one crate. [doc 110, Literate Source Files](<../../../docs/110 - 112 - Literate Source Files.md>) is the design and
[doc 137, Literate Everything](<../../../docs/137 - 139 - Literate Everything.md>) the conversion of the repository.

`is_literate`, `is_voltaic` and `is_sidecar` classify a path. `source_stem` and
`sidecar_stem` strip either suffix, and `replace_suffix` swaps it. `literate_twin`
names the other spelling of a path, and `clash` is the error for a directory holding
both. `voltaic_text` returns the code of a file's text, `translate` the code of a page,
and `code_blocks` the byte ranges of a page's blocks.

```voltaic
@!voltaic::propagate

import std.path.Path

pub is_literate : &Path -> bool
is_literate path = voltaic_lexer.is_literate path

pub is_voltaic : &Path -> bool
is_voltaic path = voltaic_lexer.is_voltaic path

pub is_sidecar : &Path -> bool
is_sidecar path = voltaic_lexer.is_sidecar path

pub sidecar_stem : &str -> String
sidecar_stem name = voltaic_lexer.sidecar_stem name

pub source_stem : &Path -> Option String
source_stem path = voltaic_lexer.source_stem path

pub replace_suffix : &Path -> &str -> PathBuf
replace_suffix path ext = voltaic_lexer.replace_suffix path ext

pub literate_twin : &Path -> Option PathBuf
literate_twin path = voltaic_lexer.literate_twin path

pub(crate) clash : &Path -> Option String
clash path = voltaic_lexer.clash path

pub voltaic_text : &Path -> String -> String
voltaic_text path text = voltaic_lexer.voltaic_text path text

pub translate : &str -> String
translate text = voltaic_lexer.translate text

pub code_blocks : &str -> Vec (usize, usize)
code_blocks text = voltaic_lexer.code_blocks text
```
