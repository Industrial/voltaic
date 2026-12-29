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
hash vh1:1e2ece421bbb01b3c4bd64db0bf92eb883ba4c8332b2031a892fc710a8150101 check
hash vh1:54135e2c1508b3e6fe2d54318a96d8cd4eca7b001e9fb1aea6c71c1f26bbd6d9 laziness
hash vh1:5e9ad7cc1dc41b938c3f44fd209a6c254e09d7098c88cb15069c685a56c80a6b mark_imports
