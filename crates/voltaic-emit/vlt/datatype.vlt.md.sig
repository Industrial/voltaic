# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:b08fb3781df35036cc15b09f48f85744a5834495ff08893bc373d80ff11a8d97 emit_class
hash vh1:55f64a613def29f0db3213d7fe1454c62527777834359412b4360a18a397c3c4 ALL_DERIVES
hash vh1:3e42842f47d6d4008fbd29751e65a0d5d977152a363e3bb20a4a490ad07f74d6 supported
hash vh1:a7e903c8452991404822615ab81ffd1e94ba1c2b95d4a194db3ec939c54e6c41 field_types
hash vh1:8c996d6175dcf355b56b0b54dfca04bfdd0490f01abcc106cd1adb5808d79854 writes_its_own_derives
hash vh1:3bb577e00574a800ffdfb42fe4ba0d19f528977902d081072a925746d05044eb writes_derive
hash vh1:a16c16f48a330b1848c9e045a5f3c3325ad68a89992aca036cebb68990f87607 error_derives
hash vh1:6c34e9538594de603a9b82441c825bf91f818b0fe66e4813fe62ae86e3c1400f computed_derives
hash vh1:7bab6f8079864a0ae0500f112b42c25c8df1bdd4f65b761778940b54af2fe285 is_copy
hash vh1:b17e81ec731ff82dc5388068699b08f003b3b1b4a45cc3013849e394cab03d0b is_error_type
hash vh1:5bcfe20c5b19c33b63d303d628ee2631d539cf8b20c5d057e652d8af5351d61b payload_types
hash vh1:77e8b3cbb8cb2bddc6a65c7af52e1380a0df0e2e2921b609f70b9f9fb86decd0 as_variant
hash vh1:863d2d5529424d0494e63ec769415351f56473dde0da3b885fed0b05f164cf66 as_errors
hash vh1:18c2b1a17384903586ae9c05565e97f0c62684feb78d06fce217fa20b7befa50 emit_data
hash vh1:b594b41cea70e9795d222c21ee6acaa1cc8e63f01ba3097f64b006d596ed4145 error_message
hash vh1:87398a23ba5bdc8ceb2a4292d589f14e57794e00d59ed119843ff48f60b37638 emit_errors
hash vh1:1c2c3b67fea4839b5af7332216c75ba4b18dc5341d668000d12c0862ebac44b2 unparenthesised
hash vh1:f556db1b25d6f2b6a4d3ab0c7ce8f135096bb929e2330788a5a899024cd18f70 emit_fields
hash vh1:9771a74e98d199a55b1fe6135a287af8a1a33fa3805cecc4c74a98372cf5da95 emit_instance
hash vh1:5c961e4487f467078c223fc920cd7563d067ee9f56ef5e9b299b3f138d8e4a77 emit_member
hash vh1:20dfaeffb76e1f4162ca3d59edac5673a6a0800d0d5fe0dcb150b644ff4bc733 names_a_constructor
hash vh1:c901915100d77e37a06819b501597f59df902faa93899b8dd4b6d34117acdce5 one_field
hash vh1:59101544cfe6a3fbbbd2d7db1f635ffd2c07ab718568484be3c3e6983fd6cb75 emit_record
hash vh1:979a5ca3093e1dcd748112f8c1f2ec206f6fa4ce6d326af4ad87e23d15bb48d3 STRUCT_LIT_WIDTH
hash vh1:2c5405dab04ea5bff730e4a3ffe69b3bc410da67c48f869cc54095dc344e48da STRUCT_VARIANT_WIDTH
