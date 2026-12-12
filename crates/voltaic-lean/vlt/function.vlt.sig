# voltaic 2 signature sidecar — generated, do not edit
function_key : &FnDecl -> Option<&str> -> String @ decl shared, owner shared
function_text : &FnDecl -> Option<&str> -> &Scope -> Result<Definition, String> ! fail String + mut local @ decl shared, owner shared, scope shared
body_text : &FnDecl -> &Scope -> Option<bool> -> Result<String, String> ! fail String @ decl owned, scope owned, ending owned
equations : &FnDecl -> &Scope -> Option<bool> -> Result<String, String> ! fail String @ decl shared, scope shared, ending shared
equation : &Clause -> &Scope -> Option<bool> -> Result<String, String> ! fail String @ clause shared, scope shared, ending shared
clause_patterns : &Clause -> &Scope -> Result<String, String> ! fail String @ clause shared, scope shared
sole_body : &FnDecl -> Result<&Block, String> ! fail String @ decl shared
declared : &FnDecl -> Vec<(String, String)> @ decl shared
receiver_owner : &str -> &Scope -> Result<String, String> ! fail String @ name owned, scope shared
receiver_spelled_it : &FnDecl -> bool @ decl shared
parameters : &FnDecl -> &Scope -> Result<String, String> ! fail String @ decl shared, scope shared
Definition.text field
Definition.fallible field
