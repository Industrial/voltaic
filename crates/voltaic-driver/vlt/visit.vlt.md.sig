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
hash vh1:19fe7379e40a4af69a91e579106a3226e734ecc009e298e90676f0ab68578799 rewrite_program
hash vh1:b7716f8495f864843133b337b71a5685fadca5d7b476ab9c55f2df5c88d07924 rewrite_item
hash vh1:02a14f4f64485ae0ffc9cf1c5b3c3af9c35fef985b0117a12c78f7ea66a24b77 rewrite_fn
hash vh1:e0860179415331828198587e9e19f2108a68416eeaa8bb78807104e4c434062c rewrite_block
hash vh1:1043bb0e69f72f5e14325222c09b4db44601e904e40aa0e6f36166e93939427a rewrite_stmt
hash vh1:dd8e1d9fe35565f22832b852b3156a5a85d6f5e996c97d5b68c4ade419138624 rewrite_guard
hash vh1:821d57fe277cca1de4cf74a6dc5323fb34ee6826b51516f3368fbe3eb92d3a7f rewrite_condition
hash vh1:e0892abc913fcce1a5708ece161b54c271f3dba5efa9db786e40ed932e5d5230 rewrite_arm
hash vh1:810b8fb4bc196317bce4cc63a5804cbe408180e4977f62d5f7255449a0c842e1 rewrite_field
hash vh1:74cb3913db611d7ead9111d1db65d899379c74c96d6af8222e55ba2e97884343 rewrite_part
hash vh1:4b2fe1a51c44a8d33b8d962e9738947a4975356e451b43a3c9e16af3cc225e56 rewrite_qualifier
hash vh1:888b12c03b5f0cc4dc6717c02a32fcccdb8b8cd2577152ab05865bd97bd85d3f rewrite_section
hash vh1:0ff1ff3f47bb57d42dcf811c743dfa29973de0f7bd8c5a0d8e652951e1db7b75 rewrite_expr
hash vh1:b419145f10bbcdabcf58e9497ded6569c6fc69f253217461c8ae6bec4e1bd4bb descend
hash vh1:8e6be449570465c2a13ac1ca1898136dc1e2532f44e6e5cfb98dba38d85c8a14 apply_pass
hash vh1:0b61fdfb48aefa2f39b31045769a1ce1d39e5706f60da53d167950de0f0df3d3 blank_number
