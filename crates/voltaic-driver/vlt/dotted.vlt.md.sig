# voltaic 2 signature sidecar — generated, do not edit
resolve_dotted : &mut Program -> &Path -> Vec<Unresolved> ! io + mut file + mut last + mut rest + diverge @ program shared, from owned
dotted_in : &mut [Item] -> &[String] -> &[String] -> &FileNames -> &RefCell<bool> -> bool -> Vec<Unresolved> ! diverge @ items shared, modules shared, types shared, file shared, legacy shared, detect owned
gather : &[Item] -> &mut FileNames -> () ! mut file + mut last + mut rest + diverge @ items shared, file shared
declared : &mut FileNames -> &Ident -> () @ file shared, name shared
declared_after : &str -> &str -> Vec<String> ! mut rest + diverge @ code shared, keyword shared
owner_of : &FnDecl -> &Option<String> -> Option<String> ! none @ f shared, last shared
receiver_type : &Pattern -> Option<String> ! none @ p shared
imported : &str -> Option<&Ident> -> Span -> &mut FileNames -> () ! mut file @ path owned, alias shared, span shared, file shared
bind : &mut FileNames -> String -> &str -> Span -> bool -> () ! mut file @ file unique, named shared, full shared, span owned, whole shared
is_module : &FileNames -> &str -> bool @ file shared, full shared
last_segment : &str -> String @ path shared
shouting : &str -> bool @ name shared
sibling_modules : &Path -> Vec<String> ! io @ from shared
dotted_site : &mut Expr -> &DotScope -> () ! mut ? + mut rest + diverge @ e shared, scope shared
reading : &Expr -> &DotScope -> Option<Expr> ! none @ e shared, scope shared
let_names : &str -> Vec<String> ! mut rest + diverge @ code shared
rust_words : &str -> Vec<String> @ text shared
grow : &DotScope -> &Expr -> &Ident -> Option<(String, Span, Reach)> ! none @ scope shared, recv shared, name shared
joined : Span -> Span -> Span @ from shared, to shared
after_module : &str -> Reach @ segment shared
head : &DotScope -> &Ident -> &Ident -> Head @ scope shared, id shared, member shared
legacy_path : &Expr -> bool @ e shared
bound_at : &DotScope -> &str -> Span -> bool @ scope shared, name shared, at shared
ambiguous : &Ident -> &(String, Span) -> Unresolved @ id shared, claim shared
unknown : &Ident -> Unresolved @ id shared
DotScope.modules field
DotScope.types field
DotScope.values field
DotScope.claimed field
DotScope.globbed field
DotScope.units field
DotScope.members field
DotScope.bound field
DotScope.built field
DotScope.found field
DotScope.hatched field
DotScope.legacy field
DotScope.detect field
DotScope.settled field
DotScope.contextless field
FileNames.modules field
FileNames.types field
FileNames.values field
FileNames.fields field
FileNames.claimed field
FileNames.globbed field
FileNames.units field
FileNames.members field
FileNames.root field
FileNames.contextless field
FileNames.legacy field
