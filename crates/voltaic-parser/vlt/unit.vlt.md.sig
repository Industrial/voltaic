# voltaic interface 1.0 — generated, do not edit
edition 4.0
used : UnitTable -> Vec<Dimension> @ it shared
measure : UnitTable -> &Dimension -> () @ it unique, dimension shared
declared : UnitTable -> &str -> bool @ it shared, name shared
remember : UnitTable -> &str -> () @ it unique, name shared
find : UnitTable -> &str -> Option<&Dimension> ! none @ it shared, name shared
is_empty : UnitTable -> bool @ it shared
dimensions : UnitTable -> Vec<Dimension> @ it shared
declare_base : UnitTable -> String -> () ! mut it @ it unique, name shared
declare : UnitTable -> String -> Dimension -> () @ it unique, name owned, dimension owned
seeded : &[(String, Dimension)] -> UnitTable ! mut table @ seeds shared
scan_from : UnitTable -> &[Token] -> UnitTable ! mut at + mut below + mut depth + mut digits + mut dimension + mut exponent + mut i + mut pending + mut progress + mut it + mut sign + mut table + mut value + diverge @ seeded shared, toks shared
starts_an_item : &[Token] -> usize -> bool @ toks shared, i shared
past_visibility : &[Token] -> usize -> usize ! mut at + diverge @ toks shared, i owned
declared_name : &[Token] -> usize -> Option<String> ! none @ toks shared, at shared
ends_a_line : &[Token] -> usize -> bool @ toks shared, at shared
expr : Reading -> UnitExpr @ it shared
read : &[Token] -> &UnitTable -> Option<Reading> ! none + mut below + mut digits + mut dimension + mut exponent + mut i + mut sign + mut value + diverge @ toks shared, table shared
named_unit : &Token -> &UnitTable -> bool @ tok shared, table shared
power_at : &[Token] -> usize -> Option<(i32, String, usize)> ! none + mut digits + mut i + mut sign + mut value @ toks shared, at shared
superscript_value : &str -> Option<i32> ! none + mut digits + mut sign + mut value @ text shared
numeric_type : &str -> bool @ word shared
measured_type : &str -> &Dimension -> String @ numeric shared, dimension shared
skip : &mut Parser -> usize -> () @ p shared, count shared
unit_item : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<Item, ParseError> ! fail ParseError + mut below + mut digits + mut dimension + mut exponent + mut i + mut k + mut sign + mut value + diverge @ p shared, leading shared, start shared, visibility shared
unit_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<UnitDecl, ParseError> ! fail ParseError + mut below + mut digits + mut dimension + mut exponent + mut i + mut k + mut sign + mut value + diverge @ p shared, leading owned, start owned, visibility owned
declares_a_unit : &Parser -> bool ! mut k + diverge @ p shared
unit_marked : &Parser -> bool ! mut k + diverge @ p shared
undeclared : &Parser -> Option<String> ! none + mut k + diverge @ p shared
measured_literal : &mut Parser -> Expr -> Expr ! mut below + mut digits + mut dimension + mut exponent + mut i + mut sign + mut value + diverge @ p shared, number owned
measured_word : &mut Parser -> Option<String> ! none + mut below + mut digits + mut dimension + mut exponent + mut i + mut sign + mut value + diverge @ p shared
unit_variables : &Parser -> &[TypeExpr] -> Result<(), ParseError> ! fail ParseError @ p shared, types shared
UnitTable.entries field
UnitTable.bases field
UnitTable.measured field
UnitTable.named field
UnitTable.used method
UnitTable.measure method
UnitTable.declared method
UnitTable.remember method
UnitTable.find method
UnitTable.is_empty method
UnitTable.dimensions method
UnitTable.declare_base method
UnitTable.declare method
UnitTable.seeded method
UnitTable.scan_from method
Reading.factors field
Reading.dimension field
Reading.text field
Reading.span field
Reading.taken field
Reading.expr method
hash vh1:c8f50bf047227c6241be59a341b6fd5bc19d033b5336c134d94ad8effbfffc0d UnitTable
hash vh1:783b48c1023b8368b52f51b1e5ee6bb0b4714fdd2d26c43aa6bf9e50fc1808dd UnitTable::used
hash vh1:106e69b66304b7fa317949c68cf90a39f98b5749a399ba39bb7a7f1dda842340 UnitTable::measure
hash vh1:0728502f871e44ef702073ebb188b5a0ebc84fc812753bb8b9c5fe4ff265f017 UnitTable::declared
hash vh1:c0757cc7ffb4e83efe00b03e21a7a0a8612c9aa913afeee51001f8148ddb4abe UnitTable::remember
hash vh1:0a9c4c260d6755bd4835127fe6a3f5d1e4a8410c60951a32791a20d3e06c6e30 UnitTable::find
hash vh1:81709f3bd9e32e89316353682e0b008177e363a9ea625d21ed02b2fcaf115250 UnitTable::is_empty
hash vh1:5f214060dc8a8aa7acb0103ce60a42e880d80e9a4c490189a2939dc2b94401e6 UnitTable::dimensions
hash vh1:65f1d03c942b4b8f660e80d6313c630934b6b001fb24c426cd9d8ddad474a1f8 UnitTable::seeded
hash vh1:d3fc30ff600733fb2ca396ff4d6ce9316ea6a6cee3ff18b38b2bc30d96325856 UnitTable::scan_from
hash vh1:4a2bf2018911afeac607bd7e19ce38c1531244b832ac48982a5faf76f560a57d Reading
hash vh1:b06e29a5899de70ea095929549e366ddb55d3c8be99c4d352b3cb538423cd042 Reading::expr
hash vh1:4548921ecbeb7ac24f24ef47ac41a27bf01da1c395461e34f2d825d38821439c read
hash vh1:11edd08d8f5375bf8d59822a2fdcfede278ff31705666a71eada8ed2f6250f49 numeric_type
hash vh1:3a88c9aaa07599801d724eb574d5d5a55e56711884f66e916a424ec7f46b93cf measured_type
hash vh1:dd7de760d567c01170b54d6bfd271f1d6c6246b8a3f12ba855259b0f62d6e8e3 unit_item
hash vh1:e91fee88382ed785a2662ebb09770a384cef95604ea5b0a93654ba1e3dcdaa77 declares_a_unit
hash vh1:f4914e3a52ac4ec9a9c23e9a45e81b52f0916d41b38af1c22f90c5fdbc7dd625 measured_literal
hash vh1:7042bfd42254755429acb7e99814562d16fc7c5ee914690fd8f0959378475a7a measured_word
hash vh1:d63509c8baa513b30366300b486287abf6b8d79e0a4287841c0f6626930a9baf unit_variables
