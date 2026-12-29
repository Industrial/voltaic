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
Pass.Culled variant 1
hash vh1:367455f2b2a253bbc6eb6c76b2ddbd336fe744a212601c3f7554d92baaa6c94b Pass
hash vh1:7b24bd0e32980f9b330214c40e71d02d87f82e8bd99a720804b470ce901a659f rewrite_program
hash vh1:256b11a44dd7962aac4387ac62ce8071e95e1aa08584aef956b7ad7dfe1e5bd6 rewrite_item
hash vh1:b98d8b8c856e01dccb9fca66bd09ef09d47c28008dd7ad53d1284237cd0c0050 rewrite_fn
hash vh1:f94644a70a6bcd6e61025e25369a0a71aa4ddf0ab3ee6698819af07feb2ecf31 rewrite_block
hash vh1:b5d310c4cf820c66bcc098b224dc0bdd87b8a327f8167037b26d4666ccf18b9f rewrite_stmt
hash vh1:73005e089dd4803a0f881ab0b767989c7841123d2fd873611f3974dd89695ec6 rewrite_guard
hash vh1:a3658262909d0d317e0cedf58f950fbffd0c294ebe70ed822699b385f8619135 rewrite_condition
hash vh1:0e750b35dd3e4c132fd957c5399175f8edd705ca6e7a67ed027bd4e9a1996c72 rewrite_arm
hash vh1:d8390c5181c1a95285fe7b04137bd1b4af6bb042c1d9cb92c22d24905a402ddc rewrite_field
hash vh1:2a30cc66503a7e197ec680442750e4605e7cd77e5fbbd5360513929ad7c1ea11 rewrite_part
hash vh1:82835e4087c16dfe9d835587b1eed4f4775a70688ee6459b3298900ab7785dbb rewrite_qualifier
hash vh1:10e4c50a5fb4ff6adee478d731bbc345ef2b674bfe0916e33805eaed81c68d6d rewrite_section
hash vh1:c483cadb74a37526e901a33fb372582de4ef315a7a1a9a776d1a2bf414b88142 rewrite_expr
hash vh1:d542a90642a37f8a2786400f02a4492432522f7272986398736ac0ee8f8bb741 descend
hash vh1:93ae48e1f6ed304eba9c20711dd3f43dabcdb001bde72caaf1afa6221c5eb5f6 apply_pass
hash vh1:0b61fdfb48aefa2f39b31045769a1ce1d39e5706f60da53d167950de0f0df3d3 blank_number
