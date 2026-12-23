# A published definition

A public `total` that [`importer`](importer.vlt.md) imports. `rename_refusals.rs` renames it here and checks the refusal `VLT0716` in `published.stderr`: the rename cannot edit the importing file.

```voltaic
pub total : u64 -> u64
total n = n + 1
```
