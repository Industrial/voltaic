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
hash vh1:18424060a96057af40821059cde965ffa12b1620c4fb6fd9ffa864b7fb14c1ef respell_path
hash vh1:ec2b9c506a21efee249101a79c23eaa5f6b1824f5af2d134b726a8abd328f4dd respell_type
hash vh1:211ff615ca5c5590bde661287d3458101f970cd1ccf395a9e9d6f516441669d7 bind_pattern
hash vh1:0ab391b3038a94303e9286c754145234b569320fddb6e9764ce8bb1f4852fa37 walk_block
hash vh1:4a4b4a2c209f7077e056271dd45b8eedf811c6c48e9a6083dabf36f6135cdde5 walk_guard
hash vh1:ddc26fcc5e03b8af75ad9d2fd063385b58174b0fa5f823df6154309edd46be21 walk_fn
hash vh1:10a57e45141e1487da34b098f9bf15cbfe07c9400657f988f543eb744026d999 walk_exprs
hash vh1:c8763aa6b0356d643c8ce5d3d9fde3656ff1e5e6a503ce5c7e91501ebf0c0013 walk_expr
