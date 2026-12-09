# voltaic 2 signature sidecar — generated, do not edit
rewrite_program : &mut Program -> Pass -> () ! mut ? + mut at @ program shared, step shared
rewrite_item : &mut Item -> Pass -> () ! mut ? + mut at @ item shared, step owned
rewrite_fn : &mut FnDecl -> Pass -> () ! mut ? + mut at @ f shared, step shared
rewrite_block : &mut Block -> Pass -> () ! mut ? + mut at @ block shared, step shared
rewrite_stmt : &mut Stmt -> Pass -> () ! mut ? + mut at @ stmt shared, step shared
rewrite_guard : &mut Guard -> Pass -> () ! mut ? + mut at @ row shared, step shared
rewrite_condition : &mut Condition -> Pass -> () ! mut ? + mut at @ cond shared, step shared
rewrite_arm : &mut CaseArm -> Pass -> () ! mut ? + mut at @ arm shared, step shared
rewrite_field : &mut FieldInit -> Pass -> () ! mut ? + mut at @ field shared, step shared
rewrite_part : &mut StrInterpPart -> Pass -> () ! mut ? + mut at @ part shared, step owned
rewrite_qualifier : &mut Qualifier -> Pass -> () ! mut ? + mut at @ q shared, step owned
rewrite_section : &mut Section -> Pass -> () ! mut ? + mut at @ s shared, step owned
rewrite_expr : &mut Expr -> Pass -> () ! mut ? + mut at @ e shared, step shared
descend : &mut Expr -> Pass -> () ! mut ? + mut at @ e shared, step owned
apply_pass : &mut Expr -> Pass -> () ! mut ? @ e owned, pass shared
blank_number : &mut Expr -> () ! mut ? @ e shared
Pass.0 field
