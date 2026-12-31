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
blanket : &TypeApp -> &[Constraint] -> bool @ target shared, constraints shared
emit_import : &mut Sink<'_> -> &ImportDecl -> usize -> () @ out shared, i shared, indent shared
emit_inline_rust : &mut Sink<'_> -> &InlineRust -> usize -> () @ out shared, r shared, indent shared
is_shareable : &Expr -> bool ! diverge @ __vlt_a0 shared
emit : ?413 -> &mut Sink<'_> -> usize -> () ! mut at + mut index + mut name + mut written + diverge @ it shared, __vlt_a1 shared, __vlt_a2 shared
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
hash vh1:9605c5fce89fa1b8b954856d5c16de619049d77133bb37d4d27178ecd9f76f31 without_unit_tail
hash vh1:f28ce557d9f41440bdbe98ac8190bbd55e72d49d69c7e4b22cc7a34091860824 emit_body
hash vh1:689aadad577e99221dd3e4ade8202a0c4189001cebbe377b79b956c40b113465 emit_clauses
hash vh1:31cae6c8b6e53df5df4b6a58acf520447d40a7febe4af2fc2f7fff8e1e4a6ee8 emit_const
hash vh1:73a0322aa694312a9c4562e7c73026a972acd9daed221344c8b283c1aa74fc46 emit_lazy_static
hash vh1:993f1e43e4f5d7fb0bbdc97defc42fc2e51cee1d0f84bc77c4a261db5c77f40b emit_fn
hash vh1:a4f0870c98d55df3c1bb2b23d8b28f24d39f2963d5c0e33e9782a793cdbefd4d emit_extern_block
hash vh1:e9c43324097f96502a63267b61d752c709b4812c204dd2199e641e3150b3f9d4 generics
hash vh1:a5f9492c80f36108fb2821e7d2b0748d386478694656cafefb25b161867ae4e9 blanket
hash vh1:9b5667a106c7f91726ab114373f7ae7d2dce56a1ceaca44b8251670be198fa16 emit_import
hash vh1:a15e6652615ad10eb2d35d57f8b3f64d68388eef2e131f8abcccc2764403d851 emit_inline_rust
hash vh1:88cb0a5c5c6d1bb9f37768acc9b8fe0f860a53d536473348e8017ad84b2cf8de is_shareable
hash vh1:2973ef05be20ef31b5bf9cb45b73dfcdcd08de569809f4fcf036803674d9fcfb Emit
hash vh1:174e1b39065a85e44e0169e38e5284b300d296c8d1b6a5f13f2b71d31236e5b9 emit_item
hash vh1:2d48ae730d2d01ce773e6040b8d7dbd0b9a2725d1baf0050124adb822d491f3e emit_items
hash vh1:2eb3bf2a7c067f7773363528e60c903896077ab7f8b81ca994459255e576329d emit_module
hash vh1:fb66062385b4eab6f3c3d0d242d8ef504fa58cd9559a3ad2eeb6aca8153aca16 shared_const
hash vh1:192c1c934e4409b9e68d555340f135d511cc7d96862d52ead9a0da8f5692ed2c voltaic_arrow
hash vh1:a6502f8450057b6f79b998cca4039ddcc64bd3f8c05020e31e2c34d4e110f372 curried_arrow
hash vh1:33cdcf1a983e2e5bf0967982b490f8b4ac5d4f8332d75442eb17dc8fbfb62b72 async_param_type
hash vh1:0f5b3e18701ca7a6af03525e26fc2a2e34cfe090d01e845f018be7ca8fe2f7a0 signature
hash vh1:de57ef5d499bf98bad058b6193ca21752d50ef59f3cd40ea2fd53847bc441a47 test_slug
hash vh1:db7d5db5656a40731f0293d982359e27f865b47db9266254ba3d2d9221c96c46 emit_tests_module
hash vh1:849e40d566d7d23cae76f0d477a060ee64022c258acdb7df6b34632e66328717 emit_type_alias
