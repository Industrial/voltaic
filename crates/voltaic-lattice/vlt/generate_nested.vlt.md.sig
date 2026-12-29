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
hash vh1:0fd4949cc4c78daeb7b6289b9d0ce4f9e40bf3669e05dba6fb449e336b1a2dc1 tried_type
hash vh1:bb55c60d08d0dd091e180518483be1302eaf9c069c8a13fc9330da308e7b9fac record_type
hash vh1:70097265e92fe163a263aa38d1651c47b421c6355ca6570af435c045eae4e828 tuple_type
hash vh1:8f9bb579115e62ae71010f1e8938de85194c3706ddf65446963ad1942c61946a holds_do
hash vh1:6982e22e5b79c0e9fde1873fca252c68e6c8c8cc0d6086fe33b8a65bafb04c7f do_type
hash vh1:8f14ac07727d00cc59b85256a05b720fce5750e7ec64d2dfcc771b63db7b887e deep_block
hash vh1:801777af83e900dc648f67a7ea662d5b9fd028c4c9075baa219b7e40c7a114f5 statement_type
hash vh1:a3c6fe79dd6e3a3b891d8d5dc6a7b514375a089d2c4cc68471cc6b39ab840a4e bind_statement
hash vh1:95d13df6ca9b71c6c695c93640d0a4e5af6f241209e45305ca954bd979cc1f15 condition_scope
hash vh1:69542c8688b164f51b5f00cda602333590c974e25a9b379c1bda5a97fdf3b7d0 widened
hash vh1:8406b75527139c854f88a306807ac953215f4f20d7f1f3a8b94c0aee8ee6fbd7 deeper
hash vh1:4abcd125b9e37cafd2a2db0f713243f320423af4f5f5a176c173c62a3894b8f8 method_result
hash vh1:17db1752aa17c03aeefd5b1821a11ddc792f2fba37c57bc90f929b2da60ed021 called_method
hash vh1:d9c6dac407a92e762df0e3cd1b1a966ac74372cd73cbc39dafb5683bd53cd350 arguments
hash vh1:ff68cc254d70aac9ada783cb9d7a8a263f5f75410ab4b128a0aff117c6e87a8b is_method_ref
hash vh1:c0c817dd04b632c499425e3125f31c8fdfb3815d184fa8a4556548162776cad5 str_ref
