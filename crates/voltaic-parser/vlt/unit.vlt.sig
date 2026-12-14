# voltaic 2 signature sidecar — generated, do not edit
used : UnitTable -> Vec<Dimension> @ it shared
measure : UnitTable -> &Dimension -> () @ it shared, dimension shared
declared : UnitTable -> &str -> bool @ it shared, name shared
remember : UnitTable -> &str -> () @ it shared, name shared
find : UnitTable -> &str -> Option<&Dimension> ! none + diverge @ it shared, name shared
is_empty : UnitTable -> bool @ it shared
dimensions : UnitTable -> Vec<Dimension> @ it shared
declare_base : UnitTable -> String -> () ! none + mut it + diverge @ it unique, name shared
declare : UnitTable -> String -> Dimension -> () ! none + diverge @ it shared, name owned, dimension owned
scan : &[Token] -> UnitTable ! none + mut at + mut below + mut depth + mut digits + mut dimension + mut exponent + mut i + mut pending + mut progress + mut it + mut sign + mut value + diverge @ toks shared
starts_an_item : &[Token] -> usize -> bool @ toks shared, i shared
past_visibility : &[Token] -> usize -> usize ! mut at + diverge @ toks shared, i owned
declared_name : &[Token] -> usize -> Option<String> ! none @ toks shared, at shared
ends_a_line : &[Token] -> usize -> bool @ toks shared, at shared
expr : Reading -> UnitExpr @ it shared
read : &[Token] -> &UnitTable -> Option<Reading> ! none + mut below + mut digits + mut dimension + mut exponent + mut i + mut sign + mut value + diverge @ toks shared, table shared
named_unit : &Token -> &UnitTable -> bool ! none + diverge @ tok shared, table shared
power_at : &[Token] -> usize -> Option<(i32, String, usize)> ! none + mut digits + mut i + mut sign + mut value @ toks shared, at shared
superscript_value : &str -> Option<i32> ! none + mut digits + mut sign + mut value @ text shared
numeric_type : &str -> bool @ word shared
measured_type : &str -> &Dimension -> String @ numeric shared, dimension shared
skip : &mut Parser -> usize -> () @ p shared, count shared
unit_item : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<Item, ParseError> ! fail ParseError + mut below + mut digits + mut dimension + mut exponent + mut i + mut k + mut sign + mut value + diverge @ p shared, leading shared, start shared, visibility shared
unit_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<UnitDecl, ParseError> ! fail ParseError + mut below + mut digits + mut dimension + mut exponent + mut i + mut k + mut sign + mut value + diverge @ p shared, leading owned, start owned, visibility owned
declares_a_unit : &Parser -> bool ! none + mut k + diverge @ p shared
unit_marked : &Parser -> bool ! mut k + diverge @ p shared
undeclared : &Parser -> Option<String> ! none + mut k + diverge @ p shared
measured_literal : &mut Parser -> Expr -> Expr ! mut below + mut digits + mut dimension + mut exponent + mut i + mut sign + mut value + diverge @ p shared, number owned
measured_word : &mut Parser -> Option<String> ! none + mut below + mut digits + mut dimension + mut exponent + mut i + mut sign + mut value + diverge @ p shared
unit_variables : &Parser -> &[TypeExpr] -> Result<(), ParseError> ! fail ParseError + none + diverge @ p shared, types shared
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
UnitTable.scan method
Reading.factors field
Reading.dimension field
Reading.text field
Reading.span field
Reading.taken field
Reading.expr method
