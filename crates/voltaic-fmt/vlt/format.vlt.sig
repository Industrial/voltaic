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
Item.render method
Stmt.render method
Expr.render method
Pattern.render method
Render.render requires &self -> usize -> &str -> String
