# voltaic 2 signature sidecar — generated, do not edit
finish : Rewrites -> (Vec<Unresolved>, Vec<Pair>) @ it owned
classes_inside : Rewrites -> Vec<&str> @ it shared
context_at : Rewrites -> &str -> Option<&str> ! none @ it shared, constructor shared
shown_inside : Rewrites -> String @ it shared
called : Rewrites -> &Expr -> &[Expr] -> bool -> Span -> Option<Expr> ! none @ it shared, callee shared, args owned, is_dollar owned, span owned
copy_called : Rewrites -> &Ident -> Vec<String> -> &[Expr] -> bool -> Span -> Option<Expr> ! none @ it shared, id shared, constructors owned, args shared, is_dollar owned, span owned
shadow : Rewrites -> Vec<(String, Span)> -> () @ it shared, names shared
borrow_from : Rewrites -> Vec<(String, String)> -> () @ it shared, names shared
role : Rewrites -> &str -> Span -> Option<Role> ! none @ it shared, name shared, at shared
site : Rewrites -> Span -> Option<Option<String>> ! none @ it shared, span shared
site_all : Rewrites -> Span -> Option<Vec<Option<String>>> ! none @ it shared, span shared
oracle : Rewrites -> Option<&str> -> &str -> Option<&Oracle> ! none @ it shared, wanted shared, constructor shared
candidates : Rewrites -> Option<&str> -> &str -> Vec<&Oracle> @ it shared, wanted shared, constructor shared
declares : Rewrites -> Option<&str> -> &str -> bool @ it shared, wanted shared, constructor shared
declares_bind : Rewrites -> Option<&str> -> &str -> bool @ it shared, wanted shared, constructor shared
owners : Rewrites -> &str -> &str -> Vec<String> @ it shared, name shared, constructor shared
refuse : Rewrites -> Code -> String -> Span -> &str -> () @ it shared, code owned, shown owned, span owned, name shared
replacement : Rewrites -> &Expr -> Option<Expr> ! none @ it shared, e shared
pure_call : Rewrites -> &Oracle -> &Ident -> &[Expr] -> Span -> Option<Expr> ! none @ it shared, oracle shared, id shared, args shared, span owned
bind_call : Rewrites -> &Oracle -> &Ident -> &[Expr] -> Span -> Option<Expr> ! none @ it shared, oracle shared, id shared, args shared, span owned
lowered : Rewrites -> &Block -> Span -> Option<Expr> ! none @ it shared, body owned, span owned
awaited_at : Rewrites -> Span -> Option<&str> -> bool @ it shared, span shared, head shared
statement_at : Rewrites -> Span -> Option<&str> -> bool @ it shared, span shared, head shared
parameter_at : Rewrites -> Span -> Option<&str> -> Option<String> ! none @ it shared, span shared, head shared
new : Vec<(String, Vec<String>)> -> Vec<(String, String)> -> &[Oracle] -> Vec<(String, String)> -> Vec<(Span, Vec<Option<String>>)> -> Option<(String, Vec<(String, String)>)> -> Rewrites @ templates owned, members owned, oracles shared, declared owned, sites owned, inside owned
specialise : &mut Program -> &Store -> &Outcome -> &Declarations -> &[Oracle] -> Vec<Unresolved> ! mut at + mut grown + diverge @ program shared, store shared, outcome shared, published shared, oracles shared
bind_rows : &Expr -> &Expr -> Span -> Vec<Stmt> @ m shared, f shared, at owned
row : Expr -> Span -> Stmt @ expr owned, at owned
MAX_PAIRS : usize
Argument.param field
Argument.value field
Pair.template field
Pair.constructors field
Pair.span field
Pair.root field
Role.0 field
Template.name field
Template.bounds field
Template.decl field
Template.at field
Rewrites.templates field
Rewrites.members field
Rewrites.oracles field
Rewrites.declared field
Rewrites.sites field
Rewrites.inside field
Rewrites.shadowed field
Rewrites.borrowed field
Rewrites.pairs field
Rewrites.open field
Rewrites.named field
Rewrites.called field
Rewrites.tails field
Rewrites.lifted field
Rewrites.finish method
Rewrites.context_at method
Rewrites.shown_inside method
Rewrites.called method
Rewrites.copy_called method
Rewrites.shadow method
Rewrites.borrow_from method
Rewrites.role method
Rewrites.site method
Rewrites.site_all method
Rewrites.oracle method
Rewrites.candidates method
Rewrites.declares method
Rewrites.declares_bind method
Rewrites.owners method
Rewrites.refuse method
Rewrites.replacement method
Rewrites.pure_call method
Rewrites.bind_call method
Rewrites.lowered method
Rewrites.awaited_at method
Rewrites.statement_at method
Rewrites.parameter_at method
Rewrites.new method
