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
hash vh1:f86faa85fcde9cba7be5f5b257eb0bb247fb5223f5dd92be785f02618924e622 tried_type
hash vh1:e24cbb3da922c5327f7fd6a87e513f0afbded550144bb4e972b3c577cebfc89d record_type
hash vh1:a6ec2098572a6f4f9589b265c19400bc30305525ab77c5c46fc7b52a61389616 tuple_type
hash vh1:8f9bb579115e62ae71010f1e8938de85194c3706ddf65446963ad1942c61946a holds_do
hash vh1:1de62c2021175042566ec7449d310f1df16e34242660e7c27f08a3d05710e6d7 do_type
hash vh1:f41ea9cdc4d477b908b0e9668bcef858897a726c2d01a29169b51aa41d8c970c deep_block
hash vh1:6a45f798da2dcf1c39775737fdd3769050b442e0b7d27926da07daff8b5b27e0 statement_type
hash vh1:b78244a8f0f66a1e45239ae32735389b9cdcef5068496777b56da32c547cee50 bind_statement
hash vh1:c591116a23a1c01664c530b2407b27f74f0d159a5cdfe846efe7cb135aefc9f8 condition_scope
hash vh1:69542c8688b164f51b5f00cda602333590c974e25a9b379c1bda5a97fdf3b7d0 widened
hash vh1:4d9a51af79b405994de091e1383a442b64768fbb262ec31aba9d0bb6e7d476aa deeper
hash vh1:fbe5a8bfebbab601bb4cd5d347355d0c8f10bae191fd8718b06702342ca442d0 method_result
hash vh1:9d75a745361518901c1be34f7aa1a4133b312ea8f2cdb735e2ff2637002717b8 called_method
hash vh1:f885c4fa66ab16505a67c8a6bb67c0c35194ac389b867d809f1810c33d4c50bd arguments
hash vh1:ff68cc254d70aac9ada783cb9d7a8a263f5f75410ab4b128a0aff117c6e87a8b is_method_ref
hash vh1:081b48b12812f529f429db716ae3ba6dd027acce67f84bd6e2df1b2807b0ed88 str_ref
