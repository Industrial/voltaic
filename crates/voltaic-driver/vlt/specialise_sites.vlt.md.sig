# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:70cb686f9d6a22cb5397e004cbd548b0e20378a425c8dcea4078d5487ac53426 oracles_for
hash vh1:6643c052db26783ec47df7563c7c4de077176664f0039315ee7e381b4ead380a instance_clash
hash vh1:09d772e94eab86f95cf0ae73b726262fa1671118a0dc3c1a3024a92005ea44c2 collisions
hash vh1:7e10c0480cc78999e8825fb3eec942171d2e0f15e33127fd5120212989ec5c88 placed_after
hash vh1:27d412a97fccee85c515148d5024c0fd3b00982b182a64d39d4770cd433daab3 sites_for
hash vh1:edcd1f306f439c59a3705dcdc8e3da4178d4d5adc84eedf694fdb36472f805de rooted
hash vh1:12d1b972d36b3729682fbf6a142b5fc2447a35a549c9d9137a73a7a1231815a8 ordered
hash vh1:3cd1f7d30e1dd11d53c199624dc8b7017c1fb2fee1269ecf58669e54261ed110 ordinary
hash vh1:9290a4ce6e61ce0787ecf28e16139df3abdba301079d34aa3817a52e9af3cbe7 mark_tail
hash vh1:c90113e1dab89578c78f67803acd45df37a4f10d2fa6aa907ad4a7e603b05fc5 templates_named
hash vh1:f25f1815e96c924c7506b6d2af532a9718ef21fed9ada682d6a1593b160f804b templates_of
hash vh1:6d40d09e696c20d787bd8b93da2672bae4e5667d456012cdd17f848cae242d1f members_of
hash vh1:1a42a5ef17dc5336a0f74c317d269346ae405c24b97dc9041dae45a98710198e sites_of
hash vh1:498356516c2f36eff354b684b948fa6723d671b2065b38f0d6bdcb45bebd88ee encloses
hash vh1:bf9b2d6c450e5ad2be1dd15612b3219e04c9758675e23e57581a85b6b20ef3f2 copied
hash vh1:7df9bc0a9867f11eb2ddfec47ffdc582929325fbf01dac1aae0d911f5057af9d spelled
hash vh1:4d27d3838e17e5e4a93867417e3430b5b6ea17eba2b36631a113a15d275e9990 at_instance
hash vh1:aaf362fb7ce5303a3dfa5914d1b23850a2e5d7817d912a4c83c89762d83c8dfe place
hash vh1:0c60ddd074d38bfa30372c5eca78a34a4adc6db71587aa37bcf0ec751a37796d copy_name
hash vh1:683d723b029bf904f16f67ee8f49d4c8d4b4b9c0c95d4f9c0fdc6853cde3fa5a inlined
hash vh1:799d0319201ffae08e8b4913694c0c5382039d2aeff67b4fc257b6ff111e3f4f rewrite_site
hash vh1:67f2fe2a9f2c73c73827896b9f0c74a5031cb4f11e7ce5a37a56523b02c37689 substitute_site
