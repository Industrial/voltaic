# voltaic interface 1.0 — generated, do not edit
edition 4.0
resolves : Context -> &str -> bool @ it shared, name shared
path_of : Context -> &str -> Option<String> ! none @ it shared, name shared
span_of : Context -> Span -> Value @ it shared, at shared
function_names : &Program -> Vec<String> @ program shared
context_of : &Program -> &str -> &Path -> &[String] -> Context @ program owned, source shared, at shared, written shared
qualified : &FnDecl -> Option<&str> -> String @ f shared, target shared
skeleton_of : &Program -> &str -> &Path -> String -> &[String] -> Value ! mut best + mut inner + diverge @ program shared, source shared, at shared, shown shared, written shared
function_of : &FnDecl -> Option<&str> -> &Context -> &str -> Value ! mut best + mut inner + diverge @ f shared, target shared, context shared, shown shared
origin_of : &str -> Span -> &Context -> Option<Value> ! none + mut best @ name shared, at shared, context shared
template_of : &str -> &Context -> Option<String> ! none + mut best @ name shared, context shared
params_of : &FnDecl -> Vec<String> @ f shared
binders_of : &[voltaic_ast::Pattern] -> Vec<String> @ patterns shared
arm : Span -> Vec<Value> -> &Context -> Value @ at shared, nodes shared, context shared
node : &str -> Span -> &Context -> Map<String, Value> @ kind shared, at shared, context shared
put : &mut Map<String, Value> -> &str -> Value -> () @ into shared, key shared, value shared
strings : &[String] -> Value @ names shared
wheres_into : &[Stmt] -> &Context -> &mut Scope -> &mut Vec<Value> -> () ! mut best + mut inner + diverge @ wheres shared, context shared, scope shared, out shared
block_into : &Block -> &Context -> &mut Scope -> &mut Vec<Value> -> () ! mut best + mut inner + diverge @ block shared, context shared, scope shared, out shared
scoped_block : &Block -> &Context -> &Scope -> Vec<Value> ! mut best + mut inner + diverge @ block shared, context shared, scope shared
through : &Block -> &str -> &Context -> &Scope -> Vec<Value> ! mut best + mut inner + diverge @ block shared, method shared, context shared, scope shared
guard_into : &Guard -> &Context -> &mut Scope -> &mut Vec<Value> -> () ! mut best + mut inner + diverge @ row shared, context shared, scope shared, out shared
condition_into : &Condition -> &Context -> &mut Scope -> &mut Vec<Value> -> () ! mut best + mut inner + diverge @ condition shared, context shared, scope shared, out shared
nodes_of : &Expr -> &Context -> &Scope -> Vec<Value> ! mut best + mut inner + diverge @ e shared, context shared, scope shared
each_into : &[Expr] -> &Context -> &mut Scope -> &mut Vec<Value> -> () ! mut best + mut inner + diverge @ items shared, context shared, scope shared, out shared
arguments_of : &[Expr] -> &Context -> &Scope -> Value ! diverge @ args shared, context shared, scope shared
is_constructor : &str -> bool @ text shared
call_into : &Expr -> &[Expr] -> Span -> &Context -> &mut Scope -> &mut Vec<Value> -> () ! mut best + mut inner + diverge @ callee shared, args shared, at shared, context shared, scope shared, out shared
unknown_into : &str -> Span -> &Context -> &mut Vec<Value> -> () @ reason shared, at shared, context shared, out shared
bind_into : &str -> Vec<String> -> Vec<Value> -> Span -> &Context -> &mut Vec<Value> -> () @ form shared, names shared, value shared, at shared, context shared, out shared
bind_through : &str -> Option<&str> -> Vec<String> -> Vec<Value> -> Span -> &Context -> &mut Vec<Value> -> () @ form shared, method shared, names shared, value shared, at shared, context shared, out shared
loop_into : &str -> Vec<Value> -> Vec<Value> -> Span -> &Context -> &mut Vec<Value> -> () @ form shared, source shared, body shared, at shared, context shared, out shared
branch_into : Vec<Value> -> Vec<Value> -> Span -> &Context -> &mut Vec<Value> -> () @ condition shared, arms shared, at shared, context shared, out shared
expr_into : &Expr -> &Context -> &mut Scope -> &mut Vec<Value> -> () ! mut best + mut inner + diverge @ e shared, context shared, scope shared, out shared
outline : &Value -> String ! mut at + diverge @ function shared
placed : &Value -> String @ held shared
lines_of : &[Value] -> usize -> &mut String -> () ! mut at + diverge @ nodes shared, depth shared, out shared
described_origin : &Value -> String @ origin shared
texts : &Value -> &str -> Vec<String> @ one shared, key shared
described : &Value -> String @ one shared
VERSION : u64
Context.source field
Context.defined field
Context.written field
Context.external field
Context.imports field
Context.members field
Context.resolves method
Context.path_of method
Context.span_of method
Scope.arguments field
Scope.values field
Scope.functions field
Scope.method field
hash vh1:ab1bf7549d67da3eda291945ba50b27b321f8a04e420c36279b4dc59cac1008a VERSION
hash vh1:8688ffce33211057e8fbcb2d6549c3f091ff2d7b8e9095f80ec7f5ca5243d98c Context
hash vh1:3403a50e4bfcfc066b092f6056571042f93b48818be38cc8d29b97d5325c16b5 Context::resolves
hash vh1:a20b7045f49e0afc1b87558f78cc5eab79998f8e4c3b30b4f3af223ca11f259c Context::path_of
hash vh1:3488a09325db2fd94336cf61babc7badd21559ac58a63055d469737aa05dbd42 Context::span_of
hash vh1:0016d4f4e354b698a459f60a35f09042c42ddcb5470152b85e4e62aec420f400 function_names
hash vh1:7e7eb38c910a4e43e7bee2c76282d84b02951cad4942f0e02f921825966e7d0a context_of
hash vh1:d3c1d17fdb5c57be93c26400a0153793d8f08ac4faf96b1834d280606ab52771 skeleton_of
hash vh1:2156c7d47c67f690c0bb68fe558909edddd001ecad4428daa28fa3a1bbf3a78a function_of
hash vh1:424fa1ac45085648cb1a5282b9c4eab989ee1cebddf2ed42236fd8177be7876b outline
