# voltaic 2 signature sidecar — generated, do not edit
push : Store -> Obligation -> Provenance -> usize ! none @ it unique, obligation shared, provenance shared
require : Store -> Obligation -> Span -> Reason -> usize ! none @ it unique, obligation owned, span owned, reason owned
require_from : Store -> usize -> Obligation -> Span -> Reason -> usize ! none @ it unique, parent owned, obligation owned, span owned, reason owned
at : Store -> usize -> Option<&Constraint> ! none @ it shared, index shared
site : Store -> Span -> Ty -> () ! none @ it unique, span shared, constructor shared
bind : Store -> &str -> Span -> Ty -> crate::query::Site -> Span -> () ! none @ it unique, name shared, span owned, held owned, site owned, visible owned
let_bound : Store -> &Binding -> () ! mut found @ it unique, binding shared
chain : Store -> usize -> Vec<Provenance> ! none + mut cursor + diverge @ it shared, index shared
chain_indices : Store -> usize -> Vec<usize> ! none + mut cursor + diverge @ it shared, index shared
fresh : Store -> Variable ! mut it @ it unique
fresh_hole : Store -> Ty ! mut it @ it unique
len : Store -> usize @ it shared
is_empty : Store -> bool @ it shared
variables : Store -> u32 @ it shared
all : Store -> &[Constraint] @ it shared
sites : Store -> &[crate::instantiation::Instantiation] @ it shared
locals : Store -> &[crate::query::Local] @ it shared
broadcast : Store -> crate::broadcast::Broadcast -> () ! none @ it unique, found shared
broadcasts : Store -> &[crate::broadcast::Broadcast] @ it shared
literal_hole : Store -> Span -> Ty ! none + mut it @ it unique, span owned
literals : Store -> &[(Span, Ty)] @ it shared
record : Store -> Span -> Ty -> () ! none @ it unique, span owned, shape owned
records : Store -> &[(Span, Ty)] @ it shared
typed : Store -> Span -> Ty -> () ! none @ it unique, span owned, seen owned
expressions : Store -> &[(Span, Ty)] @ it shared
used : Store -> &str -> Span -> Vec<(String, Ty)> -> () ! none @ it unique, function shared, span owned, variables owned
uses : Store -> &[crate::instantiation::Use] @ it shared
new : Store
measuring : &[voltaic_ast::Dimension] -> Store @ units shared
binds : &str -> bool @ name shared
Store.constraints field
Store.next field
Store.sites field
Store.locals field
Store.broadcasts field
Store.units field
Store.uses field
Store.literals field
Store.records field
Store.expressions field
Store.push method
Store.require method
Store.require_from method
Store.at method
Store.site method
Store.bind method
Store.let_bound method
Store.chain method
Store.chain_indices method
Store.fresh method
Store.fresh_hole method
Store.len method
Store.is_empty method
Store.variables method
Store.all method
Store.sites method
Store.locals method
Store.broadcast method
Store.broadcasts method
Store.literal_hole method
Store.literals method
Store.record method
Store.records method
Store.typed method
Store.expressions method
Store.used method
Store.uses method
Store.new method
Store.measuring method
