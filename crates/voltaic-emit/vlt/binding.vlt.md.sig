# voltaic 2 signature sidecar — generated, do not edit
annotated_binding : &Binding -> (Option<String>, &Expr) @ b shared
selects_a_container : &Expr -> bool @ __vlt_a0 shared
collects_a_sequence : &Expr -> bool @ __vlt_a0 shared
bind_block : &Ident -> &[Stmt] -> usize -> String ! diverge @ method shared, stmts shared, indent owned
do_block : DoForm -> String @ form shared
statement_do : &[Stmt] -> Option<(&[Stmt], &Stmt, &Block)> ! none @ stmts shared
emit_statement_do : &mut Sink<'_> -> &[Stmt] -> &Stmt -> &Block -> usize -> () ! mut at + mut row + diverge @ out shared, prefix shared, stmt shared, body shared, indent shared
do_binds : &Expr -> bool ! diverge @ e shared
breaks_with_value : &Block -> Option<&str> -> bool -> bool ! diverge @ body shared, own shared, nested shared
break_valued : &Expr -> Option<&str> -> bool -> bool ! diverge @ e shared, own owned, nested owned
sequenced : &Block -> Block ! mut at + mut row + diverge @ body shared
enter : BindMode -> BindScope @ mode owned
mode : BindMode
drop : BindScope -> () @ it unique
enter : BindingTable -> BindingScope @ table shared
kind_of : &str -> Option<BindingKind> ! none + diverge @ name shared
current : BindingTable
declare_lazy : &str -> () @ name shared
shadow : &str -> () @ name shared
drop : BindingScope -> () @ it unique
gather : BindingTable -> &[Item] -> &[String] -> &mut Vec<String> -> () @ it unique, items shared, prefix shared, ambiguous shared
insert : BindingTable -> String -> BindingKind -> &mut Vec<String> -> () @ it unique, key shared, kind shared, ambiguous shared
kind_of : BindingTable -> &str -> Option<BindingKind> ! none + diverge @ it shared, name shared
from_items : &[Item] -> BindingTable @ items shared
classify : &FnDecl -> Option<BindingKind> ! none @ decl shared
is_upper_case : &str -> bool @ name shared
binding_text : &str -> String @ name owned
lazy_name : &Expr -> Option<&str> ! none @ __vlt_a0 shared
lazy_text : &str -> Option<&str> ! none @ name owned
member_word : &str -> String @ name owned
path_word : &str -> String @ name owned
emit_bind : &Option<Pattern> -> &Expr -> usize -> String @ pattern shared, value shared, indent shared
emit_where_locals : &mut Sink<'_> -> &[Stmt] -> usize -> () ! mut done + mut visiting + diverge @ out shared, wheres shared, indent shared
one_tail_expression : &Clause -> bool -> Option<&Stmt> ! none @ clause shared, tail shared
where_order : &[Stmt] -> Vec<usize> ! mut done + mut visiting + diverge @ entries shared
visit : usize -> &[Vec<usize>] -> &mut [bool] -> &mut [bool] -> &mut Vec<usize> -> () ! mut done + mut visiting + diverge @ at shared, graph shared, done unique, visiting unique, sorted shared
BindScope.previous field
BindScope.enter method
BindScope.mode method
BindScope.drop method
BindingScope.previous field
BindingScope.enter method
BindingScope.kind_of method
BindingScope.current method
BindingScope.declare_lazy method
BindingScope.shadow method
BindingScope.drop method
BindingTable.kinds field
BindingTable.gather method
BindingTable.insert method
BindingTable.kind_of method
BindingTable.from_items method
