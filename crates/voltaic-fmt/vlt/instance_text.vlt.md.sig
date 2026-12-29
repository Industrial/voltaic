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
hash vh1:27fdcc04b0b318e088a8e42de6e836cd1c0e3ce9bf2111a4129d1caa0ed9613f owned_signature
hash vh1:12249476c73b6cfae0fc60c96fa51807e15cb6c372189d5477dca86a0833d63d instance_text
hash vh1:76482a8b96f5887a4f3694754f40783ee8632c507e189c5a89c64932a5ebea18 target_text
hash vh1:ac58c05289cb40f749800a29bc03c996c7cf4c7a996c5317f2eac145f5c649d8 leading_lines
hash vh1:4ea02718f5fc6e1be2a7a30b87942971baaad5b1d2de6b99787c2a52844cbab7 blank_trivium
hash vh1:a88bb119eb35218d94be2a010556642402484e6917bafdeea84caea0915a5d8c is_inner
hash vh1:cb1a6559122bf671622d07f7db6b4bfff6239212781c25d694edbb37fed9c62b is_detaching
hash vh1:121628bd6a7d23fecdea012931dd98b0df5245cd9a6b52edb38590bbc7bf02a7 settled_leading
hash vh1:091308f98ce18aad21bbc04525ac3b5e040c45b9bddb8f6cb7e830b378553d39 split_visibility
hash vh1:89220664c4963a4b076ad5d2b4ae304618909d5437ad3c752f0291897d496ffa tight_word
hash vh1:f2ed3fb54ccca3f0ef0fb6ca68dab09babae652cc0ef8ed609ee81d8a98cbe52 signature_key
hash vh1:5bbf4f7338fbb581d6f3eb049660a2bcc07a1215b0c2cf606ff5c71099933afe tight_shape
hash vh1:987c9cd509e226dcdf7fc138f930c72586dc2f28153492d7fcf994d614799349 body_line
hash vh1:01e0211cb219658e64ca5ef62bd488c50866c3eb0bfc5d630f6a872a48014177 keyed
hash vh1:d964beaf54e6542a58dc57e0bd28741d8874dbfca35b8163d8f7c19caf1953f7 item_keys
hash vh1:43c0cd8c374051195ecbcfdcd7947e96ad13b0e484511340370204d5e07d7df4 member_keys
hash vh1:2492188871ef9bc94075e64f76b4457e50a392167ef7cbd6e6ec6aeb9e0979ec spaced
hash vh1:9a5d140aae08ac2649748b2fa6310a3d9190a012a35e2ee3653b77100d782592 items_text
hash vh1:5af3433ba0535d76cb6c8ad3cf9d539e3c798f21f4a11921e5f3496bad323cf0 field_names
hash vh1:bdbc10f1350a10736dce9f4e2165dbdeb31d30417d7d360e2cf54a63102e2ef2 class_block_instance
hash vh1:cc96d01c5a1c90e8867e6e4a6955f33566ed8659206d6481ee100fed023ae586 class_block_text
hash vh1:81a99f71b9c393f6438f7a2b04c569c82e47b813e7a9ba34524bc6817d3a9a58 unqualify
hash vh1:32584e89086661c894c3a8138e29a71a607ae0a30e39484c7abe7e8a73900a9d members_text
hash vh1:7e7fa1be321b6557f1ac6f722fe23315422d91f0fcf64710448bd9aa5a886aff member_leading
hash vh1:6b54d811c597c862440fc15b7aaf3eaac8c6911c66fac3d68ea857fb2087ff09 member_text_led
hash vh1:ba127fb9340737f17015708d81f6ab747a1d56a85917e7a705efc8cbd19895bc same_line
hash vh1:dffdaf761191a231c2b624a00907845be17b176ac4807027a0b5b90e0d062b42 continues_its_line
hash vh1:2953dd50f9de74ceb021a809edaeee1f62b69a7db2509a2d971a9f6febd01449 signature_line
hash vh1:c368e0ec3d2db1e6f47d34f70bd8d46e3a5735a941989fb25651a817ce00866b visibility_text
