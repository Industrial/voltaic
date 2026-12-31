# voltaic interface 1.0 — generated, do not edit
edition 4.0
recognise_macros : &mut Program -> Vec<Unresolved> ! mut after_fn + mut depth + mut rest + diverge @ program shared
recognise_macros_at : &mut Program -> &Path -> Vec<Unresolved> ! io + mut after_fn + mut depth + mut paths + mut rest + diverge @ program shared, from shared
recognise_in : &mut [Item] -> (&[String], &[String]) -> &[String] -> Vec<Unresolved> ! diverge @ items shared, defined shared, macros shared
ambiguous : (String, Span) -> Unresolved @ pair shared
file_names : &[Item] -> Vec<String> ! diverge @ items shared
callable_names : &[Item] -> Vec<String> ! mut after_fn + mut depth + diverge @ items shared
marked_macros : &mut [Item] -> Vec<String> ! mut rest + diverge @ items shared
interface_macros : &[Item] -> &Path -> Vec<String> ! io + mut paths @ items shared, from shared
imported_pairs : &str -> Vec<(String, String)> @ path shared
is_marked : &[Trivia] -> bool @ leading shared
is_mark : &Trivia -> bool @ t shared
import_names : &str -> Vec<String> @ path shared
macro_rules_names : &str -> Vec<String> ! mut rest + diverge @ code shared
rust_fn_names : &str -> Vec<String> ! mut after_fn + mut depth @ code shared
macro_site : &mut Expr -> &MacroScope -> () ! mut ? + diverge @ e shared, known shared
recognised : &Expr -> &MacroScope -> Option<Expr> ! none + diverge @ e shared, known shared
is_macro : &MacroScope -> &str -> Span -> bool @ known shared, name shared, at owned
names_a_function : &MacroScope -> &str -> Span -> bool @ known shared, name shared, at shared
bound_at : &MacroScope -> &str -> Span -> bool @ known shared, name shared, at shared
within : Span -> Span -> bool @ outer shared, inner shared
formats : &[Expr] -> bool ! diverge @ args shared
unparen : &Expr -> &Expr ! diverge @ e owned
callee_name : &Expr -> Option<String> ! none @ __vlt_a0 shared
callee_of : &str -> Span -> Expr @ name shared, span shared
lowered : String -> String @ name owned
call_sites : &mut Program -> Vec<(MacroScope, Vec<Expr>)> ! mut after_fn + mut depth + mut rest + diverge @ program shared
sites_in : &mut [Item] -> (&[String], &[String]) -> &[String] -> Vec<(MacroScope, Vec<Expr>)> ! diverge @ items shared, defined shared, macros shared
call_site : &Expr -> &RefCell<Vec<Expr>> -> () @ e shared, found shared
cursor_site : &Expr -> &RefCell<Vec<Expr>> -> () @ e shared, found shared
MacroScope.defined field
MacroScope.macros field
MacroScope.callable field
MacroScope.bound field
MacroScope.found field
hash vh1:dce38a26ab88383e37153b829c29cb71d7a88b1535bb0c3d59585c8b845d8639 MacroScope
hash vh1:368de14d625d23ff8cf7e9ca8368794a04955612cea4a0b827fd35c27f19caf5 recognise_macros
hash vh1:14609cb5e7808472276f6bfffebc7c48c7651211479e2a9167cb27bc58fdc684 recognise_macros_at
hash vh1:d6b4e133ccb5a84ef3d94c830209adec1028ed2f48f400ae16327987f0e1eb5f macro_rules_names
hash vh1:e058ae7ca5b3d675604df8b8d4b92d30c0ebfa506d327d7728d8ede105ddbe69 rust_fn_names
hash vh1:cb11ac1c45fe82705a323eddf991c68cc5373d58c036523b6cd3e59782f18782 macro_site
hash vh1:a19405538e66431d0d9f51159bcb9582df2c5ab2a7e0524420d8a0da9aa78830 is_macro
hash vh1:bf00c228404a801280fca8c343ca7394693b83bb02aef174c3bad963e9fb6113 names_a_function
hash vh1:a94bb44e835a3afab3c13755daa52e0efede044826813fc245a5553a0d5f28b7 call_sites
hash vh1:0d9fc69907dd8b7b0f6528161c746745d25704f8b26ed828630d0ebd179dadc7 call_site
hash vh1:4904bd7b164aaed559512f817decc94281892ddef60cb11a2cf57f60a8f13443 cursor_site
