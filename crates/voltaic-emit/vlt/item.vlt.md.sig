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
hash vh1:21a9e53b9865a7081d2e93ad1c9d349970e6015f5030188f8e38a902ddaebbe8 emit_body
hash vh1:f8aefe7fd5206ae888ed69bc35ce5dc513830b2fe699671014cc2e88de3a31c9 emit_clauses
hash vh1:29732d8c28b45f13f49139e0d2f7890d5f7afbabab409f76cf560b06259ac7c0 emit_const
hash vh1:a5a9457aea3efa288b3c6a166d3792c6bba2299583830b49ffd5a9551369fda8 emit_lazy_static
hash vh1:edc758f6a2972671b92e9ce8c805dcef8acfb736339a829f601c7eebb0ac4e1a emit_fn
hash vh1:9461f0adf01ede2f103dd19e429bd8f3a4a0cb8ffe0192149be69abe5a60f2c0 emit_extern_block
hash vh1:e3d5d46751264201887d064faf47e6cbc05cb4b8e91b22a3b092db7b66fc72df generics
hash vh1:61bbe2e0e45896a1c42f90ef49c456ee63c8f006ee85ec8c6a053dfc0a0cb559 emit_import
hash vh1:3985ffc39c0340ae72b0ff2de53bbc4c3ad1fcaf4f6b70378cfa6dfede36dcff emit_inline_rust
hash vh1:88cb0a5c5c6d1bb9f37768acc9b8fe0f860a53d536473348e8017ad84b2cf8de is_shareable
hash vh1:2973ef05be20ef31b5bf9cb45b73dfcdcd08de569809f4fcf036803674d9fcfb Emit
hash vh1:58642faab9c0ecf9dd6718395834172b38bd0bd8f16a54e261f633387b7c1f32 emit_item
hash vh1:9874de86f8f75d7e96e3949bffb1e84220c1309dd60afd5894196cb9edc9c00f emit_items
hash vh1:e405c415dfb24f917927779471f620b42644e4a5fd28aeb8be7ff412a92b0abd emit_module
hash vh1:a43710c025ee205ae0e3f58f076d86f0487de795fcc468b155b0e2320db8945c shared_const
hash vh1:3c0d4fe0fb50c96d1fe88dc3939b39dd7bdd48dc65c614ac037be725ae07a1f9 voltaic_arrow
hash vh1:b6ef16c65a35cc1d35b87b7df9b384d2ed8bc0475285ce16b8a911aee0801448 curried_arrow
hash vh1:4575d4c0f3d90db9b88b5bb4a52925b0f214e29b74d8642fb392167ed89bc107 async_param_type
hash vh1:17bf4603e04c40fc9de2ec9246c6f1170f735b8f3bd654e739266fa9302b7a44 signature
hash vh1:ad0e0d93048ac31666811c0ee95682fe17ba79e75b45ec95a6acca06cc6617ff test_slug
hash vh1:c270b4b5297f96dff7558e14bb888788d95ce6c6ad8767623350a658d502850f emit_tests_module
hash vh1:b554ac47b358a340f2eb6660280716ecb691588c2735a47c37b9c56d62edcacd emit_type_alias
