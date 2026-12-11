# voltaic 2 signature sidecar — generated, do not edit
push : Obligation -> Provenance -> Store -> usize ! none @ obligation shared, provenance shared, self shared
require : Obligation -> Span -> Reason -> Store -> usize ! none @ obligation owned, span owned, reason owned, self shared
require_from : usize -> Obligation -> Span -> Reason -> Store -> usize ! none @ parent owned, obligation owned, span owned, reason owned, self shared
at : usize -> Store -> Option<&Constraint> ! none @ index shared, self shared
site : Span -> Ty -> Store -> () ! none @ span owned, constructor owned, self shared
chain : usize -> Store -> Vec<Provenance> ! none + mut cursor @ index shared, self shared
chain_indices : usize -> Store -> Vec<usize> ! none + mut cursor @ index shared, self shared
fresh : Store -> Variable ! mut self @ self unique
fresh_hole : Store -> Ty ! mut self @ self unique
len : Store -> usize @ self shared
is_empty : Store -> bool @ self shared
variables : Store -> u32 @ self shared
all : Store -> &[Constraint] @ self shared
sites : Store -> &[crate::instantiation::Instantiation] @ self shared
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
