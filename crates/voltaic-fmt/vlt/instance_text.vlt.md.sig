# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:61be436d6d7ed79954751a096931a16a315629edbb15403adf0eeb2352556ca6 owned_signature
hash vh1:281af282f12ecc937294ed4e52120760e09027588f97bdf5782eb604174b6b7d instance_text
hash vh1:e159d5cd925b68086fc25b317198e3818c0fdd1a4262a71ee1b7c0835fe181e7 target_text
hash vh1:a12b1d86fc7c76dbc2fdc10e478e7becd14d443a4b0f8eaf252305f5370fa230 leading_lines
hash vh1:4ea02718f5fc6e1be2a7a30b87942971baaad5b1d2de6b99787c2a52844cbab7 blank_trivium
hash vh1:a88bb119eb35218d94be2a010556642402484e6917bafdeea84caea0915a5d8c is_inner
hash vh1:cb1a6559122bf671622d07f7db6b4bfff6239212781c25d694edbb37fed9c62b is_detaching
hash vh1:121628bd6a7d23fecdea012931dd98b0df5245cd9a6b52edb38590bbc7bf02a7 settled_leading
hash vh1:2f580b799268703b82c3b6cb00f84f529295e9493b76c443390d64ff220c21b2 split_visibility
hash vh1:47bfc7e9ce00eb5b130f758e491eaf993c875c742e66718f148fdade24f28efb tight_word
hash vh1:e927907a7d2d24dd359ef973690d7929560ef1ad79e4c85c7652935083aeb9f5 signature_key
hash vh1:5bbf4f7338fbb581d6f3eb049660a2bcc07a1215b0c2cf606ff5c71099933afe tight_shape
hash vh1:987c9cd509e226dcdf7fc138f930c72586dc2f28153492d7fcf994d614799349 body_line
hash vh1:01e0211cb219658e64ca5ef62bd488c50866c3eb0bfc5d630f6a872a48014177 keyed
hash vh1:a925c0734e0e4e8f8e2183aa005d8263ab3f0353a71ad27925f566c5fc2aaa7d item_keys
hash vh1:b763ccbba4009099178e1d1939a2a0c4440ac3e64a79b98cb262b69a1f27ba70 member_keys
hash vh1:2492188871ef9bc94075e64f76b4457e50a392167ef7cbd6e6ec6aeb9e0979ec spaced
hash vh1:1b6382878a71f717f7e2c565b994b0b9f26960dea01926e49ae7686b02196bc6 items_text
hash vh1:0bad8addf16ef80cd7e8f18fd35019b5933913a440b50dd375b4841dc0fe8d0e field_names
hash vh1:bdbc10f1350a10736dce9f4e2165dbdeb31d30417d7d360e2cf54a63102e2ef2 class_block_instance
hash vh1:abab031cb0652e2dd359fa1304840756b37f396e8c8a7647e8e855a304032ab9 class_block_text
hash vh1:95ce5d48386cf384684272bcd20a5bd55f6400d024063796952b8ebdf73a707e unqualify
hash vh1:bdf88c6b65344d6b21dbca2745007af341af4f081cc7536c42ba3f46d3b69dde members_text
hash vh1:7e7fa1be321b6557f1ac6f722fe23315422d91f0fcf64710448bd9aa5a886aff member_leading
hash vh1:58e36cabd6452021aaedefcb5b53d6f364def0f0bd9f4f7a7638eb5c7f72eeb0 member_text_led
hash vh1:ba127fb9340737f17015708d81f6ab747a1d56a85917e7a705efc8cbd19895bc same_line
hash vh1:dffdaf761191a231c2b624a00907845be17b176ac4807027a0b5b90e0d062b42 continues_its_line
hash vh1:f92e0f1a94f5038d076e70bdc8d2386ffb188eb89cfb5b7933d5b945f975ae40 signature_line
hash vh1:c368e0ec3d2db1e6f47d34f70bd8d46e3a5735a941989fb25651a817ce00866b visibility_text
