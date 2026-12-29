# voltaic interface 1.0 — generated, do not edit
edition 4.0
lint : &Path -> &str -> Option<&Program> -> Vec<Diagnostic> ! diverge @ path shared, source shared, program shared
PROPAGATE_MESSAGE : &str
QUESTION_MESSAGE : &str
QUESTION_HELP : &str
PROPAGATE_HELP : &str
supplied_questions : &Program -> &Path -> &str -> Vec<Span> @ program shared, path shared, source shared
question_at : &str -> (usize, usize) -> Option<Span> ! none @ source shared, site shared
propagate_attributes : &Program -> Vec<Span> @ program shared
allow_pragma : &Trivia -> Lint -> bool ! none + diverge @ trivium shared, lint shared
attribute_pragma : &Trivia -> Option<Lint> ! none @ trivium_attribute_pragma shared
trivium_attribute_pragma : TriviaKind -> &str -> Trivia @ kind owned, text shared
binding_name : &Binding -> Option<&Ident> ! none @ binding shared
comment_pragma : &Trivia -> Option<Lint> ! none @ trivium_comment_pragma shared
trivium_comment_pragma : TriviaKind -> &str -> Trivia @ kind owned, text shared
comment_pragma_message : Lint -> String ! diverge @ lint shared
comment_pragma_sites : &str -> Vec<(Span, Lint)> @ source shared
line_of : &str -> usize -> usize @ source shared, offset shared
item : PragmaWalk -> &Item -> () @ it unique, item shared
stmts : PragmaWalk -> &[Stmt] -> () @ it unique, stmts shared
item : ?343 -> &Item -> () @ it unique, __vlt_a1 shared
stmts : ?346 -> &[Stmt] -> () @ it unique, __vlt_a1 shared
typo_message : &str -> &(Span, String, String, Span) -> String @ source shared, site shared
typo_help : &(Span, String, String, Span) -> String @ site shared
shadow_message : &str -> String @ name shared
shadow_sites : &Program -> Vec<(Span, String)> ! diverge @ program shared
item : ShadowWalk -> &Item -> () @ it unique, _item shared
stmts : ShadowWalk -> &[Stmt] -> () @ it unique, stmts shared
suppressed_spans : &Program -> Lint -> Vec<Span> ! diverge @ program shared, lint owned
unwrap_call_sites : &str -> Option<&Program> -> Vec<Span> @ source shared, program shared
walk_item : &Item -> &mut dyn ProgramWalk -> () ! diverge @ item shared, walk shared
walk_member : &ClassMember -> &mut dyn ProgramWalk -> () ! diverge @ member shared, walk shared
walk_program : &Program -> &mut dyn ProgramWalk -> () ! diverge @ program shared, walk shared
walk_stmts : &[Stmt] -> &mut dyn ProgramWalk -> () ! diverge @ stmts shared, walk shared
SHADOW_HELP : &str
UNWRAP_MESSAGE : &str
PragmaWalk.lint field
PragmaWalk.found field
PragmaWalk.item method
PragmaWalk.stmts method
ShadowWalk.found field
ShadowWalk.item method
ShadowWalk.stmts method
instance ProgramWalk PragmaWalk
instance ProgramWalk ShadowWalk
ProgramWalk.item requires &mut self -> &Item -> ()
ProgramWalk.stmts requires &mut self -> &[Stmt] -> ()
hash vh1:d4ddf7c45583c8ee5c8425a733184b5b29f56061f3b5d123d1778ae93cd04e40 lint
hash vh1:5c05abfdbd09f0519338217627b11866805a51f3445fa0a6043f9a3063aad370 PROPAGATE_MESSAGE
hash vh1:6f42c0ebb285f9bb7964cdab4b9f692390aa8c48bbe2b38766c02874c770d0cc QUESTION_MESSAGE
hash vh1:1527a33e45edc750f955e585894b9a851a1bf8ddbaa58c02c582653a24b952d8 QUESTION_HELP
hash vh1:e8b81f1222a3058a7c9d6ab79eea8ba1a8a9823f1271aaf3da322720e64bcdcd PROPAGATE_HELP
hash vh1:da917a2b9ebf990c9ada4ba7d5ad7406ff6d701f47f3a129bcc38f76036d761d allow_pragma
hash vh1:afab0c31879ffb8b7a92e3247ebc6d7021e77ae94c51dd1a1fbfff11d81fc60e attribute_pragma
hash vh1:9fc432ab7a9ef24717790883ed05279aaeac5869d3d1e62c61ec62fec56936d9 binding_name
hash vh1:b82fb516b14146c83a8b3be961df90a228f7c1952d5771b9987cddd002d2e833 comment_pragma
hash vh1:cd50e0d809214484e7dd8e90ea9de0a6bb5c4438136a9e7fd93bb7e1df4fd65f comment_pragma_message
hash vh1:12865df7b2a7f21418f9a664e76ea784912858ba326975d3ce6633841c9fb611 comment_pragma_sites
hash vh1:0a24f7cff40642bbf995ffbb64ba925ae68f4c1b21fba9f1269fc37fc614cc24 line_of
hash vh1:12d4219aebd312f330e4b668f192e2db5ad7f631e293013524c867346a48ee92 PragmaWalk
hash vh1:73e38bc7a88dea612b46edc7a6810c99d83f5028c5be4b65d42614d685825e74 ProgramWalk
hash vh1:82af8fe3cb4345f6e7229c018c071cd956ef16364343893145782d00b9cb26a1 SHADOW_HELP
hash vh1:fc9ee82c0a5317f26ceb91361663f07480a3954d54dc766ee2e5738d2e612943 shadow_message
hash vh1:6f1f0e1d599bfecbb8ffdee5619dab4fbef5d0bb5dd3499dc477a0017b325fcc shadow_sites
hash vh1:3bb721a3b4fad705bbe4a3bad3e6838094eed42353ede05b0fe3e53af3133275 ShadowWalk
hash vh1:5beb5147af9267a18dc898b18906c5abc8bff06331f836123ae9e70a9d3c48c8 suppressed_spans
hash vh1:fb93cc507250a200e6ba7c8f6cc3e18428c22dc772fa1218a8b8cce5112abc7e unwrap_call_sites
hash vh1:bffa387ac5657ac7e6759e1daa7677abfa55a580bc1e32d4489aa5657cb19302 UNWRAP_MESSAGE
hash vh1:abe018af69daaaf71cfb40bf171e38fb92ef8d91c8946b3c3dab765a841718f6 walk_item
hash vh1:bce97a7f7ca0dd7b6fe8e2b3f6cf16e6aa050b0270f02fb27d6b63e8e360f0b1 walk_member
hash vh1:98633bb45b74e24b17fa7aa8f3928a91f54a95d70f27e2f1de880e68860c9845 walk_program
hash vh1:87f8f45f66491b4c821ddd03d490ab3a73b1fb5a195c37dfffb4f7d65d5acf6b walk_stmts
