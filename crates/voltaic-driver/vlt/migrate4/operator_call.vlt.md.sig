# voltaic interface 1.0 — generated, do not edit
edition 4.0
operator_doc_kept : &str -> &str -> bool @ was shared, now shared
operator_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut current + mut depth + mut quoted + diverge @ _path shared, text shared
operator_called : &str -> &Expr -> String ! mut depth + mut quoted @ text shared, e shared
operator_operand : &str -> String ! mut depth + mut quoted @ operand shared
operator_atomic : &str -> bool ! mut depth + mut quoted @ operand shared
operator_undeclared : &str -> &[Item] -> String @ text shared, items shared
operator_declared : &Item -> Option<Span> ! none @ __vlt_a0 shared
OPERATOR_CALL : Rewrite
OPERATOR_DOC_KEPT : Difference
hash vh1:26007a526c8aa685d2dd3e7f087bc66b86491fb91706a59e8feea26302314714 OPERATOR_CALL
hash vh1:67e8801eb4f79fcc946e1918b5d360053bee7ae981b28565653e6ce592bb4332 OPERATOR_DOC_KEPT
