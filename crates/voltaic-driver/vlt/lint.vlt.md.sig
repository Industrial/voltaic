# voltaic interface 1.0 — generated, do not edit
edition 4.0
lint : &Path -> &str -> Option<&Program> -> Vec<Diagnostic> @ path shared, source shared, program shared
propagation_refusals : &Path -> &str -> &Program -> Vec<Diagnostic> ! mut from @ path shared, source shared, program shared
PROPAGATE_MESSAGE : &str
QUESTION_MESSAGE : &str
QUESTION_HELP : &str
PROPAGATE_HELP : &str
supplied_questions : &Program -> &Path -> &str -> Vec<Span> ! mut from @ program shared, path shared, source shared
without : &str -> &[Span] -> String ! mut from @ source shared, sites shared
restored : &str -> &[(usize, usize)] -> usize -> bool ! mut depth + mut i + diverge @ text shared, marks shared, at shared
operand_start : &str -> usize -> usize ! mut depth + mut i + diverge @ text shared, at shared
word_byte : u8 -> bool @ b shared
named : &str -> &(usize, usize) -> bool @ text shared, m shared
question_at : &str -> (usize, usize) -> Option<Span> ! none @ source shared, site shared
propagate_attributes : &Program -> Vec<Span> @ program shared
allow_pragma : &Trivia -> Lint -> bool ! none @ trivium shared, lint shared
attribute_pragma : &Trivia -> Option<Lint> ! none @ trivium_attribute_pragma shared
trivium_attribute_pragma : TriviaKind -> &str -> Trivia @ kind owned, text shared
comment_pragma : &Trivia -> Option<Lint> ! none @ trivium_comment_pragma shared
trivium_comment_pragma : TriviaKind -> &str -> Trivia @ kind owned, text shared
comment_pragma_message : Lint -> String @ lint shared
comment_pragma_sites : &str -> Vec<(Span, Lint)> @ source shared
line_of : &str -> usize -> usize @ source shared, offset shared
item : PragmaWalk -> &Item -> () @ it unique, item shared
stmts : PragmaWalk -> &[Stmt] -> () @ it unique, stmts shared
item : ?439 -> &Item -> () @ it unique, __vlt_a1 shared
stmts : ?442 -> &[Stmt] -> () @ it unique, __vlt_a1 shared
typo_message : &str -> &(Span, String, String, Span) -> String @ source shared, site shared
typo_help : &(Span, String, String, Span) -> String @ site shared
suppressed_spans : &Program -> Lint -> Vec<Span> ! diverge @ program shared, lint owned
unwrap_call_sites : &str -> Option<&Program> -> Vec<Span> @ source shared, program shared
walk_item : &Item -> &mut dyn ProgramWalk -> () ! diverge @ item shared, walk shared
walk_member : &ClassMember -> &mut dyn ProgramWalk -> () ! diverge @ member shared, walk shared
walk_program : &Program -> &mut dyn ProgramWalk -> () ! diverge @ program shared, walk shared
walk_stmts : &[Stmt] -> &mut dyn ProgramWalk -> () ! diverge @ stmts shared, walk shared
UNWRAP_MESSAGE : &str
PragmaWalk.lint field
PragmaWalk.found field
PragmaWalk.item method
PragmaWalk.stmts method
instance ProgramWalk PragmaWalk
ProgramWalk.item requires &mut self -> &Item -> ()
ProgramWalk.stmts requires &mut self -> &[Stmt] -> ()
hash vh1:3345827ab44f424246726d158926b3d51179810ca718d7427650b8f926057e79 lint
hash vh1:727d1e11ee6488239db3f790be79b2455dafb95ba6a13c0c834fe81f601a9f51 propagation_refusals
hash vh1:5c05abfdbd09f0519338217627b11866805a51f3445fa0a6043f9a3063aad370 PROPAGATE_MESSAGE
hash vh1:6f42c0ebb285f9bb7964cdab4b9f692390aa8c48bbe2b38766c02874c770d0cc QUESTION_MESSAGE
hash vh1:1527a33e45edc750f955e585894b9a851a1bf8ddbaa58c02c582653a24b952d8 QUESTION_HELP
hash vh1:e8b81f1222a3058a7c9d6ab79eea8ba1a8a9823f1271aaf3da322720e64bcdcd PROPAGATE_HELP
hash vh1:da917a2b9ebf990c9ada4ba7d5ad7406ff6d701f47f3a129bcc38f76036d761d allow_pragma
hash vh1:afab0c31879ffb8b7a92e3247ebc6d7021e77ae94c51dd1a1fbfff11d81fc60e attribute_pragma
hash vh1:b82fb516b14146c83a8b3be961df90a228f7c1952d5771b9987cddd002d2e833 comment_pragma
hash vh1:cd50e0d809214484e7dd8e90ea9de0a6bb5c4438136a9e7fd93bb7e1df4fd65f comment_pragma_message
hash vh1:e94744bd19df1f4a36ecf0c034fef0aabf32184b32e84599a957d30f29007cbc comment_pragma_sites
hash vh1:318958a839c413dce388d0da8acbbacbbc5790cd4bcb32e1097dcfdfda138058 line_of
hash vh1:12d4219aebd312f330e4b668f192e2db5ad7f631e293013524c867346a48ee92 PragmaWalk
hash vh1:73e38bc7a88dea612b46edc7a6810c99d83f5028c5be4b65d42614d685825e74 ProgramWalk
hash vh1:e3a1b053946a36ed701049b62e5e4921e4f3cf4bd2844593a723faa59498e3a8 suppressed_spans
hash vh1:a4541e8345bc6c269ecf54da460004262e7c0d5c87666caf59c45f8745af17b0 unwrap_call_sites
hash vh1:bffa387ac5657ac7e6759e1daa7677abfa55a580bc1e32d4489aa5657cb19302 UNWRAP_MESSAGE
hash vh1:e0ccce462ea4fec04e4592bd4555c7cfc6a697b6d2434944e46a6678689962dd walk_item
hash vh1:be875e0a0739757f53d99060cd7e4dc9126537afe68ea195b8d31b11aa33ee3b walk_member
hash vh1:a9b0d4cb5c24f13c660508044592b57eede026e884699d9f226028acfffe688c walk_program
hash vh1:4302fab343c0c9d8c76e335438b26360654042f279d931a568232413887aba1b walk_stmts
