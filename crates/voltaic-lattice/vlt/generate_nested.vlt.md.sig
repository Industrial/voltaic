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
hash vh1:9c4f2ad927c28a1cfd2d6bb052979e336672efb0c43692f41646af8e7ac16871 tried_type
hash vh1:9a91c1825aa74bfdf20735c1fdf252ff18d8a0b2ab046a6c5d21236c36673d70 record_type
hash vh1:b4c22885994a6646c80bfc1c63ddbc1ecbe08a923a199b080b083a72ea58cdec tuple_type
hash vh1:8f9bb579115e62ae71010f1e8938de85194c3706ddf65446963ad1942c61946a holds_do
hash vh1:179cc6c5341e44d86eb242f3c1526fef67a049a785d73631772b41f290521083 do_type
hash vh1:69534db6e87942b45ac37b1f7349951c40006e582ea6b8a2c4a2366928b740ac deep_block
hash vh1:34fc4594cbe654ca61e5b01ebab00924a514fb46551767b53d6fe65cefd67860 statement_type
hash vh1:0180d23275f938979118452adc362308dec0b92f0382e73a247c53560f6cc6d2 bind_statement
hash vh1:efb7831d3ca6c8cc51c7354944b4008ee2da16ff794d94dd331ca253be037027 condition_scope
hash vh1:69542c8688b164f51b5f00cda602333590c974e25a9b379c1bda5a97fdf3b7d0 widened
hash vh1:59bdd99d03903251c138ed74bb69783c78f6f9ac7c318aa1e99ac3ac1efe82eb deeper
hash vh1:28a7289cb5fe3425e0da9bee334efb4d12319e6e6bcaf9df2889e66b56ca1653 method_result
hash vh1:0695311840cb17497c442b2a1882ec87fd19610b8b7d1a2a80fabe2150ac7d71 called_method
hash vh1:9c8893dbca79511c6c35cb3456db801c87f829a41ca2f65f8a50c674b599d3e3 arguments
hash vh1:ff68cc254d70aac9ada783cb9d7a8a263f5f75410ab4b128a0aff117c6e87a8b is_method_ref
hash vh1:c0c817dd04b632c499425e3125f31c8fdfb3815d184fa8a4556548162776cad5 str_ref
