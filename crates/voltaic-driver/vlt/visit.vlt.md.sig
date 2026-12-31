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
hash vh1:01467634f2057f9a75401fcdb716df913ab6501a2f3d3dafe551b62905113413 Pass
hash vh1:de87c0b018c8375cf75897ee70e4bc8f98867dbb39165659f5058d20a3a19529 rewrite_program
hash vh1:21fbb8cda752d0349bb93563abc475c0eb8df2075ebdad23e97b4488f6c5062e rewrite_item
hash vh1:bb0834d3c19d92c146b5fc6703026dae98e1181829e1ed73857412938c66292c rewrite_fn
hash vh1:6f318482c663f902b7285f28d923dcb918d3b64578ea938c68c2bf2881b6f5ab rewrite_block
hash vh1:ba7d328dd30ab09789eb152a7e7b90dafee64fff79b9cc7eaa08076946f6fa9a rewrite_stmt
hash vh1:f0e0338a6d9f0e53596c619fbebcbfda5c0bc624284de218ae52196125b34e54 rewrite_guard
hash vh1:fbe951bcfbf631f436f684b7f6615469eaadee24117c7520fbddf7fe8e98c3df rewrite_condition
hash vh1:f319e202aec2baee7834ec6cdb9c89ba6260e6c7b0c947ebf5491445966932b7 rewrite_arm
hash vh1:27d2a559a9bc642b27cab2e0ccdc44985e67028d50034bd942d883a402cf3d7c rewrite_field
hash vh1:b8408fd909299ee227d0dd5b127cac085025141a4bace82593457cc1347dd23e rewrite_part
hash vh1:6fd8535693baba89b6000e234728ccc3aaec78e08095170b36f21c046e68f31a rewrite_qualifier
hash vh1:1a4cad56774bf741e26e1a607456162c607fdb8a4ac7a7367133cc12b692614f rewrite_section
hash vh1:be2f9eca09ecfd0c6cbf1f5fe8a69e62000f4dc0a7339c9b82834685636f22d4 rewrite_expr
hash vh1:a85125956c1dfc30fc77416a5e23f9b0a0cfec2988cf1deefbb82cc839fac617 descend
hash vh1:b712a682642efee5e68616d21dc2529b3d3dab12e18348bbc8a2cb7e0538c2cd apply_pass
hash vh1:0b61fdfb48aefa2f39b31045769a1ce1d39e5706f60da53d167950de0f0df3d3 blank_number
