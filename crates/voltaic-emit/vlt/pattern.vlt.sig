# voltaic 2 signature sidecar — generated, do not edit
pattern_text : &Pattern -> String ! mut body @ pattern shared
expanded : &Pattern -> usize -> Pattern ! mut body @ pattern owned, depth owned
rebuilt : &Pattern -> usize -> Pattern ! mut body @ pattern shared, depth shared
substituted : &Pattern -> &str -> &Pattern -> Pattern @ body shared, param owned, actual owned
enter : SynonymTable -> SynonymScope @ table shared
lookup : &str -> Option<voltaic_ast::PatternSynonym> ! none @ name shared
drop : SynonymScope -> () @ it shared
get : SynonymTable -> &str -> Option<PatternSynonym> ! none @ it shared, name shared
from_items : &[Item] -> SynonymTable @ items shared
SynonymScope.previous field
SynonymScope.enter method
SynonymScope.lookup method
SynonymScope.drop method
SynonymTable.by_name field
SynonymTable.get method
SynonymTable.from_items method
