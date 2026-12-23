# voltaic 2 signature sidecar — generated, do not edit
oracles_for : &Template -> &[String] -> &[Oracle] -> Option<Vec<&Oracle>> ! none @ template shared, constructors shared, oracles shared
instance_clash : &Template -> &[&Oracle] -> Option<String> ! none @ template shared, chosen shared
collisions : &[(String, String, String, Span)] -> &Program -> Vec<Unresolved> ! mut at + diverge @ spelled shared, program shared
names_a_function : &Program -> &str -> bool @ program shared, name shared
placed_after : &Template -> String @ template shared
sites_for : &Program -> &Template -> &FnDecl -> &Declarations -> &[(Span, Vec<Option<String>>)] -> Vec<(Span, Vec<Option<String>>)> ! mut f @ pristine owned, template owned, copy owned, published owned, everywhere shared
rooted : Pair -> usize -> Pair @ pair shared, root owned
ordered : Vec<Unresolved> -> Vec<Unresolved> @ found shared
ordinary : &mut Program -> &[String] -> &Rewrites -> () ! mut ? + diverge @ program shared, kinded shared, plan shared
specialise_item : &mut Item -> &Rewrites -> () ! mut ? + diverge @ item shared, plan shared
mark_tail : &mut FnDecl -> &Rewrites -> () ! mut ? @ f shared, plan shared
mark_clause : &mut Clause -> Option<&str> -> &Rewrites -> () ! mut ? @ clause shared, head shared, plan shared
return_head : &str -> Option<String> ! none @ text shared
templates_named : &Program -> &[String] -> Vec<(String, Vec<String>)> @ program shared, kinded shared
templates_of : &Program -> &[String] -> Vec<Template> @ program shared, kinded shared
members_of : &Program -> &[String] -> Vec<(String, String)> @ program shared, kinded shared
sites_of : &Store -> &Outcome -> Vec<(Span, Vec<Option<String>>)> @ store shared, outcome shared
ground_name : &Instantiation -> Option<String> ! none @ site shared
copy_sites : &Program -> &Template -> &FnDecl -> &Declarations -> Vec<(Span, Vec<Option<String>>)> ! mut f @ pristine shared, template shared, copy shared, published shared
encloses : Span -> Span -> bool @ outer shared, inner shared
copied : &Template -> &[&Oracle] -> FnDecl ! mut copy + mut written @ template shared, chosen shared
spelled : &str -> &str -> &Oracle -> String @ text shared, variable shared, oracle shared
spelled_at : &str -> &str -> &str -> &[String] -> String @ text owned, variable owned, constructor owned, rest owned
at_instance : &mut FnDecl -> &str -> &voltaic_ast::TypeApp -> Option<&Lowering> -> () ! mut constructor + mut rest + mut written @ f shared, variable shared, target shared, lowering shared
spelled_for : &str -> &str -> &str -> &[String] -> bool -> String @ text owned, variable owned, constructor owned, rest owned, element shared
place : &mut Program -> Vec<(String, FnDecl)> -> () ! mut copy + mut first @ program shared, copies shared
copy_name : &str -> &[String] -> String @ name shared, constructors shared
snake : &str -> String @ text shared
inlined : &Pure -> &Expr -> Expr @ pure shared, value shared
rewrite_site : &mut Expr -> &Rewrites -> () ! mut ? @ e shared, plan shared
substitute_site : &mut Expr -> &Argument -> () ! mut ? + mut field @ e shared, argument shared
