# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:e64e3dd2f1fe97ec459fa6ad4b94fc2502aebb9d677d4fdc98729b9fcd495f40 MAX_PAIRS
hash vh1:a06c0288b64626a2e3b889532e9ff4e18f5d27b3ab75bdbb0e3cff115a89b1eb Argument
hash vh1:ead71c0df4730d1a83593e4df299e40ff92df0589af1a107af90e2b31f594345 Pair
hash vh1:310830f027e959dc1825439858dc0dfe3bcd14b92461b76ebb75b55dae146c69 Template
hash vh1:35bef3d67794d5216c614ca01444ed57deea3ae69ba009f2c28f5bc86bce2352 Rewrites
hash vh1:bbbe2a79666900d0ff1b92424d745072a0a82b1d09ba656e1c47b8164c73041e Rewrites::finish
hash vh1:ca544ca788cf6687403fc2ebeaf2e1179593fb0b1f96dbdfd88f86a8430175c9 Rewrites::context_at
hash vh1:6a001342b4e01d0093db9f0c0584b17b81d9a27bf339239e19510dfbb924f9df Rewrites::shown_inside
hash vh1:8a03f5339afef0eec6fce1c4ab230b87c47d9b0910211ab6e4b2e1837469961e Rewrites::called
hash vh1:995ab716c1335fc390157d53c385a65c88092c2a3ca04a6c7ae86e6efb018622 Rewrites::copy_called
hash vh1:45e105b3e67e67bf497afa184b543b0c76bf3394f4c301a60b988ad60a430f57 Rewrites::shadow
hash vh1:9c978d260ee182dfdbaaf218c8f8df4f044b30631c383a788e26b6ee6ee396c6 Rewrites::borrow_from
hash vh1:b85bbb002b0896b803cd857c4e98d128f22283155fcc471912ba47b71ff1c237 Rewrites::site
hash vh1:f1e18658814772a9d755cc3260b96deb49881c8092d36c66faa3bd30de61d0d5 Rewrites::site_all
hash vh1:9fd5eac6aa1a7c54566287e75106dc67a1cb051f4c8f993a0770bf81e7838be9 Rewrites::oracle
hash vh1:56c20bdd2ceea6cce1d1e708387940484b9eb9e5b3d2739d0e459703b6909b36 Rewrites::candidates
hash vh1:ada384c5fc60a884e4e9e9986be26d99373dfe13a75fc1fb2639a9f885a57e18 Rewrites::declares
hash vh1:30f765f8ea82ec820dd54a8d820c8606ac0df266e66c0fb0b373477232cae821 Rewrites::declares_bind
hash vh1:67ce4c3b76030d540e92ecc6df9633656633ff86960994798dc36fb849b82b63 Rewrites::owners
hash vh1:743ee2d3d5ce135e0994776cf2f2b5b2dfe09c7d9512a0c2cd880765805ccfcb Rewrites::refuse
hash vh1:e6d4ea1e782c4151d91e2fd372d6b70ab30ee0cfb51f47ca242cdc14fe34676c Rewrites::replacement
hash vh1:450d2c3dc232705605ffea1f2848c51a0677f34f13fae3ad3f3d334c6aa6b8b1 Rewrites::pure_call
hash vh1:474b96359bab057b16ab145dff1e426da679ec12cece25ba35591fa55d0f7ad3 Rewrites::bind_call
hash vh1:9bb221503397aae9937049f50703617ad9e717c662aad28695c4526a13c5feb5 Rewrites::lowered
hash vh1:4ad5ba62aef0a97bd02627ab192d2b67ccf5a6284ed10a622ec384ebeb4ac56a Rewrites::awaited_at
hash vh1:6a2431d73665c11e8d7cada6b7acb2889a3ffda56fd22f8f3cf1f5e60c376335 Rewrites::statement_at
hash vh1:b6fdcf9833afe21163fb9a9489f2db4b668991d7b6e5dc8a12a0831d48b97330 Rewrites::parameter_at
hash vh1:82ea2628528af13dd8f49eea406bdf2dbe907d926947b245c6c608df97369be7 specialise
