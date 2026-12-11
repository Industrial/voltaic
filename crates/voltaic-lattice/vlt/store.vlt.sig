# voltaic 2 signature sidecar — generated, do not edit
push : Store -> Obligation -> Provenance -> usize ! none @ it shared, obligation shared, provenance shared
require : Store -> Obligation -> Span -> Reason -> usize ! none @ it shared, obligation owned, span owned, reason owned
require_from : Store -> usize -> Obligation -> Span -> Reason -> usize ! none @ it shared, parent owned, obligation owned, span owned, reason owned
at : Store -> usize -> Option<&Constraint> ! none @ it shared, index shared
site : Store -> Span -> Ty -> () ! none @ it shared, span owned, constructor owned
chain : Store -> usize -> Vec<Provenance> ! none + mut cursor @ it shared, index shared
chain_indices : Store -> usize -> Vec<usize> ! none + mut cursor @ it shared, index shared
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
