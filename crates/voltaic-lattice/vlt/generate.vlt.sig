# voltaic 2 signature sidecar — generated, do not edit
judged : &crate::driver::Outcome -> Inferred -> Ty @ outcome shared, self owned
declared : Inferred -> Option<Ty> ! none @ self owned
self_free : &Ty -> &Inferred -> Ty @ t owned, definition shared
find : &str -> Report -> Option<&Inferred> ! none @ name shared, self shared
walk : &Program -> Report @ program shared
published_constants : &Program -> Vec<(String, Ty)> @ program shared
infer_all : &Program -> &[(String, Ty)] -> &[(String, Signature, Vec<String>)] -> &[(String, Signature)] -> &crate::declarations::Declarations -> (Store, Vec<Inferred>) ! mut scope @ program shared, globals shared, schematic shared, generic shared, known shared
prelude_constructors : &Program -> &mut Store -> Vec<(String, Scheme)> @ program shared, store shared
declares_constructor : &Program -> &str -> bool @ program shared, name shared
templates : &Program -> &crate::declarations::Declarations -> Vec<(String, Signature, Vec<String>)> @ program shared, known shared
scope_of : &[(String, Signature, Vec<String>)] -> &[(String, Ty)] -> bool -> &mut Store -> Scope @ schematic shared, globals shared, deep shared, store shared
generic_functions : &Program -> &[String] -> Vec<(String, Signature)> @ program shared, skipped shared
generic_schemes : &[(String, Signature)] -> &mut Store -> Vec<(String, Scheme)> @ generic shared, store shared
quantified : &Ty -> &[(String, Ty)] -> &mut Store -> Ty @ t shared, variables shared, store shared
mentions : &str -> &str -> bool @ text shared, word shared
separates : char -> bool @ c shared
constructors_under : &Signature -> &crate::declarations::Declarations -> &mut Store -> Vec<(String, Variable)> @ sig shared, known shared, store shared
grown_globals : &[Inferred] -> &crate::driver::Outcome -> &[(String, Ty)] -> &[String] -> Vec<(String, Ty)> @ definitions shared, outcome shared, globals shared, skipped shared
raise_receivers : &mut [Inferred] -> &Program -> () @ definitions shared, program shared
written_globals : &Program -> &[String] -> Vec<(String, Ty)> @ program shared, skipped shared
raise_rows : &mut [Inferred] -> &Program -> () @ definitions shared, program shared
row_table : &[Inferred] -> Vec<(String, crate::row::Row)> @ definitions shared
join_into : &mut [Inferred] -> &str -> &crate::row::Row -> bool @ definitions shared, name shared, reached shared
call_edges : &Program -> Vec<(String, String, String)> @ program shared
methods_of : &Item -> Vec<&voltaic_ast::FnDecl> @ item shared
receiver_mode : &[Inferred] -> &str -> Option<crate::mode::Mode> ! none @ definitions shared, name shared
raise_in : &mut [Inferred] -> &str -> &str -> crate::mode::Mode -> bool @ definitions shared, caller shared, binder shared, needed shared
one : &voltaic_ast::FnDecl -> Option<&str> -> &mut Store -> &Scope -> &[(String, Variable)] -> Inferred @ f shared, owner shared, store shared, scope shared, under owned
is_published : &Visibility -> bool @ visibility shared
modes_of : &voltaic_ast::Signature -> &[voltaic_ast::Clause] -> Vec<(String, crate::mode::Mode)> @ sig shared, clauses owned
written_modes_of : &voltaic_ast::Signature -> Vec<(String, crate::mode::Mode)> @ sig shared
row_of : &voltaic_ast::Signature -> &[voltaic_ast::Clause] -> crate::row::Row ! mut found @ sig shared, clauses shared
signature_type : &voltaic_ast::Signature -> Option<&str> -> Option<Ty> ! none @ sig shared, owner shared
clause_type : &[voltaic_ast::Clause] -> &mut Store -> &Scope -> Ty @ clauses shared, store shared, env shared
where_scope : &[voltaic_ast::Stmt] -> &mut Store -> &Scope -> Scope @ wheres shared, store shared, env shared
block_type : &Block -> &mut Store -> &Scope -> Ty @ block owned, store owned, env owned
plain_statement : &Expr -> &mut Store -> &mut Scope -> Ty @ e owned, store owned, env owned
expr_type : &Expr -> &mut Store -> &Scope -> Ty @ e owned, store owned, env owned
tuple_type : &[Expr] -> &mut Store -> &Scope -> Ty @ items shared, store shared, env shared
holds_do : &Expr -> bool @ e shared
do_type : &Block -> Span -> &mut Store -> &Scope -> Ty @ body shared, span shared, store shared, env shared
deep_block : &Block -> &mut Store -> &Scope -> Ty @ block shared, store shared, env shared
statement_type : &Expr -> &mut Store -> &mut Scope -> Ty @ e owned, store owned, env owned
bind_statement : &voltaic_ast::Binding -> &mut Store -> &mut Scope -> Ty @ b shared, store shared, env shared
bind_pattern : &Pattern -> Ty -> &mut Store -> &mut Scope -> () @ pattern shared, seen owned, store owned, env owned
is_rest : &Pattern -> bool @ pattern shared
binds : &str -> bool @ name shared
condition_scope : &voltaic_ast::Condition -> &mut Store -> &mut Scope -> () @ condition shared, store shared, env shared
widened : &Expr -> bool @ e shared
deeper : &Expr -> &mut Store -> &Scope -> Ty @ e shared, store owned, env owned
over_function : &Expr -> Ty -> &mut Store -> &Scope -> () @ function shared, field owned, store owned, env owned
is_method_ref : &Expr -> bool @ e shared
each : &[Expr] -> &mut Store -> &Scope -> Ty @ items shared, store shared, env shared
str_ref : Ty
binary_type : BinaryOp -> Ty -> Ty -> voltaic_ast::Span -> &mut Store -> Ty @ op shared, left owned, right owned, span shared, store shared
is_comparison : BinaryOp -> bool @ op shared
is_arithmetic : BinaryOp -> bool @ op shared
lookup : &str -> Span -> &mut Store -> &Scope -> Ty @ name shared, span shared, store owned, env shared
GLOBAL_ROUNDS : u32
Inferred.name field
Inferred.ty field
Inferred.row field
Inferred.modes field
Inferred.written field
Inferred.written_modes field
Inferred.published field
Inferred.owner field
Inferred.span field
Inferred.judged method
Inferred.declared method
Report.store field
Report.definitions field
Report.known field
Report.constants field
Report.find method
Scope.values field
Scope.schemes field
Scope.generic field
Scope.deep field
