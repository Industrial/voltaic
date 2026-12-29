# voltaic 2 signature sidecar — generated, do not edit
owned_signature : &FnDecl -> String -> String @ decl shared, signature owned
instance_text : &InstanceDecl -> usize -> &str -> String ! mut bare + mut pending + mut previous @ decl shared, indent owned, source owned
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
item_keys : &Item -> &[Trivia] -> &str -> (Option<String>, Option<String>) @ item shared, lead owned, text shared
member_keys : &ClassMember -> &[Trivia] -> &str -> (Option<String>, Option<String>) @ member shared, lead owned, text shared
spaced : Vec<(String, Option<String>, Option<String>)> -> String ! mut previous @ pieces shared
flush_group : &mut Vec<(String, Option<String>, Option<String>)> -> &mut Vec<(String, Option<String>, Option<String>)> -> &Option<String> -> usize -> () ! mut previous @ owned shared, group shared, open shared, indent shared
items_text : &[Item] -> usize -> &str -> String ! mut at + mut commented + mut end + mut open + mut out + mut pending + mut previous + mut quoted + mut rest + mut signed + mut text + diverge @ items shared, indent shared, source owned
field_names : &DataDecl -> Vec<String> @ decl shared
class_block_instance : &InstanceDecl -> &str -> bool @ decl shared, source shared
unwritten : &InstanceDecl -> &str -> bool @ decl shared, source shared
indented : &InstanceDecl -> &str -> bool @ decl shared, source shared
block_header : &InstanceDecl -> &str -> String @ decl shared, source shared
class_block_text : &InstanceDecl -> usize -> &str -> String ! mut pending + mut previous @ decl shared, indent shared, source shared
char_quote : &[char] -> usize -> bool @ chars shared, at shared
ident_char : char -> bool @ c shared
bare_use : &str -> &str -> bool ! mut at + mut quoted + diverge @ text shared, word shared
receiver_name : &str -> &str -> Option<String> ! none + mut at + mut end + diverge @ text shared, owner shared
renamed_to_self : &str -> &str -> String ! mut at + mut quoted + diverge @ text shared, name shared
unqualify : &str -> &str -> &[String] -> String ! mut at + mut commented + mut end + mut out + mut quoted + mut rest + mut signed + mut text + diverge @ written shared, owner shared, fields shared
spells : &[char] -> usize -> &str -> bool @ chars shared, at shared, word shared
signature_row : &[char] -> usize -> bool @ chars shared, at shared
itify : &str -> String ! mut at + mut commented + mut quoted + mut signed + diverge @ text shared
members_text : &[ClassMember] -> usize -> &str -> String ! mut pending + mut previous @ members shared, indent shared, source shared
member_leading : &ClassMember -> &[Trivia] @ member shared
member_text_led : &ClassMember -> &[Trivia] -> usize -> &str -> String @ member shared, lead shared, indent shared, source shared
same_line : &str -> usize -> usize -> bool @ source shared, left shared, right shared
continues_its_line : &str -> usize -> bool @ source shared, at shared
signature_line : &FnDecl -> &str -> Option<String> ! none @ decl shared, source shared
visibility_text : &Visibility -> String @ visibility shared
