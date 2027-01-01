# voltaic interface 1.0 — generated, do not edit
edition 4.0
span : Expr -> Span @ it shared
is_statement_form : Expr -> bool @ it shared
is_control_flow : Expr -> bool @ it shared
comparison_chain : Expr -> Option<(&Expr, Vec<(BinaryOp, &Expr)>)> ! none @ it shared
statement_blocks : Expr -> Vec<&crate::Block> @ it shared
rust_text : BinaryOp -> Option<&str> ! none @ it owned
voltaic_text : BinaryOp -> &str @ it owned
power : BinaryOp -> u8 @ it owned
broadcast_of : BinaryOp -> Option<BinaryOp> ! none @ it owned
is_broadcast : BinaryOp -> bool @ it owned
is_range : BinaryOp -> bool @ it owned
compare_method : BinaryOp -> Option<&str> ! none @ it owned
flipped : BinaryOp -> Option<BinaryOp> ! none @ it owned
ascends : BinaryOp -> Option<bool> ! none @ it owned
rust_text : UnaryOp -> &str @ it owned
Expr.callee field
Expr.args field
Expr.is_dollar field
Expr.span field
Expr.recv field
Expr.name field
Expr.index field
Expr.op field
Expr.lhs field
Expr.rhs field
Expr.spelling field
Expr.fixity field
Expr.precedence field
Expr.target field
Expr.selector field
Expr.function field
Expr.place field
Expr.operand field
Expr.inner field
Expr.text field
Expr.params field
Expr.body field
Expr.is_move field
Expr.method field
Expr.form field
Expr.ty field
Expr.mode field
Expr.pattern field
Expr.value field
Expr.parts field
Expr.items field
Expr.count field
Expr.fields field
Expr.tail field
Expr.head field
Expr.base field
Expr.element field
Expr.qualifiers field
Expr.container field
Expr.parallel field
Expr.condition field
Expr.then_block field
Expr.r#otherwise field
Expr.label field
Expr.section field
Expr.scrutinee field
Expr.arms field
Expr.rows field
Expr.unit field
Expr.0 field
Expr.item field
Expr.binder field
Expr.source field
Expr.cursor field
Expr.into_iter field
Expr.code field
Expr.open field
Expr.indented field
Expr.body_span field
Expr.span method
Expr.is_statement_form method
Expr.is_control_flow method
Expr.comparison_chain method
Expr.statement_blocks method
BitValue.value field
BitValue.width field
BitValue.order field
BitValue.span field
BinaryOp.rust_text method
BinaryOp.voltaic_text method
BinaryOp.power method
BinaryOp.broadcast_of method
BinaryOp.is_broadcast method
BinaryOp.is_range method
BinaryOp.compare_method method
BinaryOp.flipped method
BinaryOp.ascends method
CaseArm.pattern field
CaseArm.ty field
CaseArm.r#guard field
CaseArm.body field
CaseArm.span field
CaseArm.leading field
CaseArm.trailing field
FieldInit.name field
FieldInit.value field
FieldInit.span field
Ident.text field
Ident.span field
StrInterpPart.0 field
StrInterpPart.expr field
StrInterpPart.spec field
TypeExpr.text field
TypeExpr.span field
UnaryOp.rust_text method
Expr.Call variant 4
Expr.Field variant 3
Expr.Dot variant 4
Expr.Index variant 3
Expr.Binary variant 4
Expr.UserBinary variant 7
Expr.Over variant 4
Expr.Unary variant 3
Expr.Paren variant 2
Expr.Path variant 2
Expr.Lambda variant 4
Expr.MethodRef variant 2
Expr.AsyncBlock variant 3
Expr.UnsafeBlock variant 2
Expr.TryBlock variant 2
Expr.BindBlock variant 3
Expr.Do variant 3
Expr.Ascribe variant 3
Expr.Cast variant 3
Expr.ModeAscribe variant 3
Expr.Is variant 3
Expr.StrLit variant 2
Expr.StrInterp variant 2
Expr.Tuple variant 2
Expr.ArrayRepeat variant 3
Expr.BinaryBuild variant 3
Expr.RawLit variant 2
Expr.Record variant 4
Expr.List variant 2
Expr.Comprehension variant 5
Expr.If variant 4
Expr.Block variant 3
Expr.Try variant 2
Expr.Unit variant 1
Expr.Section variant 2
Expr.Case variant 3
Expr.Ladder variant 2
Expr.Num variant 2
Expr.Quantity variant 3
Expr.Bool variant 2
Expr.Char variant 2
Expr.SelfField variant 2
Expr.SelfType variant 2
Expr.Ident variant 1
Expr.Binding variant 1
Expr.Item variant 2
Expr.Return variant 2
Expr.Draw variant 3
Expr.Await variant 3
Expr.Assign variant 4
Expr.For variant 7
Expr.Loop variant 3
Expr.Break variant 3
Expr.Continue variant 2
Expr.RustHatch variant 2
Expr.MacroCall variant 3
Expr.MacroVerbatim variant 6
BinaryOp.Add variant 0
BinaryOp.Sub variant 0
BinaryOp.Mul variant 0
BinaryOp.Div variant 0
BinaryOp.Rem variant 0
BinaryOp.Eq variant 0
BinaryOp.Ne variant 0
BinaryOp.Lt variant 0
BinaryOp.Gt variant 0
BinaryOp.Le variant 0
BinaryOp.Ge variant 0
BinaryOp.And variant 0
BinaryOp.Or variant 0
BinaryOp.BitAnd variant 0
BinaryOp.BitOr variant 0
BinaryOp.BitXor variant 0
BinaryOp.Shl variant 0
BinaryOp.Shr variant 0
BinaryOp.Range variant 0
BinaryOp.RangeInclusive variant 0
BinaryOp.Coalesce variant 0
BinaryOp.Catch variant 0
BinaryOp.Else variant 0
BinaryOp.BroadcastAdd variant 0
BinaryOp.BroadcastSub variant 0
BinaryOp.BroadcastMul variant 0
BinaryOp.BroadcastDiv variant 0
DoForm.Unresolved variant 0
DoForm.Statement variant 0
StrInterpPart.Text variant 1
StrInterpPart.Interp variant 2
UnaryOp.Neg variant 0
UnaryOp.Not variant 0
UnaryOp.Ref variant 0
UnaryOp.RefMut variant 0
UnaryOp.RawConst variant 0
UnaryOp.RawMut variant 0
UnaryOp.Deref variant 0
UnaryOp.Reify variant 0
hash vh1:e2dc89e33dbf344ce44ff8669885f1f9c9b4cb3117ea034d91e8488d8b5c6695 Expr
hash vh1:8794b1bf38ab47917f85a8b44d58f99d9f887fa6c57ffdd15a5bc7ebabe0532a Expr::span
hash vh1:40ad47345117022e3ba44df1dfc6d965e96349707c630bc7e451b3ed19472d1f Expr::is_statement_form
hash vh1:4245c57b9fa20dd117dd4d04dc41e475c2a61c0823c2ee15269b88343865e5fa Expr::is_control_flow
hash vh1:fbe02411c14305884cfbadb09c27925038364336b93fa28647b492dcc48028ac Expr::comparison_chain
hash vh1:424c29678b970a539b9d9ee1ade4b6b10aee7a2655ab66f5f229f22901575511 Expr::statement_blocks
hash vh1:36d1eb0e49da702303abfee1b486f50e061cf69d593800f45d7a753fa9654f82 BitValue
hash vh1:437e4f39b120d82d2af8ac8366ea5cba33156581b1ecc2939bd9476d94109299 BinaryOp
hash vh1:484ec8354c9976dfbb00270775a699f41ed5ea5b34208063390bec4a3ec295ff BinaryOp::rust_text
hash vh1:20bf591d3fcd94fdf131d527ad002a159945edc56e1a7ec38b98ee83869e2fc1 BinaryOp::voltaic_text
hash vh1:f1f57a7cb1248620db1c5582a616fefdf1d4f4624dc3d964817f2474337bb2bc BinaryOp::power
hash vh1:f62522506dc49b376ffabd80b39db4f64891d2fbee140da90d8d14847aaef6c6 BinaryOp::broadcast_of
hash vh1:74e33c5d03cc1addfc388249c32c185e05e4e2871b796fa6d0bbd9d6fd1648cb BinaryOp::is_broadcast
hash vh1:c3a8bf114b3db054358d38f2982b887582e0f492f6b1a18e839c43119a848efd BinaryOp::is_range
hash vh1:d0f57419041c13e677bfdca573a06e55a7d82db3fa7377d282a356dcc9944537 BinaryOp::compare_method
hash vh1:39df554e190a8fc16588a663ae5725b39e35ee7f3644ada4d3193fe231f1898a BinaryOp::flipped
hash vh1:ad7e941bcc0dbd793d620ec19bcb3ded9bf44e65e16ac7b95cc1cc74a89ea1c8 BinaryOp::ascends
hash vh1:d7e532dc8ff093376eeef16248db88ce06311f2e300f3e5dcc8e014bbc9a26e6 DoForm
hash vh1:b39914d5e97aa30f4ce69105aeafcd9d83c34dcc5185506ffccaa4d2def021ee CaseArm
hash vh1:934ab3d124a502fd600f14ad6558e3a25bfc76e60bee4dfadb2f39dd821dd96f FieldInit
hash vh1:cf39f72073d6317bc0a1b4f7c128d662b9d4d62da7606314edecc3fdbdf0bee8 Ident
hash vh1:b54fcd445e062559db12d7da2d0adc1d4fdee1a379bb5291bbb9baa2a3ea146f StrInterpPart
hash vh1:d528311b975c00863150fb28a5935e73685209c7a7116a5e25d6cf1c1955bfbf TypeExpr
hash vh1:685550b5a843bf1965349f45795b5d7234435bc6f67b9642d62aadd5f3e8da66 UnaryOp
hash vh1:96537e64f84654e253194516e1a66b5fa6a564c3e0df5833be474761ea688d8e UnaryOp::rust_text
