# voltaic interface 1.0 — generated, do not edit
edition 4.0
seeded : BTreeMap<String, String> -> Scope @ imports owned
enter : &mut Scope -> () @ scope shared
leave : &mut Scope -> () @ scope shared
bind_name : &mut Scope -> &str -> String ! mut scope @ scope unique, name shared
in_frame : &Scope -> &str -> Option<String> ! none @ scope shared, name shared
lookup : &Scope -> &str -> Option<String> ! none @ scope shared, name shared
binds_a_local : &str -> bool @ text shared
bind : &mut Scope -> &mut Ident -> bool -> () ! mut ident + mut scope @ scope shared, ident unique, reuse shared
refer : &mut Scope -> &mut Ident -> () ! mut ident @ scope shared, ident unique
respell_path : &mut Scope -> &str -> String @ scope shared, text shared
respell_type : &mut Scope -> &str -> String ! mut at + mut gap + diverge @ scope shared, text shared
respell_format : &Scope -> &str -> String ! mut at + mut depth + diverge @ scope shared, text shared
bind_pattern : &mut Scope -> &mut Pattern -> bool -> () ! mut ? + mut at + mut field + mut first + mut gap + mut ident + mut scope + mut ty + diverge @ scope shared, p shared, reuse shared
walk_block : &mut Scope -> &mut Block -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, block shared
walk_condition : &mut Scope -> &mut Condition -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, condition shared
walk_guard : &mut Scope -> &mut Guard -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, row shared
walk_type : &mut Scope -> &mut TypeExpr -> () ! mut at + mut gap + mut ty + diverge @ scope shared, ty unique
walk_typed : &mut Scope -> &mut Option<TypeExpr> -> () ! mut at + mut gap + mut ty + diverge @ scope shared, ty shared
undollar : &mut Expr -> () ! mut ? @ e shared
walk_binding : &mut Scope -> &mut Binding -> bool -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, b shared, reuse shared
walk_fn : &mut Scope -> &mut FnDecl -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, f shared
is_receiver : &Pattern -> bool @ __vlt_a0 shared
walk_clause : &mut Scope -> &mut Clause -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, clause shared
walk_where : &mut Scope -> &mut Expr -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, e shared
walk_exprs : &mut Scope -> &mut [Expr] -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, items shared
walk_expr : &mut Scope -> &mut Expr -> () ! mut ? + mut at + mut depth + mut field + mut first + mut gap + mut ident + mut param + mut scope + mut ty + diverge @ scope shared, e shared
canonical_call : &mut Expr -> () ! mut ? + diverge @ e shared
method_call : &mut Expr -> () ! mut ? @ e shared
wrapped : &mut Expr -> () ! mut ? + diverge @ arg shared
peeled : &Expr -> &Expr ! diverge @ e owned
atomic : &Expr -> bool @ __vlt_a0 shared
Scope.frames field
Scope.next field
Scope.imports field
Scope.free field
Scope.methods field
Scope.seeded method
hash vh1:db405ebd6c33765e779739f009231e860d818c36093294c963919c0d75a5539d Scope
hash vh1:3e41b2d6bf1e503b5a4cbaa94ed9b96b01e696351cec4206b99a1a2d986ce1ae Scope::seeded
hash vh1:7cc4da921585d9dc38ef73968f4132f4d9b46da3cbcac452ab3c0d09d0157b92 respell_path
hash vh1:ead137efe13c6261c77f17574ac44ec1709905a2030f86d86a012da8e736e6e6 respell_type
hash vh1:b904420d866d3b57c3c5427fb81c4023aa828f037f5faa34820443d8e1eb2b85 bind_pattern
hash vh1:522fbc153df6e4696d6e60ef916a6ae1cba94022a84828881df5dd0381d9f925 walk_block
hash vh1:29c1bca2c09e45976a894cc9a63deed0207fd3c366a22019da045a7e9b261270 walk_guard
hash vh1:71a91411b43a4028fa5c1302b5d536dd67dcc6245541ff4d9522d4b3c748d642 walk_fn
hash vh1:ddf0d494cab538188451b8b1e89ab6dc8557b82ca4fd29fe82421f9fe0156730 walk_exprs
hash vh1:ff851ef22c2654caa67b7620309c279435252be1bd0495b7f11426bbee9943b4 walk_expr
