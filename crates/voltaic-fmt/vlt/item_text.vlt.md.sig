# voltaic 2 signature sidecar — generated, do not edit
item_text : &Item -> usize -> &str -> String ! mut moved + mut next + mut seen + mut vis + diverge @ item owned, indent owned, source owned
item_text_led : &Item -> &[Trivia] -> usize -> &str -> String ! mut moved + mut next + mut seen + mut vis + diverge @ item shared, lead shared, indent owned, source owned
class_text : &ClassDecl -> usize -> &str -> String @ decl shared, indent shared, source shared
clause_head : &Clause -> &str -> usize -> &str -> String @ clause shared, name shared, indent shared, source shared
implied : &Refinement -> &Clause -> Expr @ refined shared, clause shared
clause_text : &Clause -> &str -> bool -> usize -> usize -> &str -> String @ clause shared, name shared, signed shared, width shared, indent shared, source shared
on_the_eq_line : &Block -> &Clause -> bool -> bool @ block shared, clause shared, signed shared
opens_a_block : &Expr -> bool @ __vlt_a0 shared
guards_text : &[Guard] -> usize -> &str -> String @ guards shared, indent shared, source shared
guard_row : &Block -> usize -> &str -> String @ body shared, indent shared, source shared
guard_arm : &Block -> usize -> &str -> String @ body shared, indent shared, source shared
bare_block : &Block -> Option<&Block> ! none @ block shared
inline_body : &Block -> usize -> &str -> String @ block shared, indent shared, source shared
const_text : &ConstDecl -> &str -> String @ decl shared, source shared
constructor_text : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
constructor_head : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
record_lines : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
headless_text : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
data_text : &DataDecl -> usize -> &str -> String @ decl shared, indent shared, source shared
data_body : &DataDecl -> usize -> &str -> String @ decl shared, indent shared, source shared
headless : &Constructor -> &DataDecl -> bool @ only shared, decl shared
errors_text : &ErrorsDecl -> usize -> String @ decl shared, indent shared
expanded_clauses : &FnDecl -> &str -> Vec<Clause> ! mut next + mut seen + diverge @ decl shared, source shared
test_of : &Guard -> Option<(String, Pattern)> ! none @ row shared
named_test : &Pattern -> &Expr -> Option<(String, Pattern)> ! none @ pattern shared, __vlt_a1 shared
is_path_binding : &Pattern -> bool @ __vlt_a0 shared
has_record : &Pattern -> bool ! diverge @ pattern shared
binds : &Pattern -> &str -> bool @ __vlt_a0 shared, name shared
words : &str -> Vec<String> @ text shared
word_char : char -> char @ c owned
mentions : &str -> &str -> bool @ text shared, name shared
unused_binding : &Pattern -> &str -> bool @ __vlt_a0 shared, text shared
is_wildcard : &Pattern -> bool @ __vlt_a0 shared
is_binary : &Pattern -> bool @ __vlt_a0 shared
is_ident : &Expr -> bool @ __vlt_a0 shared
clause_rows : &Clause -> Option<Vec<Guard>> ! none @ clause shared
ladder_equations : &Clause -> &str -> Option<Vec<Clause>> ! none + mut next + mut seen + diverge @ clause shared, source shared
fn_text : &FnDecl -> usize -> &str -> String ! mut next + mut seen + mut vis + diverge @ decl shared, indent shared, source shared
head_name : &FnDecl -> &Clause -> &str -> String @ decl shared, clause shared, source shared
import_path : &ImportDecl -> String @ decl shared
indented_hatch : &InlineRust -> bool @ decl shared
spelled_data : &DataDecl -> bool @ decl shared
uneven_or : &Pattern -> bool ! mut seen @ pattern shared
implied_receiver : &Pattern -> bool @ __vlt_a0 shared
