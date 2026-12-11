# voltaic 2 signature sidecar — generated, do not edit
item_text : &Item -> usize -> &str -> String ! mut at + mut commented + mut end + mut moved + mut named + mut next + mut open + mut out + mut pending + mut previous + mut quoted + mut rest + mut signed + mut spaced + mut text + mut vis @ item owned, indent owned, source owned
item_text_led : &Item -> &[Trivia] -> usize -> &str -> String ! mut at + mut commented + mut end + mut moved + mut named + mut next + mut open + mut out + mut pending + mut previous + mut quoted + mut rest + mut signed + mut spaced + mut text + mut vis @ item shared, lead shared, indent owned, source owned
class_text : &ClassDecl -> usize -> &str -> String ! mut end + mut named + mut next + mut pending + mut previous + mut spaced + mut vis @ decl shared, indent shared, source shared
clause_head : &Clause -> &str -> usize -> &str -> String @ clause shared, name shared, indent shared, source shared
clause_text : &Clause -> &str -> bool -> usize -> usize -> &str -> String @ clause shared, name shared, signed shared, width shared, indent shared, source shared
on_the_eq_line : &Block -> &Clause -> bool -> bool @ block shared, clause shared, signed shared
opens_a_block : &Expr -> bool @ __vlt_a0 shared
guards_text : &[Guard] -> usize -> &str -> String @ guards shared, indent shared, source shared
guard_row : &Block -> usize -> &str -> String @ body shared, indent shared, source shared
guard_arm : &Block -> usize -> &str -> String @ body shared, indent shared, source shared
bare_block : &Block -> Option<&Block> ! none @ block shared
inline_body : &Block -> usize -> &str -> String @ block shared, indent shared, source shared
const_text : &ConstDecl -> &str -> String @ decl shared, source shared
constructor_text : &Constructor -> usize -> &str -> String ! mut previous @ constructor shared, indent shared, source shared
constructor_head : &Constructor -> usize -> &str -> String ! mut previous @ constructor shared, indent shared, source shared
record_lines : &Constructor -> usize -> &str -> String ! mut previous @ constructor shared, indent shared, source shared
field_type : &TypeExpr -> &str -> String ! mut previous @ ty shared, source shared
raw_words : &TypeExpr -> &str -> String ! mut previous @ ty shared, source shared
type_text : &TypeExpr -> &str -> String ! mut previous @ ty shared, source shared
headless_text : &Constructor -> usize -> &str -> String ! mut previous @ constructor shared, indent shared, source shared
data_text : &DataDecl -> usize -> &str -> String ! mut previous @ decl shared, indent shared, source shared
headless : &Constructor -> &DataDecl -> bool @ only shared, decl shared
errors_text : &ErrorsDecl -> usize -> String @ decl shared, indent shared
expanded_clauses : &FnDecl -> &str -> Vec<Clause> ! none + mut next + mut previous @ decl shared, source shared
test_of : &Guard -> Option<(String, Pattern)> ! none @ row shared
named_test : &Pattern -> &Expr -> Option<(String, Pattern)> ! none @ pattern shared, __vlt_a1 shared
binds : &Pattern -> &str -> bool @ __vlt_a0 shared, name shared
words : &str -> Vec<String> ! mut previous @ text shared
word_char : char -> char @ c owned
mentions : &str -> &str -> bool ! mut previous @ text shared, name shared
unused_binding : &Pattern -> &str -> bool ! mut previous @ __vlt_a0 shared, text shared
is_wildcard : &Pattern -> bool @ __vlt_a0 shared
is_ident : &Expr -> bool @ __vlt_a0 shared
clause_rows : &Clause -> Option<Vec<Guard>> ! none @ clause shared
ladder_equations : &Clause -> &str -> Option<Vec<Clause>> ! none + mut next + mut previous @ clause shared, source shared
fn_text : &FnDecl -> usize -> &str -> String ! mut end + mut named + mut next + mut previous + mut spaced + mut vis @ decl shared, indent shared, source shared
owned_signature : &FnDecl -> String -> String @ decl shared, signature owned
instance_text : &InstanceDecl -> usize -> &str -> String ! mut end + mut named + mut next + mut pending + mut previous + mut spaced + mut vis @ decl shared, indent shared, source shared
target_text : &TypeApp -> String @ target shared
leading_lines : &[Trivia] -> usize -> String @ lead shared, indent shared
blank_trivium : usize -> Trivia @ _at shared
is_inner : &Trivia -> bool @ trivium shared
is_detaching : &Trivia -> bool @ trivium shared
settled_leading : &[Trivia] -> Vec<Trivia> ! mut pending @ lead shared
split_visibility : &str -> (String, String) @ text shared
tight_word : &str -> Option<String> ! none @ text shared
signature_key : &str -> String @ text shared
tight_shape : &[Trivia] -> &str -> bool @ lead shared, text shared
body_line : &str -> String @ text shared
keyed : Option<String> -> &[Trivia] -> (Option<String>, Option<String>) @ key owned, lead shared
item_keys : &Item -> &[Trivia] -> &str -> (Option<String>, Option<String>) ! none @ item shared, lead owned, text shared
member_keys : &ClassMember -> &[Trivia] -> &str -> (Option<String>, Option<String>) ! none @ member shared, lead owned, text shared
spaced : Vec<(String, Option<String>, Option<String>)> -> String ! mut previous @ pieces shared
flush_group : &mut Vec<(String, Option<String>, Option<String>)> -> &mut Vec<(String, Option<String>, Option<String>)> -> &Option<String> -> usize -> () ! mut previous @ owned shared, group shared, open shared, indent shared
items_text : &[Item] -> usize -> &str -> String ! mut at + mut commented + mut end + mut moved + mut named + mut next + mut open + mut out + mut pending + mut previous + mut quoted + mut rest + mut signed + mut spaced + mut text + mut vis @ items shared, indent shared, source shared
field_names : &DataDecl -> Vec<String> @ decl shared
ident_char : char -> bool @ c shared
bare_use : &str -> &str -> bool ! mut at + mut quoted @ text shared, word shared
receiver_name : &str -> &str -> Option<String> ! none + mut at + mut end @ text shared, owner shared
renamed_to_self : &str -> &str -> String ! mut at + mut quoted @ text shared, name shared
unqualify : &str -> &str -> &[String] -> String ! mut at + mut commented + mut end + mut out + mut quoted + mut rest + mut signed + mut text @ written shared, owner shared, fields shared
spells : &[char] -> usize -> &str -> bool @ chars shared, at shared, word shared
signature_row : &[char] -> usize -> bool @ chars shared, at shared
itify : &str -> String ! mut at + mut commented + mut quoted + mut signed @ text shared
members_text : &[ClassMember] -> usize -> &str -> String ! mut end + mut named + mut next + mut pending + mut previous + mut spaced + mut vis @ members shared, indent shared, source shared
member_leading : &ClassMember -> &[Trivia] @ member shared
member_text_led : &ClassMember -> &[Trivia] -> usize -> &str -> String ! mut end + mut named + mut next + mut previous + mut spaced + mut vis @ member shared, lead shared, indent shared, source shared
same_line : &str -> usize -> usize -> bool @ source shared, left shared, right shared
continues_its_line : &str -> usize -> bool @ source shared, at shared
signature_line : &FnDecl -> &str -> Option<String> ! none + mut end + mut named + mut previous + mut spaced @ decl shared, source shared
signature_types : &str -> String @ line shared
signature_spacing : &str -> String ! mut end + mut named + mut previous + mut spaced @ line shared
visibility_text : &Visibility -> String @ visibility shared
same_words : &str -> &str -> bool @ a shared, b shared
word_chars : &str -> String @ s shared
