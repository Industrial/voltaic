# voltaic 2 signature sidecar — generated, do not edit
push : Obligation -> Provenance -> Store -> usize ! none @ obligation shared, provenance shared, it shared
require : Obligation -> Span -> Reason -> Store -> usize ! none @ obligation owned, span owned, reason owned, it shared
require_from : usize -> Obligation -> Span -> Reason -> Store -> usize ! none @ parent owned, obligation owned, span owned, reason owned, it shared
at : usize -> Store -> Option<&Constraint> ! none @ index shared, it shared
site : Span -> Ty -> Store -> () ! none @ span owned, constructor owned, it shared
chain : usize -> Store -> Vec<Provenance> ! none + mut cursor @ index shared, it shared
chain_indices : usize -> Store -> Vec<usize> ! none + mut cursor @ index shared, it shared
fresh : Store -> Variable ! mut it @ it unique
fresh_hole : Store -> Ty ! mut it @ it unique
len : Store -> usize @ it shared
is_empty : Store -> bool @ it shared
variables : Store -> u32 @ it shared
all : Store -> &[Constraint] @ it shared
sites : Store -> &[crate::instantiation::Instantiation] @ it shared
new : Store
Store.constraints field
Store.next field
Store.sites field
Store.push method
Store.require method
Store.require_from method
Store.at method
Store.site method
Store.chain method
Store.chain_indices method
Store.fresh method
Store.fresh_hole method
Store.len method
Store.is_empty method
Store.variables method
Store.all method
Store.sites method
Store.new method
