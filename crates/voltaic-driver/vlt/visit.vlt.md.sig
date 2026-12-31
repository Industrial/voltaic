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
Pass.Retired variant 1
Pass.Opaque variant 1
hash vh1:32a25ec6e7a920a1d0c59be48766e205734602f9687eb1580c3d59dab3ff638f Pass
hash vh1:1c8d3094a4b90776527f6d5ece9b31cf64e62a608be9598ae556b4f0e89796c8 rewrite_program
hash vh1:950b47da8ba240da7b28bda89117e01836294dec6187690921e16c5c7f3aac0b rewrite_item
hash vh1:5aebdbebbcb91eb632108e0d05825a4dff12a3031594b44cfc9dbd5fae8d315b rewrite_fn
hash vh1:170d74c72745832932540a0a20dab2f3d85eea4ceab6b89e5621ad4f3abbb582 rewrite_block
hash vh1:f92dcf67c5ae6cffb55244ba02f55fcb046b093a6efb409255d222f9145cb3b2 rewrite_stmt
hash vh1:e28c8bcf5b5f68299b9e291fa9583528257cc92b7bac09f15def4beb9dee7e12 rewrite_guard
hash vh1:56e40eb49d0932968c13f85511634e2361c311526bfc12bc315efa5c2007a173 rewrite_condition
hash vh1:0f8065c77c1492101e5538531179e9d933f403ded997e14c9309294faf762a4f rewrite_arm
hash vh1:1ded395b46a2fa94df1ebdbe53e09caec4d34db2b3b8a942e13e66758087c09d rewrite_field
hash vh1:af7fffd2123f926efe777e5f435f6350f95c03172f3509585d4489a5570b80b9 rewrite_part
hash vh1:306bf8f60faae09f063bd5243cbed445c0ada0d6de22c094863283b29a0aa040 rewrite_qualifier
hash vh1:e1540719b37cad08a4b1fb90ee2da30493f9e4ceda8fbc7dea92efb120b1fe4e rewrite_section
hash vh1:33a0f367e52776e2e8e194dc019caf88ec1b6496cf72c46cde53651947190b1b rewrite_expr
hash vh1:4285566dd9d8f5f2956424aa4a7c9a3d32e9081e90fa9557bc10893e465d1e9e descend
hash vh1:24e0fdcb7adf48426ca24f5633621c9638ab7f158bdaf1f2cb07946e87d3a70c apply_pass
hash vh1:0b61fdfb48aefa2f39b31045769a1ce1d39e5706f60da53d167950de0f0df3d3 blank_number
