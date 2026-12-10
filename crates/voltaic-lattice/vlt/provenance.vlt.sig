# voltaic 2 signature sidecar — generated, do not edit
is_root : Provenance -> bool @ self shared
at : Span -> Reason -> Provenance @ span owned, reason owned
from : usize -> Span -> Reason -> Provenance @ parent owned, span owned, reason owned
Provenance.span field
Provenance.reason field
Provenance.derived_from field
Provenance.is_root method
Provenance.at method
Provenance.from method
