# voltaic interface 1.0 — generated, do not edit
edition 4.0
tried_type : &Expr -> Span -> &mut Store -> &Scope -> Ty @ inner shared, span shared, store shared, env shared
record_type : &Expr -> &[voltaic_ast::FieldInit] -> Option<&Expr> -> Span -> &mut Store -> &Scope -> Option<Ty> ! none @ head shared, fields shared, base shared, span shared, store shared, env shared
field_type : &voltaic_ast::FieldInit -> &mut Store -> &Scope -> Ty @ field shared, store owned, env owned
constructor_path : &Expr -> Option<&str> ! none @ head shared
tuple_type : &[Expr] -> &mut Store -> &Scope -> Ty @ items shared, store shared, env shared
holds_do : &Expr -> bool @ __vlt_a0 shared
do_type : &Block -> Span -> &mut Store -> &Scope -> Ty @ body shared, span shared, store shared, env shared
deep_block : &Block -> &mut Store -> &Scope -> Ty ! mut last @ block owned, store shared, env shared
statement_type : &Expr -> &mut Store -> &mut Scope -> Ty @ e owned, store owned, env owned
bind_statement : &voltaic_ast::Binding -> &mut Store -> &mut Scope -> Ty @ b shared, store shared, env shared
condition_scope : &voltaic_ast::Condition -> &mut Store -> &mut Scope -> () @ condition shared, store shared, env shared
widened : &Expr -> bool @ __vlt_a0 shared
deeper : &Expr -> &mut Store -> &Scope -> Ty ! mut arrow + mut field @ e owned, store owned, env owned
over_function : &Expr -> Ty -> &mut Store -> &Scope -> () @ function shared, field shared, store shared, env shared
method_result : &Expr -> &[Expr] -> Vec<Ty> -> voltaic_ast::Span -> &mut Store -> &Scope -> Ty @ callee shared, args shared, typed owned, span owned, store owned, env owned
called_method : &str -> &Expr -> Vec<Ty> -> voltaic_ast::Span -> &mut Store -> &Scope -> Ty @ name shared, recv shared, args owned, span shared, store shared, env shared
arguments : &[Expr] -> bool -> &mut Store -> &Scope -> Vec<Ty> ! mut arrow @ items shared, trailing shared, store shared, env shared
argument_type : &Expr -> &mut Store -> &Scope -> Ty ! mut arrow @ e owned, store owned, env owned
typed_lambda : &Expr -> &mut Store -> &Scope -> (Ty, Ty) ! mut arrow @ e shared, store shared, env shared
without_unit : Vec<Ty> -> Vec<Ty> @ found owned
is_method_ref : &Expr -> bool @ __vlt_a0 shared
each : &[Expr] -> &mut Store -> &Scope -> Ty @ items shared, store shared, env shared
str_ref : Ty
hash vh1:ea88dce34bbf24b3a8b3eb1ffee01532e63eced74c931d050e4b2fde8b229e17 tried_type
hash vh1:7845921e7dee5883fc5c09b641329a20cc313436224bf896ca8754e7b0608ac0 record_type
hash vh1:2231bee0d1dfc121b8876fc6d3c7bd87b25975973a6bb505b7dabc0393560452 tuple_type
hash vh1:8f9bb579115e62ae71010f1e8938de85194c3706ddf65446963ad1942c61946a holds_do
hash vh1:6121f5e5f0e9f7eaad4e27d20326214f6562f92621aa9e9b8c644aaa55c19c1b do_type
hash vh1:4000013721703af6fc409e5870d935da96413ace841e2fc491d4293a83eba606 deep_block
hash vh1:f2b591e1aada5347f57bcb40cad22cbe062a0529c0f609f89a20a82523cc38d5 statement_type
hash vh1:3fb34561073d2161a14a15b1fc865f73d1c6447182affd14a1a753ff4753d0c2 bind_statement
hash vh1:f616aa5847d2f659edd15fba0bc5b96e6b45ea1f5e4b464b31346c84f99447a4 condition_scope
hash vh1:69542c8688b164f51b5f00cda602333590c974e25a9b379c1bda5a97fdf3b7d0 widened
hash vh1:9f64e1d49cf6d30a099beadf080358b62db68023a71a977e0d0ac6fcde148f5c deeper
hash vh1:7d697ee2f5918edd26df7e7ae19194cedc755a446832360bf1272c8eb2366345 method_result
hash vh1:3400f64136e3c376fa6d7b6dc09dead57c621b479f7075b79398193a37b8b32e called_method
hash vh1:ecde058f955c94713101c647ef661988411a992bfa3b552a4cd2ff1d9d2139ed arguments
hash vh1:ff68cc254d70aac9ada783cb9d7a8a263f5f75410ab4b128a0aff117c6e87a8b is_method_ref
hash vh1:081b48b12812f529f429db716ae3ba6dd027acce67f84bd6e2df1b2807b0ed88 str_ref
