# voltaic interface 1.0 — generated, do not edit
edition 4.0
without_unit_tail : &[Stmt] -> bool -> &[Stmt] @ stmts owned, tail shared
emit_body : &mut Sink<'_> -> &ClauseBody -> usize -> bool -> bool -> () @ out shared, body shared, indent shared, tail shared, joinable shared
names_word : &str -> &str -> bool @ text shared, word shared
emit_refinement_uses : &mut Sink<'_> -> &FnDecl -> usize -> usize -> () ! mut at @ out shared, f shared, from shared, indent shared
emit_clauses : &mut Sink<'_> -> &FnDecl -> usize -> () ! mut at @ out shared, f shared, base shared
emit_const : &mut Sink<'_> -> &ConstDecl -> usize -> () @ out shared, c shared, indent shared
emit_lazy_static : &mut Sink<'_> -> &FnDecl -> usize -> () @ out shared, f shared, indent shared
emit_fn : &mut Sink<'_> -> &FnDecl -> usize -> () ! mut at @ out shared, f shared, indent shared
emit_extern_block : &mut Sink<'_> -> &ExternBlock -> usize -> () @ out shared, e shared, indent shared
generics : &TypeApp -> &[Constraint] -> String @ target shared, constraints shared
emit_import : &mut Sink<'_> -> &ImportDecl -> usize -> () @ out shared, i shared, indent shared
emit_inline_rust : &mut Sink<'_> -> &InlineRust -> usize -> () @ out shared, r shared, indent shared
is_shareable : &Expr -> bool ! diverge @ __vlt_a0 shared
emit : ?399 -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, __vlt_a1 shared, __vlt_a2 shared
emit_item : &mut Sink<'_> -> &Item -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ out shared, item shared, indent shared
emit : Item -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : FnDecl -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : DataDecl -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : TypeAlias -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : ClassDecl -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : ClassMember -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : InstanceDecl -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : ErrorsDecl -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : ImportDecl -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : ModuleDecl -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : ConstDecl -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : InlineRust -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit : ExternBlock -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, out shared, indent shared
emit_items : &mut Sink<'_> -> &[Item] -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ out shared, items shared, indent shared
emit_module : &mut Sink<'_> -> &ModuleDecl -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ out shared, m shared, indent shared
shared_const : &FnDecl -> Option<ConstDecl> ! none @ decl shared
arrow_at : &str -> Option<usize> ! none + mut depth + mut index + diverge @ text shared
voltaic_arrow : &str -> bool ! mut depth + mut index + diverge @ text shared
curried_arrow : &str -> bool ! mut depth + mut index + diverge @ text shared
param_type : &str -> String ! mut depth + mut index + diverge @ text owned
async_param_type : &str -> String ! mut depth + mut index + diverge @ text owned
arrow_param : &str -> &str -> String ! mut depth + mut index + diverge @ text shared, family shared
signature : &Signature -> usize -> String @ sig shared, indent shared
test_slug : &str -> String @ description shared
emit_tests_module : &mut Sink<'_> -> &[&TestDecl] -> usize -> () ! mut index + mut name + diverge @ out shared, tests shared, indent shared
synonym_body : &str -> &[&str] -> String @ text shared, params shared
emit_type_alias : &mut Sink<'_> -> &TypeAlias -> usize -> () @ out shared, a shared, indent shared
Item.emit method
FnDecl.emit method
DataDecl.emit method
TypeAlias.emit method
ClassDecl.emit method
ClassMember.emit method
InstanceDecl.emit method
ErrorsDecl.emit method
ImportDecl.emit method
ModuleDecl.emit method
ConstDecl.emit method
InlineRust.emit method
ExternBlock.emit method
instance Emit Item
instance Emit FnDecl
instance Emit DataDecl
instance Emit TypeAlias
instance Emit ClassDecl
instance Emit ClassMember
instance Emit InstanceDecl
instance Emit ErrorsDecl
instance Emit ImportDecl
instance Emit ModuleDecl
instance Emit ConstDecl
instance Emit InlineRust
instance Emit ExternBlock
Emit.emit requires &self -> &mut Sink<'_> -> usize -> ()
hash vh1:4a0ee8f16e48311e6e4948a317c8cfc71e4addc8a3927dc013c6d0d63db59013 without_unit_tail
hash vh1:51217b9bb0995e634ef2ed9d0aed67ad405e822b7dcebb7b72390a4e9a75c0d5 emit_body
hash vh1:85357a7d3e6729f06623345439c76772b8cbed7311420634a6957f15b7959f3e emit_clauses
hash vh1:65646791125fc0e979fccda59df11c7bb41360eb4e5effffa691048f82572a30 emit_const
hash vh1:a09c540f4ccf70ee42469f2d8d0b8d6a65789dfab8a45e39d38a162961499d65 emit_lazy_static
hash vh1:b77e7bac6e41bc1d82f4c48aabbcf3a80e452e7e791e875f7d19b1c8576cdd92 emit_fn
hash vh1:dc123fd112a03554483574508fc5fd7548b488726e5a46a60146335ac69aa256 emit_extern_block
hash vh1:e3d5d46751264201887d064faf47e6cbc05cb4b8e91b22a3b092db7b66fc72df generics
hash vh1:1f34391cfb064c128fb3598fc4976f3c85788244b130aa831df260e1028e2e69 emit_import
hash vh1:9da475586ed4c648845c04b0152d132705643254e3da8b77ecb46a76f2d3b1c3 emit_inline_rust
hash vh1:88cb0a5c5c6d1bb9f37768acc9b8fe0f860a53d536473348e8017ad84b2cf8de is_shareable
hash vh1:2973ef05be20ef31b5bf9cb45b73dfcdcd08de569809f4fcf036803674d9fcfb Emit
hash vh1:59390be3d465f20959d3f3718714438ad5cfb4c5dca3c5e8e64fcb2f3896861a emit_item
hash vh1:595513d4c6529397f024d0a3337bd9a924844192c3644ce4a8d678e04a866d05 emit_items
hash vh1:5b88358a1fc2eb55d7a25dc21a066ae72f927f219d2e7ba6fdc7adc99aab8740 emit_module
hash vh1:a43710c025ee205ae0e3f58f076d86f0487de795fcc468b155b0e2320db8945c shared_const
hash vh1:3c0d4fe0fb50c96d1fe88dc3939b39dd7bdd48dc65c614ac037be725ae07a1f9 voltaic_arrow
hash vh1:b6ef16c65a35cc1d35b87b7df9b384d2ed8bc0475285ce16b8a911aee0801448 curried_arrow
hash vh1:4575d4c0f3d90db9b88b5bb4a52925b0f214e29b74d8642fb392167ed89bc107 async_param_type
hash vh1:17bf4603e04c40fc9de2ec9246c6f1170f735b8f3bd654e739266fa9302b7a44 signature
hash vh1:ad0e0d93048ac31666811c0ee95682fe17ba79e75b45ec95a6acca06cc6617ff test_slug
hash vh1:8f1c69be7ab06279deef1c0197bc4f0cf3aced1cc4c944ccb76d9fe2b9d3d4a6 emit_tests_module
hash vh1:d6cbcc05d477a4fc7a65912a007bb965916dda3e447bc32dd7aa30cb8cfad8b1 emit_type_alias
