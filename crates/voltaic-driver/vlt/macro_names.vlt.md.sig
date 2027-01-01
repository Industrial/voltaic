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
is_macro : &MacroScope -> &str -> Span -> bool @ known shared, name owned, at owned
names_a_function : &MacroScope -> &str -> Span -> bool @ known shared, name shared, at shared
std_path : &str -> bool @ name shared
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
hash vh1:cfca0df107944dbe56a27deb58a7af063df22466fb74f09880311d1917b6efba recognise_macros
hash vh1:eeff1d3ace25724005de2a211d242b7ae8ff0c37763752d807daf943114b1383 recognise_macros_at
hash vh1:d6b4e133ccb5a84ef3d94c830209adec1028ed2f48f400ae16327987f0e1eb5f macro_rules_names
hash vh1:5add29d5b5c2ca7458aa4805162d1df42ca83bdb66ea544f8033a42e0efada58 macro_site
hash vh1:6ec106a13643e0d9b075d6402571d3cf295bca7032e37a30a5972f063f4673f8 is_macro
hash vh1:e3a67210def5b0631e6edf4a1999aac5e7de89344fd9c1c61d30fe7250e44c2c names_a_function
hash vh1:5e80baf7c4f7cafb081671591a032c7d450b032c8ee8dc07a0764782a7bdcb97 call_sites
hash vh1:0d9fc69907dd8b7b0f6528161c746745d25704f8b26ed828630d0ebd179dadc7 call_site
hash vh1:4904bd7b164aaed559512f817decc94281892ddef60cb11a2cf57f60a8f13443 cursor_site
