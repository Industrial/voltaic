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
hash vh1:97c14b669ab22e14024379b0e14f5c034e1a97477301219b1a2ac7957bb7181b Rewrites::context_at
hash vh1:100326ee9878611475b4211e93a5d6cdfcc7df9bbfb6dc973c77ba214616d911 Rewrites::shown_inside
hash vh1:30bcbaacf51454877bf8c86b1d2983ea9371f3f91996f69ce60d4ab48dff6d46 Rewrites::called
hash vh1:995ab716c1335fc390157d53c385a65c88092c2a3ca04a6c7ae86e6efb018622 Rewrites::copy_called
hash vh1:45e105b3e67e67bf497afa184b543b0c76bf3394f4c301a60b988ad60a430f57 Rewrites::shadow
hash vh1:9c978d260ee182dfdbaaf218c8f8df4f044b30631c383a788e26b6ee6ee396c6 Rewrites::borrow_from
hash vh1:68eadf9fed84d2f8ebc3945f7faa8364b971e601c2b2f61b78aad015ac8ebd13 Rewrites::site
hash vh1:80f843fd1d0f6e820682cf01b7e5d85b387ecfe3ec58b910b4535b94917a60ff Rewrites::site_all
hash vh1:444d3610b7d39cb578c50cfe0267421bd0f81ad92ce36b926282930c2c93e610 Rewrites::oracle
hash vh1:56c20bdd2ceea6cce1d1e708387940484b9eb9e5b3d2739d0e459703b6909b36 Rewrites::candidates
hash vh1:ada384c5fc60a884e4e9e9986be26d99373dfe13a75fc1fb2639a9f885a57e18 Rewrites::declares
hash vh1:30f765f8ea82ec820dd54a8d820c8606ac0df266e66c0fb0b373477232cae821 Rewrites::declares_bind
hash vh1:b9b3134e257ef14a1327143854211aae2b713962221fef7c1626a7e7e36f7f6f Rewrites::owners
hash vh1:743ee2d3d5ce135e0994776cf2f2b5b2dfe09c7d9512a0c2cd880765805ccfcb Rewrites::refuse
hash vh1:9c40b3a7ca38bcecccfa3027ff9c0618e14c423d94cfb84e3926f62a13f1243d Rewrites::replacement
hash vh1:86a1e1a552c653325d128ab572b201909e56f4c088f1cb8b577e927475e47fd7 Rewrites::pure_call
hash vh1:29b60d0f6cb38c8057ce26c769e2d44e68285188b8c61f1e7416cf300e9cb36c Rewrites::bind_call
hash vh1:bdd3f64af65aab164feb9fad9ef6edbfdc7bc3135909a5e06e5adb05580b414e Rewrites::lowered
hash vh1:30b8a79bdae985756ec04aa76b4aa5b3895dc41905ff580a6f323318d9e7821e Rewrites::awaited_at
hash vh1:2589702d87b4a6092a53741fb44f8e0684349eec36183a0f1193bde3551db9b3 Rewrites::statement_at
hash vh1:ae8989b423c6f876441fda131734fca811d663c205e4254d8cb82178b091e409 Rewrites::parameter_at
hash vh1:1d97acc6a183bf7488c663792828e6768e7cbcc10c5d91805850e39211969ff7 specialise
