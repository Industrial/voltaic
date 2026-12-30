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
hash vh1:3be819c146b071db517e93bd0d53026908f3a4a743ed8406a95dbefefa17c619 OPERATOR_CALL
hash vh1:a208a764cea6126f18fe41d9ebfaaec607ad9ef42cc8e951833b4c7e0bb28506 OPERATOR_DOC_KEPT
