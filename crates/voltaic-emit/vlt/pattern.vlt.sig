# voltaic 2 signature sidecar — generated, do not edit
pattern_text : &Pattern -> String ! mut body + diverge @ pattern shared
binary_of : &Pattern -> Option<BinaryLowering> ! none + mut body + diverge @ pattern shared
field_lets : &Pattern -> Vec<String> ! mut body + diverge @ pattern shared
arm_pattern_text : &Pattern -> usize -> usize -> String ! mut body + diverge @ pattern shared, indent shared, after shared
expanded : &Pattern -> usize -> Pattern ! mut body + diverge @ pattern owned, depth owned
rebuilt : &Pattern -> usize -> Pattern ! mut body + diverge @ pattern shared, depth shared
substituted_field : &BitField -> &str -> &Pattern -> BitField ! diverge @ field shared, param owned, actual owned
substituted_tail : &Pattern -> &str -> &Pattern -> Pattern @ tail shared, param shared, actual shared
substituted : &Pattern -> &str -> &Pattern -> Pattern ! diverge @ body shared, param owned, actual owned
enter : SynonymTable -> SynonymScope @ table shared
lookup : &str -> Option<voltaic_ast::PatternSynonym> ! none @ name shared
drop : SynonymScope -> () @ it shared
get : SynonymTable -> &str -> Option<PatternSynonym> ! none @ it shared, name shared
from_items : &[Item] -> SynonymTable ! diverge @ items shared
enter : PhantomTable -> PhantomScope @ table shared
fields_of : &str -> Vec<String> @ path shared
drop : PhantomScope -> () @ it shared
markers_of : PhantomTable -> &str -> Vec<String> @ it shared, name shared
gather : PhantomTable -> &[Item] -> () ! diverge @ it shared, items shared
from_items : &[Item] -> PhantomTable ! diverge @ items shared
phantom_fields : &DataDecl -> Vec<String> @ decl shared
RUST_MAX_WIDTH : usize
RUST_ARRAY_WIDTH : usize
SynonymScope.previous field
SynonymScope.enter method
SynonymScope.lookup method
SynonymScope.drop method
SynonymTable.by_name field
SynonymTable.get method
SynonymTable.from_items method
PhantomScope.previous field
PhantomScope.enter method
PhantomScope.fields_of method
PhantomScope.drop method
PhantomTable.by_name field
PhantomTable.markers_of method
PhantomTable.gather method
PhantomTable.from_items method
