# voltaic interface 1.0 — generated, do not edit
edition 4.0
called_closures : &Program -> &voltaic_lattice::Query -> &Evidence -> Vec<Span> @ program shared, query shared, evidence shared
mutates_capture : &Expr -> &voltaic_lattice::Query -> &Evidence -> bool @ closure shared, query shared, evidence shared
lent_handlers : &voltaic_lattice::Capabilities -> &voltaic_lattice::Query -> Vec<Span> @ capabilities shared, query shared
holed : &Expr -> bool @ e shared
hole_argument : &Expr -> bool @ __vlt_a0 shared
mutates_outside : &voltaic_lattice::Mutation -> Span -> &voltaic_lattice::Query -> &Evidence -> bool @ used shared, closure shared, query shared, evidence shared
calls_binder : &Expr -> Span -> &voltaic_lattice::Query -> bool @ call shared, binder shared, query shared
needs_mut : &voltaic_lattice::Mutation -> &Ty -> &voltaic_lattice::Query -> &Evidence -> bool @ used shared, held owned, query shared, evidence shared
takes_unique_self : &Ty -> &str -> &voltaic_lattice::Query -> &Evidence -> bool @ receiver shared, method shared, query shared, evidence shared
bare_owner : &str -> &str @ owner shared
held : Evidence -> Span -> Ty -> Ty @ it shared, binder shared, ty owned
of : &Program -> &Path -> &voltaic_lattice::Query -> Option<&voltaic_lattice::Query> -> Evidence ! io + diverge @ program owned, from shared, query owned, tests owned
tested : &Program -> &voltaic_lattice::Query -> Option<voltaic_lattice::Query> ! none + mut copy @ program shared, query shared
as_function : &Item -> usize -> Item @ item shared, at shared
published_elsewhere : &Program -> &Path -> (Vec<(String, String)>, Vec<(String, String)>) ! io @ program shared, from shared
owned_here : &Program -> Vec<(String, voltaic_ast::FnDecl)> @ program shared
made_here : &str -> &voltaic_ast::FnDecl -> Option<(String, String)> ! none @ owner shared, f shared
unique_here : &str -> &voltaic_ast::FnDecl -> Option<(String, String)> ! none @ owner shared, f shared
unique_in : &voltaic_lattice::Sidecar -> Vec<(String, String)> @ sidecar shared
made_in : &voltaic_lattice::Sidecar -> Vec<(String, String)> @ sidecar shared
method_of : &voltaic_lattice::Sidecar -> &str -> &str -> bool @ sidecar shared, owner shared, name shared
receiver_head : &str -> String @ ty shared
returned_head : &str -> String @ ty shared
evident_of : &Program -> &voltaic_lattice::Query -> Option<&voltaic_lattice::Query> -> &[(String, String)] -> Vec<(Span, Ty)> ! diverge @ program shared, query shared, tests shared, made shared
let_site : &Expr -> &RefCell<Vec<(Span, Expr)>> -> () @ e shared, found shared
shaped : &Expr -> bool @ e shared
evident : &Expr -> &voltaic_lattice::Query -> &[(String, String)] -> &[(Span, Ty)] -> Option<Ty> ! none + diverge @ e shared, query owned, made owned, prior owned
owned_literal : &Expr -> bool @ e shared
constructed : &str -> &[(String, String)] -> Option<Ty> ! none @ text shared, made shared
drawn : &Expr -> &str -> &[Expr] -> &voltaic_lattice::Query -> &[(String, String)] -> &[(Span, Ty)] -> Option<Ty> ! none + diverge @ recv shared, name shared, args shared, query shared, made shared, prior shared
result_of : &Expr -> &str -> &voltaic_lattice::Query -> &[(String, String)] -> &[(Span, Ty)] -> Option<String> ! none @ recv shared, name shared, query shared, made shared, prior shared
cloned_result : &Expr -> &voltaic_lattice::Query -> &[(String, String)] -> &[(Span, Ty)] -> Option<Ty> ! none @ recv shared, query shared, made shared, prior shared
value_of : &str -> Option<Ty> ! none @ text shared
seen_of : &Expr -> &voltaic_lattice::Query -> &[(Span, Ty)] -> Option<Ty> ! none @ recv shared, query shared, prior shared
local_of : &str -> usize -> &voltaic_lattice::Query -> Option<Span> ! none @ name shared, at shared, query shared
collection : &Option<Ty> -> bool @ seen shared
iterator : &Expr -> &voltaic_lattice::Query -> &[(String, String)] -> &[(Span, Ty)] -> bool ! diverge @ recv shared, query shared, made shared, prior shared
beneath : Ty -> Ty @ t owned
peeled : Ty -> Ty @ t owned
owned : Ty -> Ty @ t owned
Evidence.unique field
Evidence.typed field
Evidence.held method
Evidence.of method
hash vh1:0c0c4ad2c64a153ff0564cc09c97f7114dffefada2d67213f8038ce70e33a828 called_closures
hash vh1:9e77ff27e5274ee75097c58c57ef6400730e7efa2d4d4109220389f46ede84d7 lent_handlers
hash vh1:84dafcf13ec1feb3344fa3183abcfa292b98686304edb2efb983d4e7a8a131da needs_mut
hash vh1:d8bd68b160885771d1f6277c72f93f3ec9c44368c4ccf021c5a9671f1ae597f4 Evidence
hash vh1:dce4d07dd767231d7713992affb756ca45a13e09472a7695fc646edfe01c8d33 Evidence::held
hash vh1:b2ee3da661180e60626ebeee7cdb71852a10d7273784ebf4204c50bbf2f425ae Evidence::of
hash vh1:96af4942644aa834bda78c692e1b0c1e4932258fb67c1783e8975c2c70cf454d tested
hash vh1:48858c12118eb1bfb8762c7f0f916fced72db408a77a095cabef699c0277e9aa let_site
