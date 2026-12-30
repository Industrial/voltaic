# voltaic interface 1.0 — generated, do not edit
edition 4.0
check : &Program -> Vec<Unresolved> ! diverge @ program shared
laziness : &Program -> Laziness ! diverge @ program shared
marked : &[Trivia] -> Option<Span> ! none @ leading shared
refusal : Code -> Span -> &str -> &str -> Unresolved @ code owned, span owned, shown shared, help shared
items : &mut Laziness -> &[Item] -> () ! diverge @ found shared, list shared
module_binding : &mut Laziness -> &FnDecl -> Span -> () @ found shared, f shared, at shared
fn_body : &mut Laziness -> &FnDecl -> () ! diverge @ found shared, f shared
block : &mut Laziness -> &Block -> () ! diverge @ found shared, b shared
stmt : &mut Laziness -> &Stmt -> () ! diverge @ found shared, s shared
local : &mut Laziness -> &Stmt -> Span -> () @ found shared, s shared, at shared
expr : &mut Laziness -> &Expr -> () ! diverge @ found shared, e shared
mark_imports : &mut Program -> &Path -> () ! io + mut lazy + mut paths + mut plain @ program shared, from shared
Laziness.refused field
Laziness.statics field
Laziness.locals field
hash vh1:014717599c89b634a57b6191a550183fff7dde0e11510f1cd9e9f0f10dba9a02 Laziness
hash vh1:699ff3a3288eb141819d0b82952b4f4fc51827e346abb52a414c4446ab12b21f check
hash vh1:a9fa2723388ac5869ddd4531242d24f55e006a7e22c4049336da2579aa91052d laziness
hash vh1:b825cf17cdd0de883004e5fe9b9992f76dd6e4f1883fd27ee889ee1436fb7c58 mark_imports
