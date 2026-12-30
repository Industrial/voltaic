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
Pass.Arrays variant 1
Pass.Macros variant 1
Pass.Calls variant 1
Pass.Cursors variant 1
Pass.Dotted variant 1
Pass.Culled variant 1
hash vh1:0ded3bcab40953b4ab3bd080e02044c47d287a6e692a6f610c6bbcbdecae9091 Pass
hash vh1:75d6fc3ddbd58aedbd4c7b8c617f7b6d7d14f71771a27b2d454a9e8bd7a8c77a rewrite_program
hash vh1:2029dd326b5bf24a8b3bbd0caf24f0e2c673170a8d04b09286bf2ac286f21f86 rewrite_item
hash vh1:7f48ae5d90fca919cdcfac0d42a6c17e89bc007a144e944bd1012cd3e4f0d571 rewrite_fn
hash vh1:edfa5c0bd247e75b3adf4b4cc214ff98556c53354ded6404c584e3dbad72cafd rewrite_block
hash vh1:406669cce82be89387cddb4023e27f0c29db8ac25dba178786a47cc6a2cea9c1 rewrite_stmt
hash vh1:0356e55553673caefa9a5c27299d4d6e8ca32f64dcc66408fefb8e9760bd911a rewrite_guard
hash vh1:887c21425b20dbef18a5b4daceac49d36d20709897ca39445e3308762e7d7231 rewrite_condition
hash vh1:f7bb2ed4cb06daeb926e40a98f32786c033ae07b8eb8531782b2712c25638505 rewrite_arm
hash vh1:2cab18497099ac17696701ab56096184a5fb067bc21baad0e32d0d063800323b rewrite_field
hash vh1:63a5f521efa1926bf951dafb1895b73392e00b1fb9586e5657ab239ce2ce3cc4 rewrite_part
hash vh1:f1ef2a3d6a59f6a723859628df7d8480166f366e970e9ee8aa56a42a1896ef8a rewrite_qualifier
hash vh1:bab7c599cb5f22289c6a293de053204982f1f496e54946605eba70e9ce35eab3 rewrite_section
hash vh1:8b5c5301d4558ea90d877bf738aae67cde9a70422d8e10e65e2621d3724d1634 rewrite_expr
hash vh1:050544251ea7c2b04df4551972d3b4fdfa237f72b7656035dab13af3697e5d88 descend
hash vh1:d9a12496850dbee7f0c9e90e29b4b4210a905b6d377b3374043d3db0449e9064 apply_pass
hash vh1:0b61fdfb48aefa2f39b31045769a1ce1d39e5706f60da53d167950de0f0df3d3 blank_number
