# voltaic 2 signature sidecar — generated, do not edit
render : ?0 -> usize -> &str -> String @ it shared, __vlt_a1 shared, __vlt_a2 shared
format : &Program -> &str -> String ! mut decl + mut pair + mut top @ program shared, source shared
format_items : &[Item] -> &str -> String ! mut decl + mut pair + mut top @ items shared, source owned
trimmed_tail : String -> String @ text owned
merged_imports : &[Item] -> Vec<Item> ! mut decl + mut pair + mut top @ items shared
import_run : Vec<ImportDecl> -> Vec<Item> ! mut decl + mut pair + mut top @ run shared
stays_on_top : &Trivia -> bool @ trivium shared
mergeable : &ImportDecl -> Option<(String, Vec<String>)> ! none @ decl shared
braced : &str -> Vec<String> -> String @ prefix shared, names shared
render : Item -> usize -> &str -> String @ it owned, indent owned, src owned
render : Stmt -> usize -> &str -> String @ it owned, indent owned, src owned
render : Expr -> usize -> &str -> String @ it owned, indent owned, src owned
render : Pattern -> usize -> &str -> String @ it owned, _indent shared, _src shared
import_group : &ImportDecl -> u8 @ decl shared
enter : ArityTable -> ArityScope @ table shared
arity_of : &str -> Option<usize> ! none @ name shared
label_of : Span -> Option<String> ! none @ span shared
drop : ArityScope -> () @ it shared
gather : ArityTable -> &[Item] -> &mut Vec<String> -> () @ it shared, items shared, ambiguous shared
arity_of : ArityTable -> &str -> Option<usize> ! none @ it shared, name shared
label_of : ArityTable -> Span -> Option<String> ! none @ it shared, span shared
labelled : ArityTable -> &[ArgLabel] -> ArityTable @ it shared, found shared
from_items : &[Item] -> ArityTable @ items shared
Item.render method
Stmt.render method
Expr.render method
Pattern.render method
ArityScope.previous field
ArityScope.enter method
ArityScope.arity_of method
ArityScope.label_of method
ArityScope.drop method
ArityTable.arities field
ArityTable.labels field
ArityTable.gather method
ArityTable.arity_of method
ArityTable.label_of method
ArityTable.labelled method
ArityTable.from_items method
Render.render requires &self -> usize -> &str -> String
