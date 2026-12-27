# voltaic 2 signature sidecar — generated, do not edit
emit_class : &mut Sink<'_> -> &ClassDecl -> usize -> () @ out shared, c shared, indent shared
supported : &str -> Option<Vec<&str>> ! none + diverge @ text shared
field_types : &DataDecl -> Vec<String> @ d shared
writes_its_own_derives : &DataDecl -> bool @ d shared
writes_derive : &DataDecl -> &str -> bool ! mut found @ d shared, name shared
error_derives : &DataDecl -> Vec<&str> ! mut found @ d shared
computed_derives : &DataDecl -> Vec<&str> ! diverge @ d shared
is_copy : &DataDecl -> bool ! mut found + diverge @ d shared
is_error_type : &DataDecl -> bool @ d shared
payload_types : &ConstructorFields -> Vec<TypeExpr> @ __vlt_a0 shared
as_variant : &Constructor -> voltaic_ast::ErrorVariant @ c shared
as_errors : &DataDecl -> ErrorsDecl @ d shared
written_transparent : &voltaic_ast::Trivia -> bool @ t shared
emit_data : &mut Sink<'_> -> &DataDecl -> usize -> () ! mut found + mut i + mut j + mut placed + diverge @ out shared, d shared, indent shared
error_message : &str -> (String, Vec<String>) ! mut i + mut j + mut placed + diverge @ raw shared
emit_errors : &mut Sink<'_> -> &ErrorsDecl -> &[&str] -> usize -> () ! mut i + mut j + mut placed + diverge @ out shared, d shared, derives shared, indent shared
unparenthesised : &str -> &str ! mut depth @ text owned
emit_fields : &mut Sink<'_> -> &ConstructorFields -> &[Visibility] -> usize -> bool -> () @ out shared, fields shared, visibilities shared, indent shared, top shared
emit_instance : &mut Sink<'_> -> &InstanceDecl -> usize -> () @ out shared, i shared, indent shared
emit_member : &mut Sink<'_> -> &ClassMember -> usize -> () @ out shared, m shared, indent shared
names_a_constructor : &Expr -> bool @ head shared
one_field : &FieldInit -> usize -> String @ f shared, indent shared
emit_record : &Expr -> &[FieldInit] -> Option<&Expr> -> usize -> String @ head shared, fields shared, rest shared, indent shared
ALL_DERIVES : &[&str]
STRUCT_LIT_WIDTH : usize
STRUCT_VARIANT_WIDTH : usize
