# voltaic interface 1.0 — generated, do not edit
edition 4.0
attach : &mut Program -> &[Requirement] -> Vec<Attached> ! mut ? + mut at + mut bare + mut block + mut blocks + mut decl + mut depth + mut existing + mut group + mut groups + mut head + mut held + mut last + mut param + mut piece + mut ty + panic + diverge @ program shared, upstream owned
published : &[Requirement] -> Vec<Known> @ upstream shared
attach_items : &mut Vec<Item> -> Vec<Known> -> Vec<Attached> ! mut ? + mut at + mut bare + mut block + mut blocks + mut decl + mut depth + mut existing + mut group + mut groups + mut head + mut held + mut last + mut param + mut piece + mut ty + panic + diverge @ items shared, known shared
attach_locals : &mut Program -> &[Requirement] -> Vec<(String, String, Span)> @ program shared, upstream shared
local_block : &mut Block -> &Locals -> () ! mut ? + mut at + mut bare + mut block + mut blocks + mut decl + mut depth + mut existing + mut first + mut group + mut groups + mut head + mut held + mut last + mut param + mut piece + mut ty + panic + diverge @ block unique, plan shared
local_member : &Expr -> bool @ e shared
unbind_target_vars : &mut InstanceDecl -> () @ block shared
member_of : FnDecl -> &[Known] -> &mut Vec<Item> -> Option<Placed> ! none + mut ? + mut decl + mut head + mut param + mut ty @ f shared, classes shared, items shared
place : &mut Vec<Item> -> &mut Vec<Attached> -> &[Known] -> Placed -> Option<String> -> () ! mut block + mut blocks + mut depth + mut existing + mut piece @ items shared, blocks unique, classes shared, placed shared, chosen shared
receiver_of : &FnDecl -> Option<(usize, TypeExpr, String)> ! none @ f shared
type_parameter : &str -> String @ binder shared
constant_of : &FnDecl -> &[Known] -> Option<Placed> ! none + mut head @ decl shared, classes shared
is_constant_name : &str -> bool @ name shared
constant_type : &[Known] -> &str -> Option<TypeExpr> ! none @ classes shared, name shared
requirements_of : &ClassDecl -> Known @ c shared
parameterised : &Known -> bool @ held shared
attaching_class : &[Known] -> &str -> Option<String> ! none @ classes shared, member shared
pool_for : &Option<String> -> &[Known] -> &[Known] -> Vec<Known> @ chosen shared, classes shared, ahead shared
class_head : &str -> String @ written shared
class_args : &str -> Vec<String> ! mut depth + mut piece @ written shared
written_args : &Option<String> -> &Option<String> -> Vec<String> ! mut depth + mut piece @ chosen shared, class_name shared
chosen_class : &[Known] -> &Option<String> -> &str -> Option<String> ! none @ classes shared, chosen shared, member shared
class_block_problems : &[Item] -> Vec<Known> -> Vec<(String, String, Span)> ! mut depth + mut piece + diverge @ items shared, known shared
target_of : &str -> Span -> TypeApp ! mut head @ text shared, span owned
as_member : &mut FnDecl -> usize -> &str -> () ! mut ? + mut param + mut ty @ decl shared, at shared, target shared
local_site : &mut Expr -> () ! mut ? + mut first + mut wanted + diverge @ e shared
it_items : &mut [Item] -> () ! mut ? + mut first + mut wanted + diverge @ items shared
it_members : &mut [ClassMember] -> () ! mut ? + mut first + mut wanted @ members shared
it_receiver : &mut FnDecl -> () ! mut ? + mut first + mut wanted @ decl shared
unsigned_it : &FnDecl -> bool @ decl shared
rename_receivers : &mut FnDecl -> &[String] -> () @ decl shared, binders shared
rename_site : &mut Expr -> &Rename -> () ! mut id @ e shared, rename shared
instance_of : Option<String> -> Vec<String> -> TypeApp -> Span -> ClassMember -> InstanceDecl @ class_name shared, args shared, target owned, span owned, member shared
split_receivers : FnDecl -> Vec<FnDecl> ! mut bare + mut group + mut groups + mut held + mut last + mut param @ f shared
group_starts : &FnDecl -> Vec<usize> ! mut held @ f shared
unled : Clause -> Clause ! mut bare @ clause shared
receiver_key : &Clause -> bool -> Option<String> ! none @ clause shared, constant shared
rename_params : &mut FnDecl -> &Clause -> () ! mut param @ decl shared, clause shared
state_indexed : &[Item] -> &str -> bool @ items shared, named shared
indexes : &Item -> &str -> bool @ __vlt_a0 shared, named shared
state_bounds : &[Item] -> Vec<(String, Vec<Ident>, Vec<Constraint>)> @ items shared
constrain : &mut InstanceDecl -> &[(String, Vec<Ident>, Vec<Constraint>)] -> () ! mut at + diverge @ block shared, declared shared
Rename.binder field
Rename.shadowed field
Attached.at field
Attached.class_name field
Attached.class_args field
Attached.target field
Attached.owner field
Attached.blanket field
Attached.span field
Known.class_name field
Known.names field
Known.params field
Known.constants field
Placed.member field
Placed.name field
Placed.target field
Placed.r#given field
Placed.span field
Locals.known field
Locals.problems field
hash vh1:0c58eabf30cbb9833687a3f69bafb7126ab9d73c4d53b70fa73f9c8f3769f41b Rename
hash vh1:824d1ae583be50ebd5273428f0443664f7644a17735016c78223e2bde725038c Attached
hash vh1:8662dc118ba1bf4d8717d5156729cd6e8860176b286bdc08a5bbc9cd33c15321 Known
hash vh1:d85d0a9f6ca948fd2cb93ff8a6a226af24061916282860443726f07934ec8b9f attach
hash vh1:aca9b6988f7bcb26bd44cbc779a3a524b6aa5bdfea3c407baf580a41eed6dfd6 published
hash vh1:c8fdcdf7c07d9ebe51e345a4018a837118b572a1e9b5615c15204f888dfcf250 Locals
hash vh1:d145dafb669a5728617f1de668499002f67c4cd30656c3ef82d69213f526738c attach_locals
hash vh1:f6c0f62f484722512cbb1e3976af6a976783a0f50180486ce7fabad0c3dd6384 local_block
hash vh1:37edd19e1b7f20a185afa465b8bf4829e1dd7d65f9edee5609e4facebf6f75fa receiver_of
hash vh1:3174c5003b76fff719f32b2b11175f674925df9ebc24f65c212176edc7533d3c requirements_of
hash vh1:5604745ae6ff8aa2a24f20c7bb23e40574f2fd0261fa2a93641dbfef8e470e9b parameterised
hash vh1:143e1aa773f3e029e8b120d1220c61f9f34ce941dc1ecdeca54811ee5a8d068f attaching_class
hash vh1:6950b61a0a2f54d60048df968cde0d01911245b2af2155f537ff0e9f65f7b0ba class_head
hash vh1:3a685e0c406b4487e7e3733982381db644b49fcbaac032f899a12e2d7d1e8703 class_args
hash vh1:48ffab0eaf01662011fa68e6faaffb055f125653d07618542c8cb9a8fcc28a15 class_block_problems
hash vh1:9ab44d3ed8460a1874a19e0ad13dcc540b435b401aad4a74f9beeec18f40796a local_site
hash vh1:d26412efbde4d0cb081a27fb28c4b54ec368eb6f47f8a356f9114515ea17dc9f it_items
hash vh1:7eb5fc88b9db4ac58f71861054938ef22569b61ecc99d29b84535d92ec1d7bf3 rename_site
hash vh1:60a29554fb223b2f3b6c0f8fa50ac494933923c889067cdcad2027a69e717bb1 split_receivers
