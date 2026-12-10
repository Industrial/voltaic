# voltaic 2 signature sidecar — generated, do not edit
members : &Program -> Moved ! mut at + mut member + mut moved + mut nth + mut out @ program shared
is_record : &DataDecl -> bool @ decl shared
shadows_field : &FnDecl -> &str -> &[(String, String)] -> bool @ decl shared, owner shared, fields shared
owner_of : &FnDecl -> &[String] -> &[String] -> &[String] -> &[(String, String)] -> Result<String, String> ! fail String @ decl shared, declared shared, generic shared, shaped shared, fields shared
Moved.program field
Moved.moved field
Moved.kept field
