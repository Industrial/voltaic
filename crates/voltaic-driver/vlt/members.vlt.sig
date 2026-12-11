# voltaic 2 signature sidecar — generated, do not edit
members : &Program -> Moved ! mut at + mut member + mut moved + mut nth + mut out + panic @ program owned
members_among : &Program -> bool -> &[usize] -> Moved ! mut at + mut member + mut moved + mut nth + mut out + panic @ program shared, restrict shared, allowed shared
is_record : &DataDecl -> bool @ decl shared
shadows_field : &FnDecl -> &str -> &[(String, String)] -> bool @ decl shared, owner shared, fields shared
spelling : &DataDecl -> String @ decl shared
squeezed : &str -> String @ text shared
owner_of : &FnDecl -> &[String] -> &[String] -> &[String] -> &[(String, String)] -> &[(String, String)] -> Result<String, String> ! fail String @ decl shared, declared shared, generic shared, shaped shared, fields shared, spelled shared
Moved.program field
Moved.moved field
Moved.kept field
Moved.indices field
Moved.names field
