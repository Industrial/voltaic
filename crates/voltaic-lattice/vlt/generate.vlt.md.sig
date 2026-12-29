# voltaic interface 1.0 — generated, do not edit
edition 4.0
declared : Inferred -> Option<Ty> ! none @ it shared
judged : Inferred -> &crate::driver::Outcome -> Ty @ it shared, outcome shared
stated : Inferred -> &crate::driver::Outcome -> Ty @ it shared, outcome owned
inferred_receiver : Inferred -> Option<crate::mode::Mode> ! none + diverge @ it shared
receiver : Inferred -> Option<crate::mode::Mode> ! none + diverge @ it shared
shown_modes : Inferred -> Vec<(String, crate::mode::Mode)> ! diverge @ it shared
self_free : &Ty -> &Inferred -> Ty @ t shared, definition shared
owned : &Ty -> Option<&str> -> Ty @ t owned, owner shared
find : Report -> &str -> Option<&Inferred> ! none + diverge @ it shared, name shared
receivers : Report -> Vec<(voltaic_ast::Span, String)> @ it shared
walk : &Program -> Report ! mut built + mut globals + mut last + mut plain + mut rounds + mut scope + mut united + mut valued + diverge @ program shared
walk_with : &Program -> &crate::declarations::Declarations -> Report ! mut built + mut globals + mut last + mut plain + mut rounds + mut scope + mut united + mut valued + diverge @ program owned, imported shared
published_constants : &Program -> Vec<(String, Ty)> @ program shared
infer_all : &Program -> &[(String, Ty)] -> &[(String, Signature, Vec<String>)] -> &[(String, Signature)] -> &crate::declarations::Declarations -> (Store, Vec<Inferred>) ! mut last + mut plain + mut scope + mut valued + diverge @ program shared, globals shared, schematic shared, generic shared, known shared
templates : &Program -> &crate::declarations::Declarations -> Vec<(String, Signature, Vec<String>)> @ program shared, known shared
scope_of : &[(String, Signature, Vec<String>)] -> &[(String, Ty)] -> bool -> &mut Store -> Scope @ schematic shared, globals shared, deep owned, store shared
constructors_under : &Signature -> &crate::declarations::Declarations -> &mut Store -> Vec<(String, Variable)> @ sig shared, known shared, store shared
grown_globals : &[Inferred] -> &crate::driver::Outcome -> &[(String, Ty)] -> &[String] -> Vec<(String, Ty)> @ definitions shared, outcome shared, globals shared, skipped shared
written_globals : &Program -> &[String] -> Vec<(String, Ty)> @ program shared, skipped shared
one : &voltaic_ast::FnDecl -> Option<&str> -> &mut Store -> &Scope -> &[(String, Variable)] -> Inferred ! mut last + mut plain + mut valued + diverge @ f shared, owner shared, store shared, scope shared, under shared
receiver_type : &str -> &Ty -> Ty @ spelled shared, hole shared
is_published : &Visibility -> bool @ __vlt_a0 shared
unsized : &Ty -> bool ! diverge @ ty shared
projected : &Ty -> bool ! diverge @ ty shared
modes_of : &voltaic_ast::Signature -> &[voltaic_ast::Clause] -> &[(String, Ty)] -> Vec<(String, crate::mode::Mode)> @ sig shared, clauses owned, globals shared
written_modes_of : &voltaic_ast::Signature -> Vec<(String, crate::mode::Mode)> ! diverge @ sig shared
signature_type : &voltaic_ast::Signature -> Option<&str> -> Option<Ty> ! none @ sig shared, owner shared
clause_type : &[voltaic_ast::Clause] -> &mut Store -> &Scope -> Ty ! mut last + mut plain + mut valued + diverge @ clauses shared, store shared, env shared
where_scope : &[voltaic_ast::Stmt] -> &mut Store -> &Scope -> Scope ! mut last + mut plain + mut valued + diverge @ wheres shared, store shared, env shared
block_type : &Block -> &mut Store -> &Scope -> Ty ! mut last + mut plain + mut valued + diverge @ block owned, store owned, env owned
tail_type : &Block -> Ty -> Ty ! mut plain + mut valued + diverge @ block shared, last owned
ends_as_statement : &Expr -> bool ! mut plain + mut valued + diverge @ e shared
loop_exits : &Block -> (bool, bool) ! mut plain + mut valued + diverge @ block shared
exits_of : &Expr -> (bool, bool) ! mut plain + mut valued + diverge @ e shared
plain_statement : &Expr -> &mut Store -> &mut Scope -> Ty ! mut last + mut plain + mut valued + diverge @ e owned, store owned, env owned
expr_type : &Expr -> &mut Store -> &Scope -> Ty ! mut last + mut plain + mut valued + diverge @ e shared, store shared, env shared
expr_shape : &Expr -> &mut Store -> &Scope -> Ty ! none + mut last + mut plain + mut valued + diverge @ e owned, store owned, env owned
GLOBAL_ROUNDS : u32
Inferred.name field
Inferred.ty field
Inferred.row field
Inferred.needs field
Inferred.modes field
Inferred.written field
Inferred.written_modes field
Inferred.receiverless field
Inferred.published field
Inferred.opaque field
Inferred.owner field
Inferred.span field
Inferred.ascribed field
Inferred.declared method
Inferred.judged method
Inferred.stated method
Inferred.inferred_receiver method
Inferred.receiver method
Inferred.shown_modes method
Report.store field
Report.definitions field
Report.known field
Report.constants field
Report.unions field
Report.globals field
Report.find method
Report.receivers method
hash vh1:5c7ea7bc1a762811fd604edb420b0e4eb3ac5ba36189827a5b19ef911ed51322 Inferred
hash vh1:42b325bb59566f9677e379a5394340659874fba10de30efc811a8a85a5fea821 Inferred::declared
hash vh1:c04c3c8c396b71a6073bed9937e90fa6f8b97a9c17be609d798313f95cb9fc08 Inferred::judged
hash vh1:8aafed0e3c7ee0acfa9cf4176d22be6fe7e2294817fdfedb64247f7610c86626 Inferred::stated
hash vh1:b11642c894ab642dfbcd0423b5164aac21a9b0846dfe6269c15dc1809d3a2c11 Inferred::inferred_receiver
hash vh1:b1bf0e04333b1f4cca461aa9ad0f802b31f1e68e8ab78f5cd8f2e65bb46f67e6 Inferred::receiver
hash vh1:21a1e3c93757de41bc96f3b5a4c00b011aaeff52bc66f33e958355a2eef18537 Inferred::shown_modes
hash vh1:0811b66abc396672e26a145f0a5899476d3f7cb63b79771408634edcb539dbca Report
hash vh1:2e43db3262d49747935cca5c57cf6328e2eca4873a1c08acb98213d6103e37db Report::find
hash vh1:3aca6affa7eb28344fb4c5b01688409cd4a1ffdfdd0f7458a88f909db72ba081 Report::receivers
hash vh1:112421fbae0e2639ad43dce9f7fd7b7ce02bd966cfd4577bc74b1481bcf993d1 GLOBAL_ROUNDS
hash vh1:98ccf0073bdee3a9624dde6d8066f5e290bf7a1d5c349d847db1bd607266354e walk
hash vh1:472e9b8965850a56439c646252e0552d757fb3f420cf956bd18461f236209529 walk_with
hash vh1:9ebfb5f63a84f3fc9d56ff953502986621ab7502ba049759b20379eb8e75f0d9 one
hash vh1:1740492b59c28c27e46d2f06c3213c202fa21bd955947e878c36163ee78e64c1 signature_type
hash vh1:5f897579797710dc8ef715380522c8460ea20c44a1e86e363e073a595fb8e86a block_type
hash vh1:dd9b1b7b9549256215297ecbe683a59cb3d21a750b52a880f68f0ad0073e6ad2 tail_type
hash vh1:7725a693bc9debad0cbd08e79c0d6aae0bcfb64682128e8a7db37a395674db7a plain_statement
hash vh1:9c7cd32b465978813975854652a321007137640462489570fa6d85aafb282f9d expr_type
