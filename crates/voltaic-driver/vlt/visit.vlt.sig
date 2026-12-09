# voltaic 2 signature sidecar — generated, do not edit
rewrite_program : &mut Program -> Pass -> () ! mut ? @ program shared, step shared
rewrite_item : &mut Item -> Pass -> () ! mut ? @ item shared, step owned
rewrite_fn : &mut FnDecl -> Pass -> () ! mut ? @ f shared, step shared
rewrite_block : &mut Block -> Pass -> () ! mut ? @ block shared, step shared
rewrite_stmt : &mut Stmt -> Pass -> () ! mut ? @ stmt shared, step shared
rewrite_guard : &mut Guard -> Pass -> () ! mut ? @ row shared, step shared
rewrite_condition : &mut Condition -> Pass -> () ! mut ? @ cond shared, step shared
rewrite_arm : &mut CaseArm -> Pass -> () ! mut ? @ arm shared, step shared
rewrite_field : &mut FieldInit -> Pass -> () ! mut ? @ field shared, step shared
rewrite_part : &mut StrInterpPart -> Pass -> () ! mut ? @ part shared, step owned
rewrite_qualifier : &mut Qualifier -> Pass -> () ! mut ? @ q shared, step owned
rewrite_section : &mut Section -> Pass -> () ! mut ? @ s shared, step owned
rewrite_expr : &mut Expr -> Pass -> () ! mut ? @ e shared, step shared
descend : &mut Expr -> Pass -> () ! mut ? @ e shared, step owned
apply_pass : &mut Expr -> Pass -> () ! mut ? @ e owned, pass shared
blank_number : &mut Expr -> () ! mut ? @ e shared
Pass.0 field
