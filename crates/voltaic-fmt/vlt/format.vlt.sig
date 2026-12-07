# voltaic 2 signature sidecar — generated, do not edit
render : usize -> &str -> ?2 -> String @ __vlt_a1 shared, __vlt_a2 shared, self shared
format : &Program -> &str -> String @ program shared, source shared
trimmed_tail : String -> String @ text owned
merged_imports : &[Item] -> Vec<Item> ! mut top @ items shared
import_run : Vec<ImportDecl> -> Vec<Item> ! mut top @ run shared
stays_on_top : &Trivia -> bool @ trivium shared
mergeable : &ImportDecl -> Option<(String, Vec<String>)> ! none @ decl shared
braced : &str -> Vec<String> -> String @ prefix shared, names shared
render : usize -> &str -> Item -> String @ indent owned, src owned, self owned
render : usize -> &str -> Stmt -> String @ indent owned, src owned, self owned
render : usize -> &str -> Expr -> String @ indent owned, src owned, self owned
render : usize -> &str -> Pattern -> String @ _indent shared, _src shared, self owned
Item.render method
Stmt.render method
Expr.render method
Pattern.render method
Render.render requires usize -> &str -> &self -> String
