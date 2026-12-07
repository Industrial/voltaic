# voltaic 2 signature sidecar — generated, do not edit
rewrite_program : &mut Program -> Pass -> () ! mut ? + mut found + mut named @ program shared, step shared
rewrite_item : &mut Item -> Pass -> () ! mut ? + mut found + mut named @ item shared, step owned
rewrite_fn : &mut FnDecl -> Pass -> () ! mut ? + mut found + mut named @ f shared, step shared
rewrite_block : &mut Block -> Pass -> () ! mut ? + mut found + mut named @ block shared, step shared
rewrite_stmt : &mut Stmt -> Pass -> () ! mut ? + mut found + mut named @ stmt shared, step shared
rewrite_guard : &mut Guard -> Pass -> () ! mut ? + mut found + mut named @ row shared, step shared
rewrite_condition : &mut Condition -> Pass -> () ! mut ? + mut found + mut named @ cond shared, step shared
rewrite_arm : &mut CaseArm -> Pass -> () ! mut ? + mut found + mut named @ arm shared, step shared
rewrite_field : &mut FieldInit -> Pass -> () ! mut ? + mut found + mut named @ field shared, step shared
rewrite_part : &mut StrInterpPart -> Pass -> () ! mut ? + mut found + mut named @ part shared, step owned
rewrite_qualifier : &mut Qualifier -> Pass -> () ! mut ? + mut found + mut named @ q shared, step owned
rewrite_section : &mut Section -> Pass -> () ! mut ? + mut found + mut named @ s shared, step owned
rewrite_expr : &mut Expr -> Pass -> () ! mut ? + mut found + mut named @ e shared, step shared
descend : &mut Expr -> Pass -> () ! mut ? + mut found + mut named @ e shared, step owned
apply_pass : &mut Expr -> Pass -> () ! mut ? + mut found + mut named @ e owned, pass shared
blank_number : &mut Expr -> () ! mut ? @ e shared
collapse_pipeline : &mut Expr -> () ! mut ? + mut found + mut named @ e shared
Pass.0 field
