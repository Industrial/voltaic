# voltaic 2 signature sidecar — generated, do not edit
is_opaque : Trivia -> bool @ it shared
is_lazy : Trivia -> bool @ it shared
is_lazy_import : Trivia -> bool @ it shared
refine_check : Trivia -> Option<&str> ! none @ it shared
is_checked_contract : Trivia -> bool @ it shared
is_refine_hook : Trivia -> bool @ it shared
edition_named : Trivia -> Option<&str> ! none @ it shared
is_edition : Trivia -> bool @ it shared
comment : TriviaKind -> String -> Span -> Trivia @ kind owned, text owned, span owned
blank : Span -> Trivia @ span owned
is_doc : TriviaKind -> bool @ it shared
Trivia.kind field
Trivia.text field
Trivia.span field
Trivia.is_opaque method
Trivia.is_lazy method
Trivia.is_lazy_import method
Trivia.refine_check method
Trivia.is_checked_contract method
Trivia.is_refine_hook method
Trivia.edition_named method
Trivia.is_edition method
Trivia.comment method
Trivia.blank method
TriviaKind.is_doc method
