# voltaic interface 1.0 — generated, do not edit
edition 4.0
check : &mut Program -> &Store -> &Outcome -> &Declarations -> Vec<Unresolved> @ program shared, store shared, outcome shared, known shared
mark_site : &mut Expr -> &RefCell<Vec<(Span, bool)>> -> () @ e shared, marks shared
within : Span -> Span -> bool @ outer shared, inner shared
is_module : &Item -> bool @ __vlt_a0 shared
functions_of : &Item -> Vec<&FnDecl> @ item shared
declared_error : &Ty -> &Declarations -> Option<String> ! none @ written shared, known shared
raised_error : &Store -> &Outcome -> &Declarations -> Span -> Option<String> ! none @ store shared, outcome shared, known shared, at shared
nominal : &Ty -> Option<String> ! none @ t shared
canonical : &str -> &[(String, String)] -> String @ text shared, imports shared
local_conversions : &Program -> &[(String, String)] -> Vec<(String, String)> @ program shared, imports owned
lacks_from : &Program -> &Declarations -> &[(String, String)] -> bool -> &[(String, String)] -> &str -> &str -> bool @ program shared, known shared, local shared, closed shared, imports shared, wanted shared, source shared
private_here : &Program -> &str -> bool @ program shared, name shared
is_private_type : &Item -> &str -> bool @ __vlt_a0 shared, name shared
declares : &Program -> &str -> bool @ program shared, name shared
declared_name : &Item -> Option<&str> ! none @ __vlt_a0 shared
from_dependency : &Declarations -> &str -> bool @ known shared, name shared
same_crate : &str -> &str -> bool @ wanted shared, source shared
is_standard : &str -> bool @ name shared
is_result : &Ty -> bool @ __vlt_a0 shared
hash vh1:649369dcda086e6406cd8a92dad6afb09e8dff701d599b2bb4bec0b0daf6948e check
hash vh1:534bff527e7f3219ae690fd75de76bcf3d3e71fb2443a29e3ed8ec35b1e9f162 mark_site
