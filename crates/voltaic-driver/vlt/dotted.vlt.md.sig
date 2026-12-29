# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
Reach.Modules variant 0
Reach.Member variant 0
Reach.Closed variant 0
Head.Module variant 0
Head.Type variant 0
Head.Value variant 0
hash vh1:64ec843e60994979dfd6bc784ac8c2670e0c72cab88aadcfd8ec42467b0cd2e8 Reach
hash vh1:61e1a291aabc51ff484acd0fbe20c5b7a921f52baab64b9dbfb670c93e51e445 Head
hash vh1:5436fea4de544223ce74574a101f3be1894953490ded8f09868e4f1b656efb61 DotScope
hash vh1:da5aa936087302966b1e23638b359bbb9ae0525057aadf5bf5ebe3e8f564e999 resolve_dotted
hash vh1:e949a61062b339f3de28816fa104eed4735698c417caa8f14a4b34ff3b194063 dotted_site
hash vh1:cb448b1af7ea710e27b43cc54f3aa0b461e13c2ca5efa4d19e2bcb1a727c6d99 let_names
