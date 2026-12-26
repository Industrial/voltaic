# assign_inner_type

#511, rustc's error rather than Voltaic's (doc 140 §5.6, doc 138 §3.4). In an inner scope
`label = 7` assigns to the outer `label`, which is a `&str`, so the type cannot change
there as it could in a same-depth rebinding. Voltaic writes the assignment down and rustc
answers `E0308`, mapped back onto the `.vlt`. It lives here and not in `tests/ui/` because
`ui.rs` runs `voltaic build`, which never invokes rustc.

```voltaic
main =
  label = "none"
  | true =
    label = 7
  print "{label}"
```
