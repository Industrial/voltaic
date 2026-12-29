# voltaic interface 1.0 — generated, do not edit
edition 4.0
recognise_macros : &mut Program -> Vec<Unresolved> ! mut rest + diverge @ program shared
recognise_macros_at : &mut Program -> &Path -> Vec<Unresolved> ! io + mut paths + mut rest + diverge @ program shared, from shared
recognise_in : &mut [Item] -> &[String] -> &[String] -> Vec<Unresolved> ! diverge @ items shared, defined shared, macros shared
ambiguous : (String, Span) -> Unresolved @ pair shared
file_names : &[Item] -> Vec<String> ! diverge @ items shared
marked_macros : &mut [Item] -> Vec<String> ! mut rest + diverge @ items shared
interface_macros : &[Item] -> &Path -> Vec<String> ! io + mut paths @ items shared, from shared
imported_pairs : &str -> Vec<(String, String)> @ path shared
is_marked : &[Trivia] -> bool @ leading shared
is_mark : &Trivia -> bool @ t shared
import_names : &str -> Vec<String> @ path shared
macro_rules_names : &str -> Vec<String> ! mut rest + diverge @ code shared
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
call_sites : &mut Program -> Vec<(MacroScope, Vec<Expr>)> ! mut rest + diverge @ program shared
sites_in : &mut [Item] -> &[String] -> &[String] -> Vec<(MacroScope, Vec<Expr>)> ! diverge @ items shared, defined shared, macros shared
call_site : &Expr -> &RefCell<Vec<Expr>> -> () @ e shared, found shared
cursor_site : &Expr -> &RefCell<Vec<Expr>> -> () @ e shared, found shared
MacroScope.defined field
MacroScope.macros field
MacroScope.bound field
MacroScope.found field
hash vh1:6313b0392fdb506b24893d88588c760e1292443cd2a01ecc005f914b10a43078 MacroScope
hash vh1:9c45844439b257734626c32e2040d3b8ee3b52ece9557fe0f6bae46246b9ae50 recognise_macros
hash vh1:60d3562f138035535e6809433d6636e9d28903b5f04acf8a5da12374aa35483a recognise_macros_at
hash vh1:d6b4e133ccb5a84ef3d94c830209adec1028ed2f48f400ae16327987f0e1eb5f macro_rules_names
hash vh1:07e008668537a5d06490e38beaa9e9e80a99ed38aba1d1c2ca04f5306ad47883 macro_site
hash vh1:dff0a9dbcf0565dc05afd9a5b7a0cce09fb5b05c93e97b4562a0510bf658d1a0 is_macro
hash vh1:faaf52f2e46687dc4b136f012daff7755e88efa40a868cce14f27641d4f7b275 names_a_function
hash vh1:ad88e0445e8f14d6fed8bc7e2de68be43b81daad74f33ad98f5feb4d197a2095 call_sites
hash vh1:0d9fc69907dd8b7b0f6528161c746745d25704f8b26ed828630d0ebd179dadc7 call_site
hash vh1:4904bd7b164aaed559512f817decc94281892ddef60cb11a2cf57f60a8f13443 cursor_site
