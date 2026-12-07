# voltaic 2 signature sidecar — generated, do not edit
new : Vec<(String, Vec<String>)> -> Vec<(String, String)> -> &[Oracle] -> Vec<(String, String)> -> Vec<(Span, Vec<Option<String>>)> -> Option<(String, Vec<(String, String)>)> -> Rewrites @ templates owned, members owned, oracles shared, declared owned, sites owned, inside owned
finish : Rewrites -> (Vec<Unresolved>, Vec<Pair>) ! none + mut at + mut depth + mut i @ self shared
shadow : Vec<(String, Span)> -> Rewrites -> () @ names shared, self shared
role : &str -> Span -> Rewrites -> Option<Role> ! none @ name shared, at shared, self shared
site : Span -> Rewrites -> Option<Option<String>> ! none @ span shared, self shared
site_all : Span -> Rewrites -> Option<Vec<Option<String>>> ! none @ span shared, self shared
oracle : Option<&str> -> &str -> Rewrites -> Option<&Oracle> ! none @ wanted shared, constructor shared, self shared
candidates : Option<&str> -> &str -> Rewrites -> Vec<&Oracle> @ wanted shared, constructor shared, self shared
declares : Option<&str> -> &str -> Rewrites -> bool @ wanted shared, constructor shared, self shared
owners : &str -> &str -> Rewrites -> Vec<String> @ name shared, constructor shared, self shared
classes_inside : Rewrites -> Vec<&str> @ self shared
context_at : &str -> Rewrites -> Option<&str> ! none @ constructor shared, self shared
shown_inside : Rewrites -> String @ self shared
refuse : Code -> String -> Span -> &str -> Rewrites -> () @ code owned, shown owned, span owned, name shared, self shared
replacement : &Expr -> Rewrites -> Option<Expr> ! none + mut at + mut depth + mut i @ e shared, self shared
called : &Expr -> &[Expr] -> bool -> Span -> Rewrites -> Option<Expr> ! none + mut at + mut depth + mut i @ callee shared, args owned, is_dollar owned, span owned, self shared
pure_call : &Oracle -> &Ident -> &[Expr] -> Rewrites -> Option<Expr> ! none @ oracle shared, id shared, args shared, self shared
bind_call : &Oracle -> &Ident -> &[Expr] -> Span -> Rewrites -> Option<Expr> ! none + mut at + mut depth + mut i @ oracle shared, id shared, args shared, span owned, self shared
lowered : &Block -> Span -> Rewrites -> Option<Expr> ! none @ body owned, span owned, self shared
statement_at : Span -> Option<&str> -> Rewrites -> bool ! none @ span shared, head shared, self shared
specialise : &mut Program -> &Store -> &Outcome -> &Declarations -> &[Oracle] -> Vec<Unresolved> ! none + mut ? + mut at + mut copy + mut depth + mut end + mut f + mut first + mut grown + mut i + mut written @ program shared, store shared, outcome shared, published shared, oracles shared
bind_rows : &Expr -> &Expr -> Span -> Vec<Stmt> ! mut at + mut depth + mut i @ m shared, f shared, at owned
row : Expr -> Span -> Stmt @ expr owned, at owned
oracles_for : &Template -> &[String] -> &[Oracle] -> Option<Vec<&Oracle>> ! none @ template shared, constructors shared, oracles shared
instance_clash : &Template -> &[&Oracle] -> Option<String> ! none @ template shared, chosen shared
collisions : &[(String, String, String, Span)] -> &Program -> Vec<Unresolved> ! mut at @ spelled shared, program shared
names_a_function : &Program -> &str -> bool @ program shared, name shared
rooted : Pair -> usize -> Pair @ pair shared, root owned
ordered : Vec<Unresolved> -> Vec<Unresolved> @ found shared
ordinary : &mut Program -> &[String] -> &Rewrites -> () ! none + mut ? + mut end @ program shared, kinded shared, plan shared
specialise_item : &mut Item -> &Rewrites -> () ! none + mut ? + mut end @ item shared, plan shared
bound_in : &mut Item -> Vec<(String, Span)> ! mut end @ item shared
bound_in_fn : &mut FnDecl -> Vec<(String, Span)> ! mut end @ f shared
bound_fn : &mut FnDecl -> &RefCell<Vec<(String, Span)>> -> () ! mut end @ f shared, names shared
clause_scopes : &FnDecl -> &RefCell<Vec<(String, Span)>> -> () ! mut end @ f shared, names shared
scoped : Vec<String> -> Span -> &RefCell<Vec<(String, Span)>> -> () @ found shared, within owned, names shared
introduced : &Expr -> Vec<String> @ e shared
block_scopes : &Block -> &RefCell<Vec<(String, Span)>> -> () @ body shared, names shared
extent : &Block -> Span @ body shared
row_scopes : &Guard -> &RefCell<Vec<(String, Span)>> -> () @ row shared, names shared
condition_scopes : &Condition -> Span -> &RefCell<Vec<(String, Span)>> -> () @ condition shared, body shared, names shared
owned_blocks : &Expr -> Vec<&Block> @ e shared
bound_site : &Expr -> &RefCell<Vec<(String, Span)>> -> () ! mut end @ e shared, names shared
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
copied : &Template -> &[&Oracle] -> FnDecl ! none + mut at + mut copy + mut depth + mut i + mut written @ template shared, chosen shared
place : &mut Program -> Vec<(String, FnDecl)> -> () ! mut copy + mut first @ program shared, copies shared
copy_name : &str -> &[String] -> String @ name shared, constructors shared
snake : &str -> String @ text shared
applied : &str -> &str -> &str -> &[String] -> String ! mut at + mut depth + mut i @ text shared, variable shared, head shared, rest shared
names_at : &[char] -> usize -> &[char] -> bool @ chars shared, at shared, wanted shared
closing : &[char] -> usize -> Option<usize> ! none + mut at + mut depth @ chars shared, open shared
inlined : &Pure -> &Expr -> Expr @ pure shared, value shared
rewrite_site : &mut Expr -> &Rewrites -> () ! mut ? + mut at + mut depth + mut i @ e shared, plan shared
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
Rewrites.pairs field
Rewrites.open field
Rewrites.named field
Rewrites.called field
Rewrites.tails field
Rewrites.new method
Rewrites.finish method
Rewrites.shadow method
Rewrites.role method
Rewrites.site method
Rewrites.site_all method
Rewrites.oracle method
Rewrites.candidates method
Rewrites.declares method
Rewrites.owners method
Rewrites.classes_inside method
Rewrites.context_at method
Rewrites.shown_inside method
Rewrites.refuse method
Rewrites.replacement method
Rewrites.called method
Rewrites.pure_call method
Rewrites.bind_call method
Rewrites.lowered method
Rewrites.statement_at method
