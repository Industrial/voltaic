# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
TriviaKind.LineComment variant 0
TriviaKind.DocComment variant 0
TriviaKind.InnerDocComment variant 0
TriviaKind.FencedComment variant 0
TriviaKind.Attribute variant 0
TriviaKind.InnerAttribute variant 0
TriviaKind.BlankLines variant 0
hash vh1:778a5ce42e1862b44abd6e6bb9219d1d77588d10e3871b704b06ded458a9e1d1 Trivia
hash vh1:45a6004b19b526f29b8ca116691a711c63438285ef7f4464429b1e6d2e00822a Trivia::is_opaque
hash vh1:d79d346c80435c7d7b56d1e340314818724464aac086bee1433695edd51ec467 Trivia::is_lazy
hash vh1:d1270a433592f7b23e3b350bc0c805922d5eb6b3f0e4cc3eff6b5019075496d8 Trivia::is_lazy_import
hash vh1:9b9754069519f4ae90969ec2c0ecf1b1ce2b8927c9ef9b1a80f2af6dc349f710 Trivia::refine_check
hash vh1:9aadf4161525a1dadce8142a451409e05223e6b5a4e477cd00abe95eec7412cf Trivia::is_checked_contract
hash vh1:5e936140a19ca353162b91b8187f876a4c573ed56764975eaf0eaaae55c96602 Trivia::is_refine_hook
hash vh1:2597b6ad7a75684bc30ef1bfc0e4d8d46cbcd81c59b5868e933e68581b4120af Trivia::edition_named
hash vh1:b58932c28516b048747b7ae2fad356406b9ec566c7d9cd41b2800616cc14c193 Trivia::is_edition
hash vh1:b7e55ce844b7f520f01c813b90b0360dde2c4cd79945c89d06930ea7f8d33c53 Trivia::comment
hash vh1:5ab9aae564d9d03233dfa3c3b6046ca0e74cbce786c2438775259f08a5d19fcd Trivia::blank
hash vh1:f1fe37b4a6f6a97ac12b67f4746b9855904087efbac23d72a3be17e52dd6aed3 TriviaKind
hash vh1:e3264b9b1a9c70a5bb0b14827d3e821059ef11aa8df504f45949f6ab229b6275 TriviaKind::is_doc
