# voltaic 2 signature sidecar — generated, do not edit
lint : &Path -> &str -> Option<&Program> -> Vec<Diagnostic> ! diverge @ path shared, source shared, program shared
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
item : ?261 -> &Item -> () @ it unique, __vlt_a1 shared
stmts : ?264 -> &[Stmt] -> () @ it unique, __vlt_a1 shared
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
ProgramWalk.item requires &mut self -> &Item -> ()
ProgramWalk.stmts requires &mut self -> &[Stmt] -> ()
