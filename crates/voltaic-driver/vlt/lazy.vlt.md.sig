# voltaic 2 signature sidecar — generated, do not edit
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
