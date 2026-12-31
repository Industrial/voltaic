# voltaic interface 1.0 — generated, do not edit
edition 4.0
argument_label : &mut Parser -> Option<Ident> ! none @ p shared
record_labels : &mut Parser -> &Expr -> Vec<(usize, Ident, Span)> -> () ! mut at + diverge @ p shared, built shared, labelled shared
constructor_before : &[Expr] -> &[usize] -> usize -> Option<String> ! none + mut at + diverge @ args shared, labelled shared, position shared
arg_labels : &[LabelUse] -> Vec<ArgLabel> @ uses shared
opens_a_labelled_record : &Parser -> &Expr -> bool ! diverge @ p shared, head shared
glued_label_at : &Parser -> usize -> bool @ p shared, at shared
constructor_name : &Expr -> Option<String> ! none + diverge @ e shared
is_path : &Expr -> bool ! diverge @ __vlt_a0 shared
labelled_record : &mut Parser -> Expr -> Result<Expr, ParseError> ! fail ParseError + mut base + mut expr + panic + diverge @ p shared, head owned
label_value : &mut Parser -> Result<Expr, ParseError> ! fail ParseError + mut expr + diverge @ p shared
field_init : Ident -> Expr -> FieldInit @ label owned, value shared
positional_field : &Parser -> &Expr -> ParseError ! diverge @ p shared, head shared
spread_not_last : &Parser -> ParseError @ p shared
check_labels : &[Item] -> &[LabelUse] -> Vec<ParseError> ! mut named + diverge @ items shared, uses shared
construction_error : &[Item] -> &LabelUse -> Option<ParseError> ! none + diverge @ items shared, one shared
label_error : &[Item] -> &LabelUse -> Option<ParseError> ! none + mut named + diverge @ items shared, one shared
labelled_wrongly : &[Item] -> &LabelUse -> Option<ParseError> ! none + mut named + diverge @ items shared, one shared
constructors_named : &[Item] -> &str -> &mut Vec<&ConstructorFields> -> () ! diverge @ items shared, name shared, found shared
functions_named : &[Item] -> &str -> &mut Vec<&FnDecl> -> () ! diverge @ items shared, name shared, found shared
parameter_name : &FnDecl -> usize -> Option<String> ! none + mut named @ f shared, position shared
position_named : &FnDecl -> &str -> Option<usize> ! none + mut named @ f shared, label shared
is_plain : &str -> bool @ text shared
LabelUse.callee field
LabelUse.position field
LabelUse.label field
LabelUse.arg field
LabelUse.follows field
LabelUse.constructs field
hash vh1:07d7396a5dd07d07c5b299ee260233c31af258d8b0def45511ca2b1cbb378613 LabelUse
hash vh1:7dd247a906eaa3eea0c76d69fddce38c91b17f571b9e8a61b9e867da0f4f0ec4 argument_label
hash vh1:6491a00c96671cc982f3093cdee0558dcd34f9a28229f9ae3d1b3afdac597b5c record_labels
hash vh1:fa99a1ae64125e4d0d54c7c5d746b3cf2a984f40945bfa1e1f97038f8e97c543 arg_labels
hash vh1:295f1af6fce11e9f2ba8b13605ca0bedf42ee27563aeff295fe7281c4e48cec3 opens_a_labelled_record
hash vh1:f7005d8531bef12790ff757515024b646c85137a6598b2be1c247eb8a1c71bbc constructor_name
hash vh1:3f5711c0bedc2bbae3b559c2f3e4d1bc86bebbcf89275d9b2447676c0919fe9b labelled_record
hash vh1:c697deb1302866626d6aa1a3ed7cb6fd5f106260248e91b27505971ae383a7d6 check_labels
