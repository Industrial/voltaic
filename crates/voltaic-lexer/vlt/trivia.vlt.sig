# voltaic 2 signature sidecar — generated, do not edit
comment : TriviaKind -> String -> Span -> Trivia @ kind owned, text owned, span owned
blank : Span -> Trivia @ span owned
is_opaque : Trivia -> bool @ self shared
is_doc : TriviaKind -> bool @ self shared
Trivia.kind field
Trivia.text field
Trivia.span field
Trivia.comment method
Trivia.blank method
Trivia.is_opaque method
TriviaKind.is_doc method
