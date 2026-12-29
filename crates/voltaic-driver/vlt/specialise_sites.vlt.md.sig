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
hash vh1:1004e701928159c51377bccf20a011e781485acf6e1e39c6105fe2e0753b04ca oracles_for
hash vh1:30bb04cb036c86038621f9db87ef54dc908268ac1774a232b3d4dbdf912949fb instance_clash
hash vh1:8732f653937e6fd7f401526547ed94d4fd02dd3d1baf9eb37eab8c4c4c3946cf collisions
hash vh1:231935c7636cc5a54f51a4e425c075ed0005d39e54873754904ec66a5652fd16 placed_after
hash vh1:8e4b072800fbc3a928f61e56f170d4369e21408080a5ceeb7272750b85e810a4 sites_for
hash vh1:edcd1f306f439c59a3705dcdc8e3da4178d4d5adc84eedf694fdb36472f805de rooted
hash vh1:12d1b972d36b3729682fbf6a142b5fc2447a35a549c9d9137a73a7a1231815a8 ordered
hash vh1:8a1bc9a47a70376074406bf8781fb7e4a1434dbb801bbf61f4f6231c2e87cf2c ordinary
hash vh1:2994175e2039fdd2f1ecfbd79154c8c7268f9ae069ee76fe69e5ab3e15243cb2 mark_tail
hash vh1:46ac11355e451bd3a86dfdd6b2d332d9363a179f0edbc6fbb4b979185ff9e680 templates_named
hash vh1:f25f1815e96c924c7506b6d2af532a9718ef21fed9ada682d6a1593b160f804b templates_of
hash vh1:6d40d09e696c20d787bd8b93da2672bae4e5667d456012cdd17f848cae242d1f members_of
hash vh1:243237dfce014bd5707bf1e81e390d97ef43df4b8fa4ccbd5b8e0895fe5fc24c sites_of
hash vh1:498356516c2f36eff354b684b948fa6723d671b2065b38f0d6bdcb45bebd88ee encloses
hash vh1:c500c12c7a242eb1bf0ff6b52600e3f75dcdb0494659f0354790ebd6e95d03d1 copied
hash vh1:7df9bc0a9867f11eb2ddfec47ffdc582929325fbf01dac1aae0d911f5057af9d spelled
hash vh1:261de9a193f7d795636ad2ad627be3cbb5d84a74aed4f52f75775aa62abd8e4c at_instance
hash vh1:835a3a434dd824f160a540839c7bb353823291d5a14307e6bc0611c28e223fac place
hash vh1:0c60ddd074d38bfa30372c5eca78a34a4adc6db71587aa37bcf0ec751a37796d copy_name
hash vh1:9faf487cd3009d73d5a9db447f89316de2002300a167579163dba72d8608400e inlined
hash vh1:84205c19f7213fa92d901a5c7c9859a0eb5434f941563dd7dba89658a9087da2 rewrite_site
hash vh1:67f2fe2a9f2c73c73827896b9f0c74a5031cb4f11e7ce5a37a56523b02c37689 substitute_site
