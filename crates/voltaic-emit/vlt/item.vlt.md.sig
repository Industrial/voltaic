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
hash vh1:e14bfb6c1315aa7364d1c2c7f361beaad62ba717dbdba6cce078ee5a134e9813 emit_body
hash vh1:541327e4f75b5055fc2b01dbb09160a615c3ad568f58ec6094baa47710f3f189 emit_clauses
hash vh1:82537624499c617706eef525b4b7015321445ae90632698afdbc6ea89ab39d56 emit_const
hash vh1:d8c22547e842883a389e2358910aa08f76bb49a016400be6d75721b8c20b4403 emit_lazy_static
hash vh1:d6ea4e704365fcbfcd301bd82615c8ea6aee4f84dfc05fa871f7ed6fb41c6df1 emit_fn
hash vh1:a4f0870c98d55df3c1bb2b23d8b28f24d39f2963d5c0e33e9782a793cdbefd4d emit_extern_block
hash vh1:e9c43324097f96502a63267b61d752c709b4812c204dd2199e641e3150b3f9d4 generics
hash vh1:a5f9492c80f36108fb2821e7d2b0748d386478694656cafefb25b161867ae4e9 blanket
hash vh1:9b5667a106c7f91726ab114373f7ae7d2dce56a1ceaca44b8251670be198fa16 emit_import
hash vh1:a15e6652615ad10eb2d35d57f8b3f64d68388eef2e131f8abcccc2764403d851 emit_inline_rust
hash vh1:88cb0a5c5c6d1bb9f37768acc9b8fe0f860a53d536473348e8017ad84b2cf8de is_shareable
hash vh1:2973ef05be20ef31b5bf9cb45b73dfcdcd08de569809f4fcf036803674d9fcfb Emit
hash vh1:111bf8b125ea2e1a16f9c84dd012b1e367323b8c8834777c88a67709c0af9ed5 emit_item
hash vh1:38487098b7fa9e80c7f0178a3d43bf114d5861b412c06713c130a5e02815c9f2 emit_items
hash vh1:0a541d5b33517bafaeba37b1ed7643de24949aca0d599a60ca57fc8bc1806bf0 emit_module
hash vh1:fb66062385b4eab6f3c3d0d242d8ef504fa58cd9559a3ad2eeb6aca8153aca16 shared_const
hash vh1:192c1c934e4409b9e68d555340f135d511cc7d96862d52ead9a0da8f5692ed2c voltaic_arrow
hash vh1:a6502f8450057b6f79b998cca4039ddcc64bd3f8c05020e31e2c34d4e110f372 curried_arrow
hash vh1:33cdcf1a983e2e5bf0967982b490f8b4ac5d4f8332d75442eb17dc8fbfb62b72 async_param_type
hash vh1:0f5b3e18701ca7a6af03525e26fc2a2e34cfe090d01e845f018be7ca8fe2f7a0 signature
hash vh1:3c2e419b4b66447b4a5a11e11871a39c26e448593c58f98740a1a315d7411905 test_slug
hash vh1:f65d34a8cb91ea3c5056fd41c0633f47bfe4226044dd998f254232da0d00478e emit_tests_module
hash vh1:28b38075465f64a80b5c391c0b7a92e71254a0f8dbf8b736535e006cc9a050b8 emit_type_alias
