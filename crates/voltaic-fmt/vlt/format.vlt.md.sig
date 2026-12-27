# voltaic 2 signature sidecar — generated, do not edit
render : ?18 -> usize -> &str -> String @ it shared, __vlt_a1 shared, __vlt_a2 shared
format : &Program -> &str -> String ! mut decl + mut pair + mut table + mut top + diverge @ program owned, source owned
format_keeping_ladders : &Program -> &str -> String ! mut decl + mut pair + mut table + mut top + diverge @ program owned, source owned
format_with : &Program -> &str -> bool -> String ! mut decl + mut pair + mut table + mut top + diverge @ program shared, source shared, kept shared
format_items : &[Item] -> &str -> String ! mut decl + mut pair + mut table + mut top + diverge @ items shared, source owned
trimmed_tail : String -> String ! diverge @ text owned
merged_imports : &[Item] -> Vec<Item> ! mut decl + mut pair + mut top @ items shared
import_run : Vec<ImportDecl> -> Vec<Item> ! mut decl + mut pair + mut top @ run shared
stays_on_top : &Trivia -> bool @ trivium shared
mergeable : &ImportDecl -> Option<(String, Vec<String>)> ! none @ decl shared
braced : &str -> Vec<String> -> String @ prefix shared, names shared
render : Item -> usize -> &str -> String @ it shared, indent owned, src owned
render : Stmt -> usize -> &str -> String @ it shared, indent owned, src owned
render : Expr -> usize -> &str -> String @ it shared, indent owned, src owned
render : Pattern -> usize -> &str -> String @ it shared, _indent shared, _src shared
import_group : &ImportDecl -> u8 @ decl shared
enter : ArityTable -> ArityScope @ table shared
arity_of : &str -> Option<usize> ! none + diverge @ name shared
keeps_ladders : bool
label_of : Span -> Option<String> ! none + diverge @ span shared
written : Span -> String ! diverge @ span shared
keep : Span -> () @ span shared
kept : Span -> bool @ span shared
in_block : bool
block : bool -> bool @ inside shared
drop : ArityScope -> () @ it unique
written : ArityTable -> Span -> String ! diverge @ it shared, span shared
gather : ArityTable -> &[Item] -> &mut Vec<String> -> () @ it unique, items shared, ambiguous shared
arity_of : ArityTable -> &str -> Option<usize> ! none + diverge @ it shared, name shared
label_of : ArityTable -> Span -> Option<String> ! none + diverge @ it shared, span shared
labelled : ArityTable -> &[ArgLabel] -> ArityTable @ it owned, found shared
from_items : &[Item] -> ArityTable @ items shared
dotted : &str -> Span -> String @ text shared, span shared
bang_call : &[Expr] -> bool @ args shared
bare_lambda : Span -> bool ! diverge @ span shared
worded : usize -> usize -> &str -> bool @ from owned, to owned, word shared
worded_not : Span -> bool ! diverge @ span shared
Item.render method
Stmt.render method
Expr.render method
Pattern.render method
ArityScope.previous field
ArityScope.enter method
ArityScope.arity_of method
ArityScope.keeps_ladders method
ArityScope.label_of method
ArityScope.written method
ArityScope.keep method
ArityScope.kept method
ArityScope.in_block method
ArityScope.block method
ArityScope.drop method
ArityTable.arities field
ArityTable.labels field
ArityTable.keeps_ladders field
ArityTable.source field
ArityTable.kept field
ArityTable.in_block field
ArityTable.written method
ArityTable.gather method
ArityTable.arity_of method
ArityTable.label_of method
ArityTable.labelled method
ArityTable.from_items method
Render.render requires &self -> usize -> &str -> String
