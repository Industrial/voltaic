# voltaic 2 signature sidecar — generated, do not edit
supplies : Handler -> Span -> &str -> bool @ it shared, at shared, effect shared
operation : Capabilities -> &str -> Option<&Operation> ! none @ it shared, name shared
needs_of : Capabilities -> &str -> Vec<String> @ it shared, name shared
unique : Capabilities -> &str -> bool @ it shared, effect shared
reach_at : Capabilities -> Span -> Option<&Reach> ! none @ it shared, at shared
handler_at : Capabilities -> Span -> Option<&Handler> ! none @ it shared, binder shared
capabilities : &Program -> &Store -> &Outcome -> Capabilities ! mut grew + mut reach + diverge @ program shared, store shared, outcome shared
attach_needs : &mut [Inferred] -> &Program -> &Store -> &Declarations -> () ! mut definition + mut grew + mut reach + diverge @ definitions shared, program shared, store shared, known shared
operations_of : &Program -> Vec<Operation> @ program shared
associated_type : &ClassMember -> bool @ __vlt_a0 shared
taken_names : &Program -> Vec<String> @ program shared
boundary : char -> bool @ c shared
takers_of : &Program -> Vec<String> @ program shared
walk_item : &Item -> &mut Walk -> () ! none + diverge @ item shared, walk owned
walk_fn : &FnDecl -> &mut Walk -> () ! none + diverge @ f shared, walk shared
walk_block : &Block -> &mut Walk -> () ! none + diverge @ block shared, walk shared
walk_guard : &Guard -> &mut Walk -> () ! none + diverge @ row shared, walk shared
walk_condition : &Condition -> &mut Walk -> () ! none + diverge @ condition shared, walk shared
walk_arm : &CaseArm -> &mut Walk -> () ! none + diverge @ arm shared, walk shared
walk_all : &[Expr] -> &mut Walk -> () ! none + diverge @ items shared, walk shared
walk_expr : &Expr -> &mut Walk -> () ! none + diverge @ e shared, walk owned
handlers_of : &Program -> &Store -> &Outcome -> &[Operation] -> &[(Span, Span, Option<String>, Option<String>)] -> Vec<Handler> ! diverge @ program shared, store shared, outcome shared, operations shared, scopes shared
handled_type : &Store -> &Outcome -> &(Span, Span, Option<String>, Option<String>) -> (Option<String>, bool) ! diverge @ store shared, outcome shared, scope shared
spelled_type : &Expr -> Option<String> ! none @ e shared
head_of : &str -> String @ text shared
type_end : char -> bool @ c shared
type_name : &Ty -> (Option<String>, bool) ! diverge @ t shared
settle : &[Operation] -> &[Handler] -> &mut Vec<Reach> -> &[String] -> Vec<(String, Vec<String>)> ! mut grew + mut reach + diverge @ operations shared, handlers owned, reaches shared, takers shared
wanted_by : &str -> &[Operation] -> &[(String, Vec<String>)] -> Vec<String> @ name shared, operations shared, needs shared
supplier : &[Handler] -> Span -> &str -> Option<Span> ! none + mut best @ handlers shared, at shared, effect shared
Operation.effect field
Operation.name field
Operation.unique field
Handler.binder field
Handler.extent field
Handler.place field
Handler.handled field
Handler.borrowed field
Handler.effects field
Handler.supplies method
Reach.name field
Reach.span field
Reach.owner field
Reach.effects field
Capabilities.operations field
Capabilities.handlers field
Capabilities.reaches field
Capabilities.needs field
Capabilities.operation method
Capabilities.needs_of method
Capabilities.unique method
Capabilities.reach_at method
Capabilities.handler_at method
Walk.mentions field
Walk.binders field
Walk.scopes field
