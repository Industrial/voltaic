# voltaic 2 signature sidecar — generated, do not edit
declared : Inferred -> Option<Ty> ! none @ self owned
judged : &crate::driver::Outcome -> Inferred -> Ty @ outcome shared, self owned
self_free : &Ty -> &Inferred -> Ty @ t owned, definition shared
owned : &Ty -> Option<&str> -> Ty @ t owned, owner shared
find : &str -> Report -> Option<&Inferred> ! none @ name shared, self shared
walk : &Program -> Report ! mut built + mut field + mut found + mut globals + mut last + mut rounds + mut scope @ program shared
published_constants : &Program -> Vec<(String, Ty)> @ program shared
infer_all : &Program -> &[(String, Ty)] -> &[(String, Signature, Vec<String>)] -> &[(String, Signature)] -> &crate::declarations::Declarations -> (Store, Vec<Inferred>) ! mut field + mut found + mut last + mut scope @ program shared, globals shared, schematic shared, generic shared, known shared
prelude_constructors : &Program -> &mut Store -> Vec<(String, Scheme)> @ program shared, store shared
templates : &Program -> &crate::declarations::Declarations -> Vec<(String, Signature, Vec<String>)> ! none @ program shared, known shared
scope_of : &[(String, Signature, Vec<String>)] -> &[(String, Ty)] -> bool -> &mut Store -> Scope @ schematic shared, globals shared, deep owned, store shared
generic_functions : &Program -> &[String] -> Vec<(String, Signature)> ! none @ program shared, skipped shared
generic_schemes : &[(String, Signature)] -> &mut Store -> Vec<(String, Scheme)> @ generic shared, store shared
quantified : &Ty -> &[(String, Ty)] -> &mut Store -> Ty @ t shared, variables shared, store shared
mentions : &str -> &str -> bool @ text shared, word shared
separates : char -> bool @ c shared
constructors_under : &Signature -> &crate::declarations::Declarations -> &mut Store -> Vec<(String, Variable)> @ sig shared, known shared, store shared
grown_globals : &[Inferred] -> &crate::driver::Outcome -> &[(String, Ty)] -> &[String] -> Vec<(String, Ty)> @ definitions shared, outcome shared, globals shared, skipped shared
written_globals : &Program -> &[String] -> Vec<(String, Ty)> @ program shared, skipped shared
one : &voltaic_ast::FnDecl -> Option<&str> -> &mut Store -> &Scope -> &[(String, Variable)] -> Inferred ! mut field + mut found + mut last @ f shared, owner owned, store shared, scope shared, under shared
is_published : &Visibility -> bool @ __vlt_a0 shared
modes_of : &voltaic_ast::Signature -> &[voltaic_ast::Clause] -> Vec<(String, crate::mode::Mode)> @ sig shared, clauses owned
written_modes_of : &voltaic_ast::Signature -> Vec<(String, crate::mode::Mode)> @ sig shared
row_of : &voltaic_ast::Signature -> &[voltaic_ast::Clause] -> crate::row::Row ! mut found @ sig shared, clauses shared
signature_type : &voltaic_ast::Signature -> Option<&str> -> Option<Ty> ! none @ sig shared, owner shared
clause_type : &[voltaic_ast::Clause] -> &mut Store -> &Scope -> Ty ! mut field + mut found + mut last @ clauses shared, store shared, env shared
where_scope : &[voltaic_ast::Stmt] -> &mut Store -> &Scope -> Scope ! mut field + mut found + mut last @ wheres shared, store shared, env shared
block_type : &Block -> &mut Store -> &Scope -> Ty ! none + mut field + mut found + mut last @ block owned, store owned, env owned
plain_statement : &Expr -> &mut Store -> &mut Scope -> Ty ! none + mut field + mut found + mut last @ e owned, store owned, env owned
expr_type : &Expr -> &mut Store -> &Scope -> Ty ! none + mut field + mut found + mut last @ e owned, store owned, env owned
record_type : &Expr -> &[voltaic_ast::FieldInit] -> Option<&Expr> -> Span -> &mut Store -> &Scope -> Option<Ty> ! none + mut field + mut found + mut last @ head shared, fields shared, base shared, span shared, store shared, env shared
field_type : &voltaic_ast::FieldInit -> &mut Store -> &Scope -> Ty ! none + mut field + mut found + mut last @ field shared, store owned, env owned
constructor_path : &Expr -> Option<&str> ! none @ head shared
tuple_type : &[Expr] -> &mut Store -> &Scope -> Ty ! none + mut field + mut found + mut last @ items shared, store shared, env shared
holds_do : &Expr -> bool @ __vlt_a0 shared
do_type : &Block -> Span -> &mut Store -> &Scope -> Ty ! mut field + mut found + mut last @ body shared, span shared, store shared, env shared
deep_block : &Block -> &mut Store -> &Scope -> Ty ! none + mut field + mut found + mut last @ block shared, store shared, env shared
statement_type : &Expr -> &mut Store -> &mut Scope -> Ty ! none + mut field + mut found + mut last @ e owned, store owned, env owned
bind_statement : &voltaic_ast::Binding -> &mut Store -> &mut Scope -> Ty ! mut field + mut found + mut last @ b shared, store shared, env shared
bind_pattern : &Pattern -> Ty -> &mut Store -> &mut Scope -> () @ pattern shared, seen owned, store owned, env owned
is_rest : &Pattern -> bool @ __vlt_a0 shared
binds : &str -> bool @ name shared
condition_scope : &voltaic_ast::Condition -> &mut Store -> &mut Scope -> () ! mut field + mut found + mut last @ condition shared, store shared, env shared
widened : &Expr -> bool @ __vlt_a0 shared
deeper : &Expr -> &mut Store -> &Scope -> Ty ! none + mut field + mut found + mut last @ e shared, store owned, env owned
over_function : &Expr -> Ty -> &mut Store -> &Scope -> () ! mut field + mut found + mut last @ function shared, field owned, store owned, env owned
is_method_ref : &Expr -> bool @ __vlt_a0 shared
each : &[Expr] -> &mut Store -> &Scope -> Ty ! mut field + mut found + mut last @ items shared, store shared, env shared
str_ref : Ty
binary_type : BinaryOp -> Ty -> Ty -> voltaic_ast::Span -> &mut Store -> Ty @ op shared, left owned, right owned, span shared, store shared
is_comparison : BinaryOp -> bool @ __vlt_a0 shared
is_arithmetic : BinaryOp -> bool @ __vlt_a0 shared
lookup : &str -> Span -> &mut Store -> &Scope -> Ty @ name shared, span shared, store owned, env shared
GLOBAL_ROUNDS : u32
Inferred.name field
Inferred.ty field
Inferred.row field
Inferred.modes field
Inferred.written field
Inferred.written_modes field
Inferred.receiverless field
Inferred.published field
Inferred.opaque field
Inferred.owner field
Inferred.span field
Inferred.declared method
Inferred.judged method
Report.store field
Report.definitions field
Report.known field
Report.constants field
Report.find method
Scope.values field
Scope.schemes field
Scope.generic field
Scope.variants field
Scope.deep field
