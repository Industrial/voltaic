# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_root : Provenance -> bool @ it shared
at : Span -> Reason -> Provenance @ span owned, reason owned
from : usize -> Span -> Reason -> Provenance @ parent owned, span owned, reason owned
Provenance.span field
Provenance.reason field
Provenance.derived_from field
Provenance.is_root method
Provenance.at method
Provenance.from method
hash vh1:e2b232b5c45b756ed3e3e78e4299dc98b9f1aa2c6be7a282e722befe9f60cf58 Provenance
hash vh1:4f4b3c42af8d9cba9ea775eaaa043115f9e3b8428013465f4f558dc109bcff07 Provenance::is_root
hash vh1:55d3e7655aced794a3fade61eedc89b9e10ccccdd9e3017f4a10265a08632e80 Provenance::at
hash vh1:be4d0aa4d44d0cf756a6877be1463718dbe5dca61472da6f4810f32b4b9123e5 Provenance::from
