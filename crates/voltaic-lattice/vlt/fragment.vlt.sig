# voltaic 2 signature sidecar — generated, do not edit
read : &Expr -> Result<Predicate, Refusal> ! fail Refusal + mut digits + diverge @ e owned
reading : &Expr -> bool -> Result<Predicate, Refusal> ! fail Refusal + mut digits + diverge @ e owned, bits shared
term_of : &Expr -> Result<Term, Refusal> ! fail Refusal + diverge @ e owned
bitwise : &Expr -> bool @ e shared
bit_symbol : BinaryOp -> Option<&str> ! none @ __vlt_a0 shared
bits_of : &Expr -> Result<Bits, Refusal> ! fail Refusal + mut digits + diverge @ e owned
literal_of : &str -> Option<i128> ! none + mut digits @ text shared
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
RULE_MIXED : &str
Refusal.subterm field
Refusal.rule field
Refusal.span field
