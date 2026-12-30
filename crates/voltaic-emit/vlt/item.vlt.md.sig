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
hash vh1:c92c96df33b325883777ba5cbb7533431f59baad1327d4a212b23eee9b88994f emit_body
hash vh1:b7141747553150db7eff7c04f23d53a802e5fa65a9485fe8cbba4b1e659a3c39 emit_clauses
hash vh1:c60503c937e04435ddef3b30d249de473c305226a53be5057737c020ee0e4754 emit_const
hash vh1:2ff2f62d5d0e131712b5049d46591424dbe5999ec7ec920407f6d93e124cb9d0 emit_lazy_static
hash vh1:6a144408b9e9dcf19d1f2616123376037eab8d954da6edab107e43386771c91e emit_fn
hash vh1:4baca2bdf7bea5e0a4fd04100845ebbf44d117802b702d050ab439f4951da4eb emit_extern_block
hash vh1:6b2dcc4d0dbe507d7af16af34417874df1f5ef4fcf804d72f3d800506a348116 generics
hash vh1:a5f9492c80f36108fb2821e7d2b0748d386478694656cafefb25b161867ae4e9 blanket
hash vh1:72b5d01bbeab2600d4aab2f5453ffe7a122d107e8ee9bdf0a81b565966d38682 emit_import
hash vh1:0d331f5f03be54ea38916324469487d03e3291d06d1825266740f117ad10536f emit_inline_rust
hash vh1:88cb0a5c5c6d1bb9f37768acc9b8fe0f860a53d536473348e8017ad84b2cf8de is_shareable
hash vh1:2973ef05be20ef31b5bf9cb45b73dfcdcd08de569809f4fcf036803674d9fcfb Emit
hash vh1:1a3a63ff9614349f3396c2ef056ca714283c03f0c2fffe1d9740403899e0eb87 emit_item
hash vh1:4bffda6a6a8b444195098460195ec9cb44e79a0eae112306e74b79f6da831c42 emit_items
hash vh1:7993933583b104e028dfa8fd907130761d1dd38f612e3265c54f104dcd9c97a1 emit_module
hash vh1:fb66062385b4eab6f3c3d0d242d8ef504fa58cd9559a3ad2eeb6aca8153aca16 shared_const
hash vh1:192c1c934e4409b9e68d555340f135d511cc7d96862d52ead9a0da8f5692ed2c voltaic_arrow
hash vh1:a6502f8450057b6f79b998cca4039ddcc64bd3f8c05020e31e2c34d4e110f372 curried_arrow
hash vh1:33cdcf1a983e2e5bf0967982b490f8b4ac5d4f8332d75442eb17dc8fbfb62b72 async_param_type
hash vh1:5fbe9dbaa7afde374b7739946cede40938904649faa6e01c1bc958234a83dbea signature
hash vh1:775ced22e5705d65ce3006fde5dd58311a57713a02cf185124ddc06c365ff943 test_slug
hash vh1:db702114997609270228efa2ec11258451e027dd42d546630d9b3d75a1dfaafa emit_tests_module
hash vh1:77df0e92010f06f7a01ace666db8cc7d4c8ad3e40fc48a9aa30b15db3ab54174 emit_type_alias
