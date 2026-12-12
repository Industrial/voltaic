# voltaic 2 signature sidecar — generated, do not edit
pattern_text : &Pattern -> String ! mut body @ pattern shared
binary_of : &Pattern -> Option<BinaryLowering> ! none + mut body @ pattern shared
field_lets : &Pattern -> Vec<String> ! mut body @ pattern shared
arm_pattern_text : &Pattern -> usize -> usize -> String ! mut body @ pattern shared, indent shared, after shared
expanded : &Pattern -> usize -> Pattern ! mut body @ pattern owned, depth owned
rebuilt : &Pattern -> usize -> Pattern ! mut body @ pattern shared, depth shared
substituted_field : &BitField -> &str -> &Pattern -> BitField @ field shared, param owned, actual owned
substituted_tail : &Pattern -> &str -> &Pattern -> Pattern @ tail shared, param shared, actual shared
substituted : &Pattern -> &str -> &Pattern -> Pattern @ body shared, param owned, actual owned
enter : SynonymTable -> SynonymScope @ table shared
lookup : &str -> Option<voltaic_ast::PatternSynonym> ! none @ name shared
drop : SynonymScope -> () @ it shared
get : SynonymTable -> &str -> Option<PatternSynonym> ! none @ it shared, name shared
from_items : &[Item] -> SynonymTable @ items shared
RUST_MAX_WIDTH : usize
SynonymScope.previous field
SynonymScope.enter method
SynonymScope.lookup method
SynonymScope.drop method
SynonymTable.by_name field
SynonymTable.get method
SynonymTable.from_items method
