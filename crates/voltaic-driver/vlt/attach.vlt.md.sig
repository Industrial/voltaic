# voltaic 2 signature sidecar — generated, do not edit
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
