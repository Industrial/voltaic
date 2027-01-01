# voltaic interface 1.0 — generated, do not edit
edition 4.0
CLASH_HELP : &str
UNRESOLVED_HELP : &str
respelled : Plan -> &str -> Span -> String ! mut depth + mut i + diverge @ it shared, text shared, span shared
wrapped_at : Plan -> &[char] -> usize -> Option<&Wrapped> ! none @ it shared, chars shared, at shared
instantiated : Plan -> &Wrapped -> &[String] -> Span -> String @ it shared, held shared, args shared, span owned
retype : Plan -> &mut TypeExpr -> () ! mut depth + mut i + mut ty + diverge @ it shared, ty unique
specialise_data : &mut Program -> &Store -> &Outcome -> Vec<Unresolved> ! mut c + mut copy + mut depth + mut field + mut i + mut program + mut skipped + mut text + mut ty + diverge @ program shared, store shared, outcome shared
wrapped_site : &mut Expr -> &Plan -> () ! mut ? + mut depth + mut i + mut id + mut ty + diverge @ e shared, plan shared
respell_condition : &mut Condition -> &Plan -> () ! mut ? + diverge @ cond shared, plan shared
respell_pattern : &mut Pattern -> &Plan -> () ! mut ? + diverge @ pattern shared, plan shared
wrapped_of : &Program -> Vec<Wrapped> @ program shared
synonyms_of : &Program -> Vec<(String, Vec<String>, String)> @ program shared
wrappers_at : &Wrapped -> &[Ty] -> Option<Vec<String>> ! none @ held shared, args shared
retype_item : &mut Item -> &Plan -> () ! mut depth + mut i + mut ty + diverge @ item shared, plan shared
retype_fn : &mut FnDecl -> &Plan -> () ! mut depth + mut i + mut ty + diverge @ f shared, plan shared
clashes : &[Instance] -> &[Wrapped] -> &Program -> Vec<Unresolved> @ found shared, wrapped shared, program shared
type_names : &Program -> &[Wrapped] -> Vec<String> @ program shared, wrapped shared
place : &mut Program -> &[Wrapped] -> &[Instance] -> &Plan -> () ! mut c + mut copy + mut field + mut i + mut program + mut skipped + mut text + diverge @ program unique, wrapped shared, found shared, plan shared
copied : &Wrapped -> &Instance -> bool -> &[(String, Vec<String>, String)] -> DataDecl ! mut c + mut copy + mut field + mut i + mut text + diverge @ held shared, one shared, first shared, synonyms shared
wrapped_by : &str -> &str -> &str -> &[(String, Vec<String>, String)] -> String ! mut i + diverge @ text owned, variable owned, wrapper owned, synonyms shared
replaced_word : &str -> &str -> &str -> String @ text shared, word shared, by shared
spelled_name : &str -> &[String] -> String @ owner shared, wrappers shared
is_path : &str -> bool @ text shared
mentions : &str -> &str -> bool @ text shared, word shared
split_top : &str -> Vec<String> ! mut depth + mut i + diverge @ text shared
Wrapped.name field
Wrapped.generics field
Wrapped.params field
Wrapped.decl field
Instance.owner field
Instance.wrappers field
Instance.spelled field
Instance.span field
Plan.wrapped field
Plan.synonyms field
Plan.records field
Plan.found field
Plan.open field
Plan.mentioned field
Plan.respelled method
Plan.wrapped_at method
Plan.instantiated method
Plan.retype method
hash vh1:dc1c4c942f3410f31e55f388f788196bf583e89de97c89ccf87af7a713ad907e Wrapped
hash vh1:e70fb0ae6707e1ddb316d840aa7668a840efd95d68de0f0a82d4dc3b780dc785 Instance
hash vh1:5b129ac161ae8ae26277fea39589ad417db42e9910775a3e258db3d67c64e3e4 Plan
hash vh1:de80e0f3eef9f0ef41bbf65901c98f099d737e2a63c995b92187940a1cc4f940 specialise_data
hash vh1:f9fa087dc9ce99284a2389c774b083ec1317eea2c12104870d161bcd2f4b5923 wrapped_site
