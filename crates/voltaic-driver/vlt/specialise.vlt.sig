# voltaic 2 signature sidecar — generated, do not edit
finish : Rewrites -> (Vec<Unresolved>, Vec<Pair>) ! none + mut at + mut depth + mut i + diverge @ it shared
classes_inside : Rewrites -> Vec<&str> @ it shared
context_at : Rewrites -> &str -> Option<&str> ! none @ it shared, constructor shared
shown_inside : Rewrites -> String @ it shared
called : Rewrites -> &Expr -> &[Expr] -> bool -> Span -> Option<Expr> ! none + mut at + mut depth + mut i + diverge @ it shared, callee shared, args shared, is_dollar owned, span owned
shadow : Rewrites -> Vec<(String, Span)> -> () @ it shared, names shared
borrow_from : Rewrites -> Vec<(String, String)> -> () @ it shared, names shared
role : Rewrites -> &str -> Span -> Option<Role> ! none @ it shared, name shared, at shared
site : Rewrites -> Span -> Option<Option<String>> ! none @ it shared, span shared
site_all : Rewrites -> Span -> Option<Vec<Option<String>>> ! none @ it shared, span shared
oracle : Rewrites -> Option<&str> -> &str -> Option<&Oracle> ! none @ it shared, wanted shared, constructor shared
candidates : Rewrites -> Option<&str> -> &str -> Vec<&Oracle> @ it shared, wanted shared, constructor shared
declares : Rewrites -> Option<&str> -> &str -> bool @ it shared, wanted shared, constructor shared
owners : Rewrites -> &str -> &str -> Vec<String> @ it shared, name shared, constructor shared
refuse : Rewrites -> Code -> String -> Span -> &str -> () @ it shared, code owned, shown owned, span owned, name shared
replacement : Rewrites -> &Expr -> Option<Expr> ! none + mut at + mut depth + mut i + diverge @ it shared, e shared
pure_call : Rewrites -> &Oracle -> &Ident -> &[Expr] -> Option<Expr> ! none @ it shared, oracle shared, id shared, args shared
bind_call : Rewrites -> &Oracle -> &Ident -> &[Expr] -> Span -> Option<Expr> ! none + mut at + mut depth + mut i + diverge @ it shared, oracle shared, id shared, args shared, span owned
lowered : Rewrites -> &Block -> Span -> Option<Expr> ! none @ it shared, body owned, span owned
awaited_at : Rewrites -> Span -> Option<&str> -> bool ! none @ it shared, span shared, head shared
statement_at : Rewrites -> Span -> Option<&str> -> bool ! none @ it shared, span shared, head shared
parameter_at : Rewrites -> Span -> Option<&str> -> Option<String> ! none @ it shared, span shared, head shared
new : Vec<(String, Vec<String>)> -> Vec<(String, String)> -> &[Oracle] -> Vec<(String, String)> -> Vec<(Span, Vec<Option<String>>)> -> Option<(String, Vec<(String, String)>)> -> Rewrites @ templates owned, members owned, oracles shared, declared owned, sites owned, inside owned
specialise : &mut Program -> &Store -> &Outcome -> &Declarations -> &[Oracle] -> Vec<Unresolved> ! none + mut ? + mut at + mut copy + mut depth + mut f + mut first + mut grown + mut i + mut written + diverge @ program shared, store shared, outcome shared, published shared, oracles shared
bind_rows : &Expr -> &Expr -> Span -> Vec<Stmt> ! mut at + mut depth + mut i + diverge @ m shared, f shared, at owned
row : Expr -> Span -> Stmt @ expr owned, at owned
oracles_for : &Template -> &[String] -> &[Oracle] -> Option<Vec<&Oracle>> ! none @ template shared, constructors shared, oracles shared
instance_clash : &Template -> &[&Oracle] -> Option<String> ! none @ template shared, chosen shared
collisions : &[(String, String, String, Span)] -> &Program -> Vec<Unresolved> ! none + mut at + mut depth + mut i + diverge @ spelled shared, program shared
names_a_function : &Program -> &str -> bool @ program shared, name shared
rooted : Pair -> usize -> Pair @ pair shared, root owned
ordered : Vec<Unresolved> -> Vec<Unresolved> @ found shared
ordinary : &mut Program -> &[String] -> &Rewrites -> () ! none + mut ? + diverge @ program shared, kinded shared, plan shared
specialise_item : &mut Item -> &Rewrites -> () ! none + mut ? + diverge @ item shared, plan shared
mark_tail : &mut FnDecl -> &Rewrites -> () ! none + mut ? @ f shared, plan shared
mark_clause : &mut Clause -> Option<&str> -> &Rewrites -> () ! none + mut ? @ clause shared, head shared, plan shared
return_head : &str -> Option<String> ! none @ text shared
templates_named : &Program -> &[String] -> Vec<(String, Vec<String>)> @ program shared, kinded shared
templates_of : &Program -> &[String] -> Vec<Template> @ program shared, kinded shared
members_of : &Program -> &[String] -> Vec<(String, String)> @ program shared, kinded shared
sites_of : &Store -> &Outcome -> Vec<(Span, Vec<Option<String>>)> ! none @ store shared, outcome shared
ground_name : &Instantiation -> Option<String> ! none @ site shared
copy_sites : &Program -> &Template -> &FnDecl -> &Declarations -> Vec<(Span, Vec<Option<String>>)> ! none + mut f @ pristine shared, template shared, copy shared, published shared
encloses : Span -> Span -> bool @ outer shared, inner shared
copied : &Template -> &[&Oracle] -> FnDecl ! none + mut at + mut copy + mut depth + mut i + mut written + diverge @ template shared, chosen shared
spelled : &str -> &str -> &Oracle -> String ! none + mut at + mut depth + mut i + diverge @ text shared, variable shared, oracle shared
spelled_at : &str -> &str -> &str -> &[String] -> String ! mut at + mut depth + mut i + diverge @ text owned, variable owned, constructor owned, rest owned
at_instance : &mut FnDecl -> &str -> &voltaic_ast::TypeApp -> Option<&Lowering> -> () ! mut at + mut constructor + mut depth + mut i + mut rest + mut written + diverge @ f shared, variable shared, target shared, lowering shared
spelled_for : &str -> &str -> &str -> &[String] -> bool -> String ! mut at + mut depth + mut i + diverge @ text owned, variable owned, constructor owned, rest owned, element shared
unwrapped : &str -> &str -> String ! mut at + mut depth + mut i + diverge @ text shared, variable shared
applied_trait : &str -> &str -> &str -> String ! mut at + mut depth + mut i + diverge @ text shared, variable shared, opening shared
place : &mut Program -> Vec<(String, FnDecl)> -> () ! mut copy + mut first @ program shared, copies shared
copy_name : &str -> &[String] -> String @ name shared, constructors shared
snake : &str -> String @ text shared
applied : &str -> &str -> &str -> &[String] -> String ! mut at + mut depth + mut i + diverge @ text shared, variable shared, head shared, rest shared
names_at : &[char] -> usize -> &[char] -> bool @ chars shared, at shared, wanted shared
closing : &[char] -> usize -> Option<usize> ! none + mut at + mut depth + diverge @ chars shared, open shared
inlined : &Pure -> &Expr -> Expr @ pure shared, value shared
rewrite_site : &mut Expr -> &Rewrites -> () ! mut ? + mut at + mut depth + mut i + diverge @ e shared, plan shared
substitute_site : &mut Expr -> &Argument -> () ! mut ? + mut field @ e shared, argument shared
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
Rewrites.finish method
Rewrites.context_at method
Rewrites.shown_inside method
Rewrites.called method
Rewrites.shadow method
Rewrites.borrow_from method
Rewrites.role method
Rewrites.site method
Rewrites.site_all method
Rewrites.oracle method
Rewrites.candidates method
Rewrites.declares method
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
