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
hash vh1:d4bf793f09a149591b0f3e31bd373441d965b9a7f8b81b6e29130c65b8778cdf tried_type
hash vh1:cb41cdc6b9a9f1f8f40dd7da6e34733da29d708b1baddb4e42e83ef19c38fad4 record_type
hash vh1:cc33cbe5d49890c592fda0763a395c7aa5a557c0ac467c9c5b5e33ed7248e295 tuple_type
hash vh1:8f9bb579115e62ae71010f1e8938de85194c3706ddf65446963ad1942c61946a holds_do
hash vh1:f7ab556c0d3350f884f38e28cae8c93a64296d8314dd1ddab8a50613c16053ce do_type
hash vh1:b020c858235966035f80c7ddb42c93090cda69a8e1ebeb5d8cadd53ea42d4fe1 deep_block
hash vh1:d48fd52a7599927a5be071989305c7f6a34e3447ba25d74b4d1f5adfc1d08e7b statement_type
hash vh1:903b281c5467f5ac8d0d7ae83a5067f5c01135925a69cd74704edcd240e53b8f bind_statement
hash vh1:3e321012387fb90ab6a3a55db538dd62c0cfee0e85c90ef3a0597bd2a4406160 condition_scope
hash vh1:69542c8688b164f51b5f00cda602333590c974e25a9b379c1bda5a97fdf3b7d0 widened
hash vh1:d5970de55962f6a109e271451c11a82ed98a58808ae84ca6cc11c6de5e676359 deeper
hash vh1:00461a6d22625ae82f9f98d04ff2eb00d014c37dff4065069a52f0b4258f8f40 method_result
hash vh1:ff35a71767ccb414a8aeff3c44d4aab0472e7da09bd6896c1bbb2727f0fec874 called_method
hash vh1:f6add007b4b09bdb4e1dcfc69b2d2024af4a6020b7385550da8e1086400055ef arguments
hash vh1:ff68cc254d70aac9ada783cb9d7a8a263f5f75410ab4b128a0aff117c6e87a8b is_method_ref
hash vh1:c0c817dd04b632c499425e3125f31c8fdfb3815d184fa8a4556548162776cad5 str_ref
