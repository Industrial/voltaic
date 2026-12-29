# voltaic interface 1.0 — generated, do not edit
edition 4.0
declared : Inferred -> Option<Ty> ! none @ it shared
judged : Inferred -> &crate::driver::Outcome -> Ty @ it shared, outcome shared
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
is_published : &Visibility -> bool @ __vlt_a0 shared
unsized : &Ty -> bool ! diverge @ ty shared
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
Inferred.declared method
Inferred.judged method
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
hash vh1:113da62f95f4c5a35a9ccfdf13de8c23e8cf81a0fa42eae7bc2526c0e4d7620c Inferred
hash vh1:902bd1b35da709ffa5ea8df63e2276fa182ca49f5efff516aa7ab69441bc32df Inferred::declared
hash vh1:2a999d7486272163097ead983ea3428ae217c97eb25ade9dafe4e23e675686ba Inferred::judged
hash vh1:36a7794db447ec70ce88c041ea4fc3c6db82a4175c9d929c74cc966a67350df3 Inferred::inferred_receiver
hash vh1:bb504ed6756b6d67d58bac4b06ffef99fd07d0178eaa9a197278debb6ea4033e Inferred::receiver
hash vh1:e27068615bbac1cd5df9d12338206460305c8365d1fdf67fbbf06ba644494fe4 Inferred::shown_modes
hash vh1:0811b66abc396672e26a145f0a5899476d3f7cb63b79771408634edcb539dbca Report
hash vh1:c3747edb831a42c57dfa2c2458cef5aa02c93cf2da6c6de4b7f5513ff8259272 Report::find
hash vh1:3aca6affa7eb28344fb4c5b01688409cd4a1ffdfdd0f7458a88f909db72ba081 Report::receivers
hash vh1:112421fbae0e2639ad43dce9f7fd7b7ce02bd966cfd4577bc74b1481bcf993d1 GLOBAL_ROUNDS
hash vh1:e2174d04dda2cdbab903a21c3dea0b4c26e54b5860b85ca210fd55927ca0130b walk
hash vh1:9d19343a14692b6a1f1b1b57f0cdc268d672066dcbe6bba0a5847fc5f842bbed walk_with
hash vh1:8ff2b59a7f6cbc4ee88862a6bc3033b48101aa8f447bae6087a553b16e6b7f42 one
hash vh1:1740492b59c28c27e46d2f06c3213c202fa21bd955947e878c36163ee78e64c1 signature_type
hash vh1:b0433918ac93e9e03d47b901cd08b3366aa7758762ba79384095d71472cd718b block_type
hash vh1:dd9b1b7b9549256215297ecbe683a59cb3d21a750b52a880f68f0ad0073e6ad2 tail_type
hash vh1:13e911db2ad98c8be568693dfda77a9bbde23ff20195e05066d9e052c0b6717f plain_statement
hash vh1:8708cd1629c0b590ff13eacc17255dd5853b61d4233df68003c033b681a0484d expr_type
