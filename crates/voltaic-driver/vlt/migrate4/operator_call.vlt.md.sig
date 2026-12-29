# voltaic 2 signature sidecar — generated, do not edit
operator_doc_kept : &str -> &str -> bool @ was shared, now shared
operator_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut current + mut depth + mut quoted + diverge @ _path shared, text shared
operator_called : &str -> &Expr -> String ! mut depth + mut quoted @ text shared, e shared
operator_operand : &str -> String ! mut depth + mut quoted @ operand shared
operator_atomic : &str -> bool ! mut depth + mut quoted @ operand shared
operator_undeclared : &str -> &[Item] -> String @ text shared, items shared
operator_declared : &Item -> Option<Span> ! none @ __vlt_a0 shared
OPERATOR_CALL : Rewrite
OPERATOR_DOC_KEPT : Difference
