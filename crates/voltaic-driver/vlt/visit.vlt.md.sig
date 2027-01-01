# voltaic interface 1.0 — generated, do not edit
edition 4.0
rewrite_program : &mut Program -> Pass -> () ! mut ? + mut at + diverge @ program shared, step shared
rewrite_item : &mut Item -> Pass -> () ! mut ? + mut at + diverge @ item shared, step shared
rewrite_fn : &mut FnDecl -> Pass -> () ! mut ? + mut at + diverge @ f shared, step shared
rewrite_block : &mut Block -> Pass -> () ! mut ? + mut at + diverge @ block shared, step shared
rewrite_stmt : &mut Stmt -> Pass -> () ! mut ? + mut at + diverge @ stmt shared, step shared
rewrite_guard : &mut Guard -> Pass -> () ! mut ? + mut at + diverge @ row shared, step shared
rewrite_condition : &mut Condition -> Pass -> () ! mut ? + mut at + diverge @ cond shared, step shared
rewrite_arm : &mut CaseArm -> Pass -> () ! mut ? + mut at + diverge @ arm shared, step shared
rewrite_field : &mut FieldInit -> Pass -> () ! mut ? + mut at + diverge @ field shared, step shared
rewrite_part : &mut StrInterpPart -> Pass -> () ! mut ? + mut at + diverge @ part shared, step shared
rewrite_qualifier : &mut Qualifier -> Pass -> () ! mut ? + mut at + diverge @ q shared, step shared
rewrite_section : &mut Section -> Pass -> () ! mut ? + mut at + diverge @ s shared, step shared
rewrite_expr : &mut Expr -> Pass -> () ! mut ? + mut at + diverge @ e shared, step shared
descend : &mut Expr -> Pass -> () ! mut ? + mut at + diverge @ e shared, step shared
apply_pass : &mut Expr -> Pass -> () ! mut ? @ e shared, pass shared
blank_number : &mut Expr -> () ! mut ? @ e shared
Pass.0 field
Pass.BlankNumbers variant 0
Pass.Specialise variant 1
Pass.Substitute variant 1
Pass.Binders variant 1
Pass.MemberNames variant 1
Pass.Verifiable variant 1
Pass.Thread variant 1
Pass.Receiver variant 1
Pass.Uses variant 1
Pass.Mentions variant 1
Pass.Constructions variant 1
Pass.Arrows variant 1
Pass.Discharge variant 1
Pass.Propagate variant 1
Pass.Tally variant 1
Pass.Borrow variant 1
Pass.Derefs variant 1
Pass.Fold variant 1
Pass.Nullary variant 1
Pass.Unread variant 1
Pass.Broadcast variant 1
Pass.Record variant 1
Pass.Rename variant 1
Pass.Colour variant 1
Pass.Effect variant 1
Pass.Parallel variant 1
Pass.Ranged variant 1
Pass.ConstLower variant 1
Pass.ConstCheck variant 1
Pass.Exits variant 1
Pass.Joins variant 1
Pass.Resume variant 1
Pass.Resumed variant 1
Pass.Wrapped variant 1
Pass.LocalReceivers variant 0
Pass.Locals variant 1
Pass.Lets variant 1
Pass.Macros variant 1
Pass.Calls variant 1
Pass.Cursors variant 1
Pass.Dotted variant 1
Pass.Culled variant 1
Pass.Retired variant 1
Pass.Opaque variant 1
hash vh1:a1a34cc888c3c019bbb14bf749071b6b5fac641f49cfd4e1aedc9e11ec8d04b6 Pass
hash vh1:86b971c44544c9470a19599cade0fcee3f11b896a4c8f4b0fac2882c3ef4de87 rewrite_program
hash vh1:c0ac85361a88d49a27c1d4549b248009667e41d58a43212dc0f649c51feb46f6 rewrite_item
hash vh1:775c0780b6a1993fcd75da9c514aa26c70f444b85f48f9c52a6613a849505a66 rewrite_fn
hash vh1:f6b1dfd9e0e53a2297866f7e04103a3b7c55608d41b87f35b568e266cb8f5d5e rewrite_block
hash vh1:d87fa6920d4744fc34902e82170b8dc5312f8be75059a8b0fbc5a2369a882dc9 rewrite_stmt
hash vh1:eed0743774bdbf6f529f596e8c1e9702b26ee3551677498a6edcecbe3a11c92b rewrite_guard
hash vh1:5dedbccdef8018db1fd8046ee78211f6ef48c971f0aab52248f593d2762e0334 rewrite_condition
hash vh1:b5d174e847474924bc956510e7e70df1c2f6a5c235a09eaa1eab09d579b578e5 rewrite_arm
hash vh1:36cbcf4ac71e99a7587c3d6271a26696529dff79e54414357c5cb6c8b554d034 rewrite_field
hash vh1:acd4c88c78a74ec5f244334024f293f4d8044b7ada8b91388ad8524daae3873d rewrite_part
hash vh1:c2470fdb44c751225440a841f6ff943a6940ce34a433a79e1e5b323dc7064cdc rewrite_qualifier
hash vh1:44da03ce9a8b85fc98a6b89726003ad86068fc5d034d713e8340691034796271 rewrite_section
hash vh1:5337f52e3762e010295c62c008264c88e6aee79465c96e1dccca14df3d472e87 rewrite_expr
hash vh1:955940bdc60afeb3254188549e57bba3f616499bf748a5c74213d295baa4e203 descend
hash vh1:95ec07b7a2bdb901be35ae582175e9a64a02cf122dedd55b33e91349bde22fd8 apply_pass
hash vh1:0b61fdfb48aefa2f39b31045769a1ce1d39e5706f60da53d167950de0f0df3d3 blank_number
