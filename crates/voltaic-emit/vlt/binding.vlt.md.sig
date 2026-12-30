# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
BindMode.Await variant 0
BindMode.Question variant 0
BindingKind.Shared variant 0
BindingKind.Called variant 0
BindingKind.Lazy variant 0
instance Drop BindScope
instance Drop BindingScope
hash vh1:784ae455d2e0c56bfe131ffdd6bfb570f27628a0c6a66f029e237e5a4b6aa1e9 annotated_binding
hash vh1:d227707d694588479c08bf75c8de9c56dce1c789ad398da6febc49f1d17c5734 selects_a_container
hash vh1:c7311fec1d053fcea11446bcd44deb883a8d002666e1e35909e5ecaafa5fd3f6 collects_a_sequence
hash vh1:729005ecf5533093945540c0c05817b392471bb38b58d3a585160ec304c538d0 bind_block
hash vh1:ab9d9bf8a252e12d0331908dd71d718cb098fa298511aafddd7207b46ad832f5 do_block
hash vh1:cec127123a19d09daf81263a46106e5b920445b8797dec1aef738476fa5f865c statement_do
hash vh1:9df05b40605f6de1903090b27ec8f2d2ac9313c2434bedca17b4d1fc65a2e0da emit_statement_do
hash vh1:206e227c4a089ef3a1545303a157102569f7fd470ab235df9a420f9631f3b315 do_binds
hash vh1:e19308228bbf0b48105516936ca086468c85b30c55dc0d372d61d7dcf6607c6f breaks_with_value
hash vh1:4ae231a6e087af8301039eac6b4d21060354f351da1be8f1ff8a4b9eb227b42f break_valued
hash vh1:b1fc654524bbfc12ae13686228976cbc4c2437ebee5eff1abc4a41ef4c7073ec sequenced
hash vh1:b45a65e0fca2922a8e9d9954f6f48ea45f58be6dfff3a77888ae284c4cb52864 BindMode
hash vh1:88d4044a5ef31b8e9b4cd5147280383fbb551eecac69101a873355561a3d363a BindScope
hash vh1:6e46b3d7cb5f9990a70c46a03be60af2b13725f8afeeef1ce8baca29822a8baa BindScope::enter
hash vh1:a89c7e67b48b9e9836da7dff7d635211364d641ced47afe3f351647d303230a3 BindScope::mode
hash vh1:ea66cdebbc997b371b9ab85aa0ed28be7c29bf8a866d4bf9c3f3b6398f840ab2 BindingKind
hash vh1:0f51111b4cab513e7056298e8665fcdce556b5974ef2ea486322e76a6c0c3e75 BindingScope
hash vh1:0a17116555ac5cc729675119d33f35d50796ef6bbfb9bf2dd5b4ad84726d998f BindingScope::enter
hash vh1:ac8d40d729c4061457479df3fc201463f6a45ec67c0cb30087817b35b955398b BindingScope::kind_of
hash vh1:ddb5e8b3d217b5e492542f6d373600a988155f6c61c6421dac52209301c713d0 BindingScope::current
hash vh1:b9548055c7ec53644e950e7f5c53564cf264adf437da59091a7c7957676b49b7 BindingScope::declare_lazy
hash vh1:8a22219078e57556ef4fbc8895b481bfcd3cfd28d3a06dae68348989acd8b442 BindingScope::shadow
hash vh1:8fd866693249c0578b3f2e4aaf3ed580ef1d347c84fbc9cb7367022f0f9e0944 BindingTable
hash vh1:83853c0cd63df1f4e7efc299ae0e97721dfea7438681d122c3638974a27287e0 BindingTable::kind_of
hash vh1:f67809e2eed78d0e81e2299dd9336306f16b658c0e1bbc8364f22f9f631ad764 BindingTable::from_items
hash vh1:0b54b16858a195379bfbfb2b41a1bea880b376958bbcfc55761685983d56e74a classify
hash vh1:a758dd74db86232e948165fb6936c0800d0bfbb2eaaeac5e7e2c5da2677633ec is_upper_case
hash vh1:4673b58af3adf7c8ece7ae3ad16568a500ef479f931dd63caad42c381feaffb6 binding_text
hash vh1:df4b81f7b7510fb209af8113174351c81cc2d36796954999c5a9de30d3fb926f lazy_name
hash vh1:819f99ed7458607d15a4696fe7aa3dfcd62001e0d71194d62d9c0a8628784564 lazy_text
hash vh1:4a45c3be7d043aaadcde978579873bb97a178cefb5e7418fc3006f6aed8da5b5 member_word
hash vh1:a9436ae4d09a48a5d6bc7920c7330390778ca5fa445e776d84055fd32f3750a3 path_word
hash vh1:e9619d0e37379a9fe3bb645e6768805785594b21da2013254c9204cc84a85619 emit_bind
hash vh1:9502169e4e630c6d0f700c7c6820dcc75daf02c6a1a671282b80a0ce417ece62 emit_where_locals
hash vh1:4601bf77a6630435882b0c354e00ca7e0311133f460a6e11072eb95a91c5a076 one_tail_expression
hash vh1:87433524a99c05122cf50d476fd2cce3054d42f2b1afaea40cec88a5dbc11a91 where_order
hash vh1:c97b5db20dc7cbfb3ad553a00e4b4ddffc486b2826917c63396c35642f53e3e7 visit
