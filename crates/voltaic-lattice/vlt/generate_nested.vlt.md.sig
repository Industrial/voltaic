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
hash vh1:f5d7f298968b04cc9bbbb25c99209062a0f62294985f75167bc39cf01f9f3bba tried_type
hash vh1:163997aff8a1b54c31d3e6338c86bc0525594dd4bc263848db6f21352f036cca record_type
hash vh1:87c9f58054adc6554630bb214ce1d66b1e7e362ef5d7191fc18c3c14c53d73d5 tuple_type
hash vh1:8f9bb579115e62ae71010f1e8938de85194c3706ddf65446963ad1942c61946a holds_do
hash vh1:a4ff6fc8ca6be4694489677a9c6f3b8e9fed0e51de0c5e989543ed98633d211e do_type
hash vh1:cd83332399859a13ad2482b6fd4eaad2a81f26d4566fa120f9d67948ed9a9abd deep_block
hash vh1:fb2f91a8f05ebfe7b5796bf137a82337e5ee25cc49dd5a871ea3bd643f2f4206 statement_type
hash vh1:c5ac3fd939145f2cace37e739f0817711d6802f78e91efde67d1a595f34f43ac bind_statement
hash vh1:6605e86d2231f5b89ec3a78340bc17cc4393ba9b6ab31d738119f3c102c1041c condition_scope
hash vh1:69542c8688b164f51b5f00cda602333590c974e25a9b379c1bda5a97fdf3b7d0 widened
hash vh1:993c2fa1db15cea6d02903b6cf16197b6f828935bb832c606806d64c58df8a4a deeper
hash vh1:445ce09390af863ade57293818958695c630b2b5b364ca9e70ede110c2a00cd0 method_result
hash vh1:53519ddc242d3d3a885afbd02a93324bbac86066e874df47ab870955b887b260 called_method
hash vh1:e53fda1060129da6b88aa22c73af43180daf371703244e476ed9cebabd2b6813 arguments
hash vh1:ff68cc254d70aac9ada783cb9d7a8a263f5f75410ab4b128a0aff117c6e87a8b is_method_ref
hash vh1:575f7e4f93ec59a6450cba2fd8bde6f35fad78bd56cef48dfaba5195afe570ec str_ref
