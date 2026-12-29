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
Pass.Macros variant 1
Pass.Calls variant 1
Pass.Cursors variant 1
Pass.Dotted variant 1
Pass.Culled variant 1
hash vh1:a7a2d81b2cc936d4d5a1917e3972473801e5f33f571413e83e18e194ca5aa55f Pass
hash vh1:9a6473159c7d85c9bd2ffced7252bd67b50e4680735035d74fcc0e247b91dc86 rewrite_program
hash vh1:12b2c764131f3c89f50915faae191954952dc9a151a286cbac31979cb3a72d6a rewrite_item
hash vh1:e54ffd2959aa7f14ef066747e0e1cda5390abe6d2f80a06b839e611f2683026d rewrite_fn
hash vh1:c13aeafd4330a7202c4d0c87cce88b2a13a24e21a6802cbc05e915b9d29b4f39 rewrite_block
hash vh1:37e12d1a5e48d7062fb9b205f9e1bb8251c374b171b968269bae029c10d189a4 rewrite_stmt
hash vh1:4abe8c5cb445bd55cc359980954bf7c68dead4fa4fce8b3f3ae14bad46416b6a rewrite_guard
hash vh1:3291a7a9ef3f537854e5e757a76fed1e5dcb0c6c8f8d998567fa164b3f30bddf rewrite_condition
hash vh1:af991874f09187e0ac3ad5d86867ad3be654db0b99cd65318972c368ff4a07fc rewrite_arm
hash vh1:178079bedade41ffcf27a8ca2330939801c6e00774a3506c2dd0658308f13c05 rewrite_field
hash vh1:af345d30dc33376004e197a989fcc17fe90de13a90dcb1c6a92337a13bd69e40 rewrite_part
hash vh1:569d5d577524c140984b0b4301ae00ef7e975c46c9697773d296365492fb226d rewrite_qualifier
hash vh1:e15c7ad5b7ffc3dcb851d60aa1054e15d1a8fb7b23be8f34f4872f66b13a7761 rewrite_section
hash vh1:3cf4952391c8bfbe152a34a5dfe1e76faa4d2ee942215777dcee15cd89cc0a9e rewrite_expr
hash vh1:4151c18a61ed9f6b3e4bfe08e38f90eea4ce4ce67baa108b0c2b02f5df0f0e38 descend
hash vh1:8e6be449570465c2a13ac1ca1898136dc1e2532f44e6e5cfb98dba38d85c8a14 apply_pass
hash vh1:0b61fdfb48aefa2f39b31045769a1ce1d39e5706f60da53d167950de0f0df3d3 blank_number
