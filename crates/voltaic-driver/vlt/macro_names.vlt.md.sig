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
hash vh1:0c9a5a7649d13db07b7f3a33a301db565165cb47e536d9ee0e32dbb75e55419b recognise_macros
hash vh1:365245f853b79c5661331195aebea74bba2d99c76362940e1fcf714b27d9cc9b recognise_macros_at
hash vh1:d6b4e133ccb5a84ef3d94c830209adec1028ed2f48f400ae16327987f0e1eb5f macro_rules_names
hash vh1:4f2bb9ec937c122b34e4fa7445ac17a5fa1d5a3e0cd65337be12d979ec07012d macro_site
hash vh1:3fe78dbb038d7f2422ca4ce719b76022cf23a9b87cdd20f4ef88db0773e99f40 is_macro
hash vh1:8919b086e7965dbeeec81fdf47a2ce8702dcf7bad82b3fc5dbe9c991ef0c3498 names_a_function
hash vh1:f02be40218d1016663fb48d4a5faedc6375b98080eee4a366935e24a2713910c call_sites
hash vh1:0d9fc69907dd8b7b0f6528161c746745d25704f8b26ed828630d0ebd179dadc7 call_site
hash vh1:4904bd7b164aaed559512f817decc94281892ddef60cb11a2cf57f60a8f13443 cursor_site
