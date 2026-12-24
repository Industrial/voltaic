# `else` on a standard-library call

`else` discharges a call into the standard library once its signature is known. This was
`ui/discharge_std_call.vlt.md`, `VLT0701`, while Lattice had no signature for
`std::env::var`; with the standard library imported by default (#623, doc 112 §14.3), and
its rustdoc JSON installed by CI and the devenv shell (doc 138 R6), the call is typed
`Result<String, VarError>`, so the `else` has something to discharge and the program
builds. The variable is one nothing sets, so the fallback is what it prints.

```voltaic
main : ()
main =
  home = (std::env::var "VOLTAIC_DISCHARGE_STD_CALL_UNSET" else "none".to_string ())
  println! \-> "{home}"
  ()
```
