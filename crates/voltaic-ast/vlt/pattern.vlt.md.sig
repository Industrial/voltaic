# voltaic interface 1.0 — generated, do not edit
edition 4.0
span : Pattern -> Span ! diverge @ it shared
is_irrefutable : Pattern -> bool @ it shared
rust_text : Pattern -> String ! mut at + mut b + mut exact + mut k + mut needed + mut ranged + mut start + diverge @ it shared
binders : Pattern -> Vec<String> @ it shared
collect_binders : Pattern -> &mut Vec<String> -> () @ it shared, into shared
rust_text : RecordPatternField -> String ! mut at + mut b + mut exact + mut k + mut needed + mut ranged + mut start + diverge @ it shared
suffix : ByteOrder -> &str @ it shared
little_refusal : ByteOrder -> usize -> usize -> Option<String> ! none @ order shared, at shared, width shared
binary_lowering : &[BitField] -> Option<&Pattern> -> Result<BinaryLowering, (String, Span)> ! fail (String, Span) + mut at + mut b + mut exact + mut k + mut needed + mut ranged + mut start + diverge @ fields shared, tail shared
bit_runs : &[(usize, Span)] -> Result<Vec<(usize, usize)>, (String, Span)> ! fail (String, Span) + mut at + mut start @ fields shared
run_index : &[(usize, usize)] -> usize -> usize @ runs shared, at shared
unsigned_type : usize -> &str @ bits shared
unsigned_bytes : usize -> usize @ bits shared
field_expr : (usize, usize) -> usize -> usize -> bool -> String @ run shared, at shared, width shared, little shared
literal_value : &str -> Option<u128> ! none @ text shared
Pattern.0 field
Pattern.text field
Pattern.span field
Pattern.lo field
Pattern.hi field
Pattern.inclusive field
Pattern.path field
Pattern.args field
Pattern.items field
Pattern.fields field
Pattern.rest field
Pattern.name field
Pattern.inner field
Pattern.mutable field
Pattern.binder field
Pattern.ty field
Pattern.tail field
Pattern.span method
Pattern.is_irrefutable method
Pattern.rust_text method
Pattern.binders method
Pattern.collect_binders method
RecordPatternField.name field
RecordPatternField.pattern field
RecordPatternField.rust_text method
BitField.value field
BitField.width field
BitField.order field
BitField.span field
ByteOrder.suffix method
BinaryLowering.slice field
BinaryLowering.items field
BinaryLowering.fields field
Pattern.Binding variant 1
Pattern.Literal variant 2
Pattern.Wildcard variant 1
Pattern.Range variant 4
Pattern.Apply variant 3
Pattern.Tuple variant 2
Pattern.Slice variant 2
Pattern.Record variant 4
Pattern.As variant 3
Pattern.Rest variant 1
Pattern.NamedRest variant 2
Pattern.RefBinding variant 3
Pattern.Or variant 1
Pattern.Receiver variant 3
Pattern.Binary variant 3
ByteOrder.Unwritten variant 0
ByteOrder.Big variant 0
ByteOrder.Little variant 0
hash vh1:32d1232f07fbfda6f0c64752f7297fda08c0acadb714bf0509ab2aa98429942c Pattern
hash vh1:3c498dbe53614d61dbb077eecef2db9f19b4c980c6ac0a0519a46a80163714fa Pattern::span
hash vh1:31df68b029e25af05c98b3efdea67ed5d5356a3294b3af83ed001adee1ac2344 Pattern::is_irrefutable
hash vh1:d2d08936ae1a91697f51a6cff745f49f13728f6bee8bb552e64f07afccd6cd31 Pattern::rust_text
hash vh1:aa9fb8b07ef93ebe1fcd999312b0e72706c48d34a468c9e9203a58614885da64 Pattern::binders
hash vh1:b8c5dfb2867c7083d926b9a6f291d89c651976ffda80a7af7148fb33895fcfd3 RecordPatternField
hash vh1:b73fb85f87ad91644d26ab50500a93c6339eb66aac8f8dfb7afa8effddb1bf11 RecordPatternField::rust_text
hash vh1:49ed5ae0fd18245dd244c1fb03647986c7b0af2ad4335f1b9d37502787108325 BitField
hash vh1:95ac1b4f722453fcc57775845d9503e7531b4baeca4104236570ccccd3132d5c ByteOrder
hash vh1:344735ce8c5d69d0f99c40e5e1425226d0917fa9be56b24117ae293f99adc7ab ByteOrder::suffix
hash vh1:a11352f99f8cf2953ed611b0a671d7019f5b58a433d3cead7ca344aeba4fd3d6 little_refusal
hash vh1:ab4da8a0e08cb0d3c16b692a1e5111191ab2e8ed4a1bf5d38e534389cf5ead14 BinaryLowering
hash vh1:b0d0158c176a03c44dda7fffd01b718d6909592b6f39c2b9d7f2b23f8ebe704f binary_lowering
hash vh1:7827b0db1ff48242e15b85d9fe4d5dc0f88274f6a5fe7272abcafd27bbfd81f3 bit_runs
hash vh1:09e1820797dd69aa4ffe6fe10e360db5a201bf6af368b22378dfa91de0bd9e9e unsigned_type
hash vh1:6f0540607d53ef29af0b5c7d47922c33a08b6ab643daae404b776aa1498b48ac unsigned_bytes
hash vh1:e4850b38fabdd35342dc8292f7df3a78949d56d9d00e982d19bc3e2564cbaeb4 literal_value
