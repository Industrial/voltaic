# voltaic 2 signature sidecar — generated, do not edit
is_recursion : Witness -> bool @ it shared
explained : Witness -> &str -> String @ it shared, shown shared
witnesses : &Program -> Vec<Witness> ! mut at + mut best + mut changed + mut count + diverge @ program shared
witnesses_with : &Program -> &[(Span, String)] -> Vec<Witness> ! mut at + mut best + mut changed + mut count + diverge @ program shared, receivers shared
recurses : &[Witness] -> &str -> bool @ found shared, name shared
unbounded : &Expr -> bool @ source shared
functions_of : &Program -> Vec<(&FnDecl, bool, String)> @ program shared
walked : &FnDecl -> bool -> &str -> Walk ! diverge @ f shared, member owned, owner shared
explicit_receiver : &Pattern -> bool @ __vlt_a0 shared
settled : &mut Walk -> &[(Span, String)] -> () @ walk shared, receivers shared
owns : &Walk -> Option<&str> -> bool @ walk shared, __vlt_a1 shared
receiver_at : &[(Span, String)] -> Span -> Option<&str> ! none @ receivers shared, at shared
evident : &Expr -> Option<String> ! none + diverge @ e shared
structural : &Walk -> &mut Vec<Witness> -> () ! mut at + mut best + mut count + diverge @ walk shared, found shared
calls_of : &Walk -> Vec<(String, Span, bool)> @ walk shared
targets : &[Walk] -> &str -> bool -> Option<&str> -> Vec<usize> @ walks shared, name shared, method shared, receiver shared
edges_of : &[Walk] -> &[(Span, String)] -> Vec<Vec<usize>> @ walks shared, receivers shared
reaching : &[Vec<usize>] -> usize -> Vec<usize> ! mut changed + diverge @ edges shared, target shared
visit_block : &Block -> &mut Walk -> () ! diverge @ block shared, walk shared
visit_condition : &Condition -> &mut Walk -> () ! diverge @ condition shared, walk shared
visit_all : &[Expr] -> &mut Walk -> () ! diverge @ items shared, walk shared
visit : &Expr -> &mut Walk -> () ! diverge @ e shared, walk shared
recursive_call : &mut Walk -> Span -> usize -> Vec<&Expr> -> () @ walk shared, span owned, offset shared, actual shared
origin : &Expr -> &Walk -> Option<(usize, bool)> ! none @ e shared, walk owned
size_of : &Walk -> &str -> Option<(usize, bool)> ! none @ walk shared, name shared
bind_pattern : &Pattern -> Option<(usize, bool)> -> &mut Walk -> () ! diverge @ pattern shared, from shared, walk shared
bound : &mut Walk -> &str -> Option<(usize, bool)> -> () @ walk shared, name shared, from shared
bind : &mut Walk -> &str -> usize -> bool -> () @ walk shared, name shared, at owned, strict owned
forget : &mut Walk -> &str -> () @ walk shared, name shared
foreign : &Walk -> &str -> bool @ walk shared, text shared
last_segment : &str -> &str @ path owned
VIEWS : &[&str]
ENDLESS_SOURCES : &[&str]
Cause.0 field
Witness.function field
Witness.span field
Witness.cause field
Witness.is_recursion method
Witness.explained method
Walk.name field
Walk.member field
Walk.owner field
Walk.offset field
Walk.sizes field
Walk.locals field
Walk.recursive field
Walk.sent_self field
Walk.calls field
Walk.sent field
Walk.loops field
