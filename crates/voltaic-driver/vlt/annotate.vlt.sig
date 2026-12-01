# voltaic 2 signature sidecar — generated, do not edit
annotate : &mut Program -> Vec<Unresolved> @ program shared
analyse : &mut Program -> Analysis @ program owned
analyse_at : &mut Program -> &Path -> Analysis @ program shared, from shared
method_spans : &Store -> &Outcome -> &Declarations -> Vec<Span> @ store shared, outcome shared, known shared
methods_of : &mut Item -> Vec<&mut FnDecl> @ item shared
written_for : &str -> voltaic_ast::Span -> &[Filled] -> Option<Ty> ! none @ name shared, span shared, filled shared
modes_for : &str -> voltaic_ast::Span -> &[Filled] -> Vec<(String, Mode)> @ name shared, span shared, filled shared
receiver_mode : &[(String, Mode)] -> Mode @ modes shared
fill : &mut FnDecl -> &Ty -> &[(String, Mode)] -> bool ! mut f @ f unique, whole shared, modes shared
spine_of : &Ty -> usize -> Option<(Vec<String>, String)> ! none @ whole shared, arity shared
arrow_parts : &Ty -> Option<(Ty, Ty)> ! none @ held shared
refusals : &Path -> &str -> &[Unresolved] -> Vec<Diagnostic> @ path shared, source owned, open shared
refusal_message : &Unresolved -> String @ one shared
refusal_help : &Unresolved -> String @ one shared
unresolved_dos : &Program -> Vec<Unresolved> @ program shared
item_dos : &Item -> &mut Vec<Span> -> () @ item shared, found owned
fn_dos : &FnDecl -> &mut Vec<Span> -> () @ f shared, found shared
block_dos : &Block -> &mut Vec<Span> -> () @ block shared, found shared
guard_dos : &Guard -> &mut Vec<Span> -> () @ row shared, found shared
condition_dos : &Condition -> &mut Vec<Span> -> () @ cond shared, found shared
exprs_dos : &[Expr] -> &mut Vec<Span> -> () @ items shared, found shared
expr_dos : &Expr -> &mut Vec<Span> -> () @ e shared, found owned
Filled.name field
Filled.ty field
Filled.span field
Filled.modes field
Unresolved.name field
Unresolved.shown field
Unresolved.span field
Unresolved.code field
Analysis.open field
Analysis.methods field
Analysis.instances field
