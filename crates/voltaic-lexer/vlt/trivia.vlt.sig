# voltaic 2 signature sidecar — generated, do not edit
is_opaque : Trivia -> bool @ self shared
comment : TriviaKind -> String -> Span -> Trivia @ kind owned, text owned, span owned
blank : Span -> Trivia @ span owned
is_doc : TriviaKind -> bool @ self shared
Trivia.kind field
Trivia.text field
Trivia.span field
Trivia.is_opaque method
Trivia.comment method
Trivia.blank method
TriviaKind.is_doc method
