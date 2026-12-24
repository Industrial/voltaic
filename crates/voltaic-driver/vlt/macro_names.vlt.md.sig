# voltaic 2 signature sidecar — generated, do not edit
recognise_macros : &mut Program -> Vec<Unresolved> ! mut rest + diverge @ program shared
recognise_in : &mut [Item] -> &[String] -> &[String] -> Vec<Unresolved> ! diverge @ items shared, defined shared, macros shared
ambiguous : (String, Span) -> Unresolved @ pair shared
file_names : &[Item] -> Vec<String> ! diverge @ items shared
marked_macros : &mut [Item] -> Vec<String> ! mut rest + diverge @ items shared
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
MacroScope.defined field
MacroScope.macros field
MacroScope.bound field
MacroScope.found field
