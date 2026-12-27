; Voltaic injects one other language: Rust, in a `rust` block's layout body.
;
; Plan 41 criterion 6 and decision 7 made this file exist to say that Voltaic
; injected nothing, because a missing `injections.scm` reads as an oversight
; and a present empty one reads as a decision. #524 (doc 141 §5.1) changed the
; answer: 4.0 moves `unsafe`, `extern`, `union` and `static` into the `rust`
; block, so its body is now ordinary Rust an author writes and reads, and the
; grammar keeps it as one opaque `rust_body` node for exactly this purpose.
;
; The string form, `rust "…"`, is not injected: it is a Voltaic string token,
; and its quotes are not part of the Rust.

((rust_body) @injection.content
  (#set! injection.language "rust"))
