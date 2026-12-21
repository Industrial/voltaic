# voltaic 2 signature sidecar — generated, do not edit
kani : &mut Program -> Vec<Unresolved> ! mut first @ program shared
exported : &FnDecl -> bool @ f shared
refusal : &FnDecl -> Option<Unresolved> ! none @ f owned
named : &Pattern -> bool @ __vlt_a0 shared
arbitrary : &voltaic_ast::Param -> bool @ p shared
refused : &FnDecl -> String -> Code -> Unresolved @ f shared, shown owned, code owned
contract : &mut FnDecl -> () @ f shared
dereferenced : Span -> Expr @ span owned
harness : &FnDecl -> String @ f shared
module_of : &[String] -> String @ harnesses shared
attribute : String -> Span -> Trivia @ text owned, span owned
spacer : Span -> Trivia @ span owned
