# voltaic 2 signature sidecar — generated, do not edit
item_text : &Item -> usize -> &str -> String ! mut end + mut named + mut spaced + mut vis @ item shared, indent shared, source shared
class_text : &ClassDecl -> usize -> &str -> String @ decl shared, indent shared, source shared
clause_text : &Clause -> &str -> usize -> &str -> String @ clause shared, name shared, indent shared, source shared
on_the_eq_line : &Block -> &Clause -> bool @ block shared, clause shared
opens_a_block : &Expr -> bool @ expr shared
guards_text : &[Guard] -> usize -> &str -> String @ guards shared, indent shared, source shared
guard_row : &Block -> usize -> &str -> String @ body shared, indent shared, source shared
guard_arm : &Block -> usize -> &str -> String @ body shared, indent shared, source shared
bare_block : &Block -> Option<&Block> ! none @ block shared
inline_body : &Block -> usize -> &str -> String @ block shared, indent shared, source shared
const_text : &ConstDecl -> &str -> String @ decl shared, source shared
constructor_text : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
constructor_head : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
written : &TypeExpr -> &str -> String @ ty shared, source shared
headless_text : &Constructor -> usize -> &str -> String @ constructor shared, indent shared, source shared
data_text : &DataDecl -> usize -> &str -> String @ decl shared, indent shared, source shared
headless : &Constructor -> &DataDecl -> bool @ only shared, decl shared
errors_text : &ErrorsDecl -> usize -> String @ decl shared, indent shared
fn_text : &FnDecl -> usize -> &str -> String ! mut end + mut named + mut spaced + mut vis @ decl shared, indent shared, source shared
owned_signature : &FnDecl -> String -> String @ decl shared, signature owned
instance_text : &InstanceDecl -> usize -> &str -> String @ decl shared, indent shared, source shared
target_text : &TypeApp -> String @ target shared
leading_text : &Item -> usize -> String @ item shared, indent shared
member_text : &ClassMember -> usize -> &str -> String ! mut end + mut named + mut spaced + mut vis @ member shared, indent shared, source shared
same_line : &str -> usize -> usize -> bool @ source shared, left shared, right shared
continues_its_line : &str -> usize -> bool @ source shared, at shared
signature_line : &FnDecl -> &str -> Option<String> ! none + mut end + mut named + mut spaced @ decl shared, source shared
signature_spacing : &str -> String ! mut end + mut named + mut spaced @ line shared
visibility_text : &Visibility -> String @ visibility shared
