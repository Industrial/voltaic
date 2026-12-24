# voltaic 2 signature sidecar — generated, do not edit
argument_label : &mut Parser -> Option<Ident> ! none @ p shared
record_labels : &mut Parser -> &Expr -> Vec<(usize, Ident, Span)> -> () ! mut at + diverge @ p shared, built shared, labelled shared
constructor_before : &[Expr] -> &[usize] -> usize -> Option<String> ! none + mut at + diverge @ args shared, labelled shared, position shared
arg_labels : &[LabelUse] -> Vec<ArgLabel> @ uses shared
opens_a_labelled_record : &Parser -> &Expr -> bool ! diverge @ p shared, head shared
glued_label_at : &Parser -> usize -> bool @ p shared, at shared
constructor_name : &Expr -> Option<String> ! none + diverge @ e shared
is_path : &Expr -> bool ! diverge @ __vlt_a0 shared
labelled_record : &mut Parser -> Expr -> Result<Expr, ParseError> ! fail ParseError + mut base + mut expr + panic + diverge @ p owned, head owned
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
