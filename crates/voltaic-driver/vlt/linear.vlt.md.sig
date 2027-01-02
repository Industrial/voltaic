# voltaic interface 1.0 — generated, do not edit
edition 4.0
check : &Program -> Vec<Unresolved> ! mut at + mut c + mut total + diverge @ program shared
is_linear_mark : &Trivia -> bool @ t shared
gather : &mut Check -> &[Item] -> () ! diverge @ c shared, items shared
misplaced : Span -> Unresolved @ span owned
is_receiver : &Param -> bool @ p shared
is_receiver_pattern : &Pattern -> bool @ __vlt_a0 shared
callee_of : &FnDecl -> Option<String> -> Callee @ f shared, owner shared
check_items : &mut Check -> &[Item] -> () ! mut at + mut c + mut total + diverge @ c unique, items shared
check_fn : &mut Check -> &FnDecl -> () ! mut at + mut c + mut total + diverge @ c unique, f shared
walk_block : &mut Check -> &Block -> Hand -> () ! mut at + mut c + mut total + diverge @ c shared, block shared, how shared
walk_block_from : &mut Check -> &Block -> Hand -> usize -> &str -> () ! mut at + mut c + mut total + diverge @ c shared, block shared, how shared, mark shared, closing shared
walk_statement : &mut Check -> &Expr -> () ! mut at + mut c + mut total + diverge @ c shared, e shared
walk_expr : &mut Check -> &Expr -> Hand -> () ! mut at + mut c + mut total + diverge @ c unique, e shared, how shared
walk_call : &mut Check -> &Expr -> &[Expr] -> () ! mut at + mut c + mut total + diverge @ c shared, callee shared, args shared
walk_method : &mut Check -> &Expr -> &str -> &[Expr] -> () ! mut at + mut c + mut total + diverge @ c shared, recv shared, name shared, args shared
method_taker : bool -> Option<&Callee> -> usize -> &str -> Taker @ collects shared, member owned, at owned, name owned
give : &mut Check -> &Expr -> Taker -> &str -> () ! mut at + mut c + mut total + diverge @ c shared, arg shared, taker shared, target shared
taker_of : Option<&Callee> -> usize -> &str -> Taker @ found shared, at shared, target shared
written_taker : &str -> Option<&str> -> &[String] -> Taker @ param shared, ty shared, generics shared
walk_record : &mut Check -> &Expr -> &[FieldInit] -> Option<&Expr> -> () ! mut at + mut c + mut total + diverge @ c shared, head shared, fields shared, base shared
put_all : &mut Check -> &[Expr] -> &str -> &str -> () ! mut at + mut c + mut total + diverge @ c shared, items shared, what shared, help shared
put : &mut Check -> &Expr -> bool -> &str -> &str -> () ! mut at + mut c + mut total + diverge @ c shared, value shared, allowed shared, what shared, help shared
walk_if : &mut Check -> &Condition -> &Block -> Option<&Block> -> Span -> Hand -> () ! mut at + mut c + mut total + diverge @ c unique, condition shared, then_block shared, otherwise shared, at owned, how shared
walk_condition : &mut Check -> &Condition -> Vec<(Pattern, (String, bool))> ! mut at + mut c + mut total + diverge @ c shared, condition shared
bind_all : &mut Check -> Vec<(Pattern, (String, bool))> -> () ! mut c + diverge @ c shared, binds shared
walk_case : &mut Check -> &Expr -> &[CaseArm] -> Hand -> () ! mut at + mut c + mut total + diverge @ c unique, scrutinee shared, arms shared, how shared
walk_guard : &mut Check -> Option<&Condition> -> () ! mut at + mut c + mut total + diverge @ c shared, guard shared
walk_rows : &mut Check -> &[Guard] -> Hand -> Span -> () ! mut at + mut c + mut total + diverge @ c unique, rows shared, how shared, at owned
walk_loop : &mut Check -> &Block -> () ! mut at + mut c + mut total + diverge @ c unique, body shared
walk_labelled : &mut Check -> &str -> &Block -> Hand -> Span -> () ! mut at + mut c + mut total + diverge @ c shared, name shared, body shared, how shared, at owned
leave_block : &mut Check -> usize -> Span -> () @ c shared, at shared, span owned
walk_binding : &mut Check -> &voltaic_ast::Binding -> () ! mut at + mut c + mut total + diverge @ c unique, b shared
walk_assign : &mut Check -> &Expr -> &Expr -> () ! mut at + mut c + mut total + diverge @ c shared, target shared, value shared
overwritten : &mut Check -> &str -> Span -> () @ c shared, named shared, at shared
bind_pattern : &mut Check -> &Pattern -> String -> bool -> () ! mut c + diverge @ c shared, pattern shared, ty shared, wrapped shared
is_wildcard : &Pattern -> bool @ __vlt_a0 shared
merge : &mut Check -> Vec<(Option<Vec<Held>>, Span, String)> -> &str -> () ! mut c @ c unique, ends shared, construct shared
nested : &mut Check -> &Item -> () ! mut at + mut c + mut total + diverge @ c unique, item shared
captured : &mut Check -> &Expr -> () @ c shared, e shared
hatch : &mut Check -> &str -> () @ c shared, code shared
exit_all : &mut Check -> Span -> &str -> usize -> () @ c shared, at shared, what shared, floor shared
close_scope : &mut Check -> usize -> Span -> &str -> () @ c shared, mark shared, at shared, closing shared
yield_of : &Check -> &Expr -> Option<(String, bool)> ! none + diverge @ c owned, __vlt_a1 shared
tail_yield : &Check -> &Block -> Option<(String, bool)> ! none + diverge @ c shared, block shared
yield_of_call : &Check -> &Expr -> &[Expr] -> Option<(String, bool)> ! none + diverge @ c shared, callee shared, args shared
returned : &Check -> &Callee -> Option<(String, bool)> ! none @ c shared, k shared
linear_type : &Check -> &str -> Option<&str> -> Option<(String, bool)> ! none @ c shared, text shared, owner shared
resolved : &str -> Option<&str> -> String @ word shared, owner shared
owner_of : &Check -> &str -> Option<String> ! none @ c shared, named shared
find_callee : &Check -> &str -> Option<Callee> ! none @ c shared, target shared
find_member : &Check -> &str -> Option<&str> -> Option<Callee> ! none @ c shared, named shared, owner shared
path_text : &Expr -> Option<String> ! none @ __vlt_a0 shared
last_segment : &str -> &str @ path owned
starts_upper : &str -> bool @ word shared
held_of : &Check -> &Expr -> Option<Held> ! none @ c owned, __vlt_a1 shared
lookup : &Check -> &str -> Option<Held> ! none @ c shared, named shared
consume : &mut Check -> usize -> () @ c shared, id shared
bind : &mut Check -> &str -> String -> bool -> Span -> () ! mut c @ c unique, named shared, ty owned, wrapped owned, at owned
described : &Held -> String @ h shared
report : &mut Check -> &Held -> String -> Span -> &str -> () @ c shared, h shared, shown shared, at shared, help shared
note : &mut Check -> String -> Span -> &str -> Vec<(Span, String)> -> () @ c shared, shown owned, at owned, help shared, related owned
Held.id field
Held.name field
Held.ty field
Held.wrapped field
Held.at field
Callee.name field
Callee.owner field
Callee.params field
Callee.ret field
Callee.receiver field
Callee.generics field
Taker.param field
Check.types field
Check.ctors field
Check.callees field
Check.held field
Check.next field
Check.log field
Check.loops field
Check.blocks field
Check.found field
Frame.label field
Frame.floor field
Frame.exits field
hash vh1:4192525265da5226d6d9757bc74b4cf359e5949cca02788b0c14c3bbd43e3802 check
