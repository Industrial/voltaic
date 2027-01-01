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
hash vh1:6a4f8e8b856df6f581f199fc2092f4762f18afd5e3fda9579a405f1a77b8432b check
hash vh1:2de357397ae50f1389fa1b8348fcca47ea05080ef06e2653fc06e73df5a03b2e laziness
hash vh1:ff1471e7d6bb51d6ffc0beaa0e46f37c5c8338f886d7af2daf5f495e776e5f25 mark_imports
