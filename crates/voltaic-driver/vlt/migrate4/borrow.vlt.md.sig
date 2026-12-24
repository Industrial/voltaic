# voltaic 2 signature sidecar — generated, do not edit
borrow_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut floor @ path shared, text shared
bare_arguments : &str -> &[(voltaic_ast::Span, voltaic_ast::Span)] -> String ! mut floor @ text shared, found shared
BORROW : Rewrite
