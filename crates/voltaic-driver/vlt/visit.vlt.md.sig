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
Pass.Dotted variant 1
hash vh1:03c13ceb46c54e50ecd366e5c6e80e2e5d8e8eee353b0d954221c193356f04ea Pass
hash vh1:361888cc32d1202a0683b355598a527222914715f23c70d4cf7ec273326f790e rewrite_program
hash vh1:c210cc559de86bc76cf93b2cf9ba938db2c24e4a78e101d5088bcad39066be63 rewrite_item
hash vh1:2ba3a51da8b36e2202ca1be26e8a10d51e14335f50aac0f7418d9913e86b2f83 rewrite_fn
hash vh1:f7d4072529c6f352036fc8e2a41085ce4443feaf9888fad0010f74b5b098777d rewrite_block
hash vh1:59f437024e509e545354f2343bd6aa08e347f571b937c666246c0d8b06f7dd2d rewrite_stmt
hash vh1:d7ad48fa2eef4f2a0260d6734b47b75452f9117e77f290034d00b78945b4ddf2 rewrite_guard
hash vh1:ef885c74391e5d70885cb420a036c8c180a2a63081896e7a681c799c6acecc54 rewrite_condition
hash vh1:ec6e60f47da4bad59af3a7553b83ca755a84bbf0237b9a2125745cc93709261e rewrite_arm
hash vh1:a9eedb53af8ffed09137f0b947d368bfca88702d486841a5fa05fce916f43476 rewrite_field
hash vh1:3829953376fd41b2bb63f456259a2398aaeb58a6628fd0d4bb5dace2eba69a0f rewrite_part
hash vh1:ad933257aad77da6246a7a2ce84790f9d894a914ede0eed937a12098f3db4cec rewrite_qualifier
hash vh1:9d635e5596e9166a6301f55a1c0f9e6a7d93e3105f9f00e47b7dd7d26a4db814 rewrite_section
hash vh1:71315bfc4af810c1678f5e0dc23734bbb77e26f84da88cb2fc2290f6deb9a10f rewrite_expr
hash vh1:c1ccced18e72e9c56f95e0a5cb1187a7c0e5d6401304089d32a636f6f894d722 descend
hash vh1:9c03432600ce6396261f53c19bb43167253a5de920dc5f58edef04f3a4f5a4a9 apply_pass
hash vh1:0b61fdfb48aefa2f39b31045769a1ce1d39e5706f60da53d167950de0f0df3d3 blank_number
