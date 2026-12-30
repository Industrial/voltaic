# voltaic interface 1.0 — generated, do not edit
edition 4.0
attach : &mut Program -> &[Requirement] -> Vec<Attached> ! mut ? + mut at + mut bare + mut block + mut blocks + mut decl + mut depth + mut existing + mut group + mut groups + mut head + mut held + mut last + mut param + mut piece + mut ty + panic + diverge @ program shared, upstream owned
published : &[Requirement] -> Vec<Known> @ upstream shared
attach_items : &mut Vec<Item> -> Vec<Known> -> Vec<Attached> ! mut ? + mut at + mut bare + mut block + mut blocks + mut decl + mut depth + mut existing + mut group + mut groups + mut head + mut held + mut last + mut param + mut piece + mut ty + panic + diverge @ items shared, known shared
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
receiver_key : &Clause -> Option<String> ! none @ clause shared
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
hash vh1:0c58eabf30cbb9833687a3f69bafb7126ab9d73c4d53b70fa73f9c8f3769f41b Rename
hash vh1:824d1ae583be50ebd5273428f0443664f7644a17735016c78223e2bde725038c Attached
hash vh1:221ea242894416f806fb68bb4f3d85bb951eb314ef19b6ccc4498e9a0b3d83dc Known
hash vh1:5a5e8b8c7849b8513ec819a74b75e809e75bf2344612776631ae734d722d35f3 attach
hash vh1:d2886f7da12310898d3a475ccc970a281419b05f845be1c99fb8b5ad29a61cee published
hash vh1:37edd19e1b7f20a185afa465b8bf4829e1dd7d65f9edee5609e4facebf6f75fa receiver_of
hash vh1:dded780f5185a677ae272734706f8a9e74b21400cf31bab3514da416ed4d2fd4 requirements_of
hash vh1:6f01e94404a2b835cfaff2059587cb14174d6e592a7201b66a5cf6e58dbea5cb parameterised
hash vh1:9292cad161eb53a5b3a20e8850254a37cd0d35181e88937dd620bc9ed8a5d97e attaching_class
hash vh1:6950b61a0a2f54d60048df968cde0d01911245b2af2155f537ff0e9f65f7b0ba class_head
hash vh1:3a685e0c406b4487e7e3733982381db644b49fcbaac032f899a12e2d7d1e8703 class_args
hash vh1:d9ffc0f99d6e6df97137886159f15822bc8c652197e321262a1c8cfbc4574ffe class_block_problems
hash vh1:9819966a4562964599339b87676e2b4f9b2852e6d3f80a5e515ee7583be114c3 local_site
hash vh1:7755bdb87e96c22f25401622a44cde5a4a35c6fd701064e323623ab663318bf9 it_items
hash vh1:7eb5fc88b9db4ac58f71861054938ef22569b61ecc99d29b84535d92ec1d7bf3 rename_site
hash vh1:22a577d601dd66e86a7e87e360e809151d57e3d7838b0d7fb6b4aff60b97e2f3 split_receivers
