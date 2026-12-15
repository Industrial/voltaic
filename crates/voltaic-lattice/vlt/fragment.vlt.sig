# voltaic 2 signature sidecar — generated, do not edit
read : &Expr -> Result<Predicate, Refusal> ! fail Refusal + diverge @ e owned
term_of : &Expr -> Result<Term, Refusal> ! fail Refusal + diverge @ e owned
path_of : &Expr -> Result<String, Refusal> ! fail Refusal @ e owned
no_arguments : &[Expr] -> bool @ __vlt_a0 shared
comparison_of : BinaryOp -> Option<Comparison> ! none @ __vlt_a0 shared
shown : &Expr -> String @ e shared
divisor_label : BinaryOp -> &str @ __vlt_a0 shared
RULE_PRODUCT : &str
RULE_DIVISION : &str
RULE_CALL : &str
RULE_IMPURE : &str
RULE_ARITY : &str
RULE_SHAPE : &str
Refusal.subterm field
Refusal.rule field
Refusal.span field
