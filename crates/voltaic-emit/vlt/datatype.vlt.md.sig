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
hash vh1:9aef4ff5ba49b20f5a92db0b1f9ad34c4b925d00d6d4d61b76bc821950efdb87 emit_class
hash vh1:55f64a613def29f0db3213d7fe1454c62527777834359412b4360a18a397c3c4 ALL_DERIVES
hash vh1:3e42842f47d6d4008fbd29751e65a0d5d977152a363e3bb20a4a490ad07f74d6 supported
hash vh1:b80115e622c0d38fa368db1a770fc1b6b8d63864be3f0d9ff10ce02e770f5e2c field_types
hash vh1:8c996d6175dcf355b56b0b54dfca04bfdd0490f01abcc106cd1adb5808d79854 writes_its_own_derives
hash vh1:3bb577e00574a800ffdfb42fe4ba0d19f528977902d081072a925746d05044eb writes_derive
hash vh1:1569b33303706cb03ad3d45f8323586bb5a9994d7c5122495fc226f59fd9b181 error_derives
hash vh1:160f1cee947e16c95431ebd8d1c934bee9144e3ea2c612bae5c6758076d1c79e computed_derives
hash vh1:3675773396edc1c77f816828763e27196089c9c3d08dda5bf07e802b60f9ff2e is_copy
hash vh1:b17e81ec731ff82dc5388068699b08f003b3b1b4a45cc3013849e394cab03d0b is_error_type
hash vh1:5bcfe20c5b19c33b63d303d628ee2631d539cf8b20c5d057e652d8af5351d61b payload_types
hash vh1:77e8b3cbb8cb2bddc6a65c7af52e1380a0df0e2e2921b609f70b9f9fb86decd0 as_variant
hash vh1:863d2d5529424d0494e63ec769415351f56473dde0da3b885fed0b05f164cf66 as_errors
hash vh1:6b2cedbfb30a4b8b52df3e45fa44f3e35afafb59929ee5ed5c6fbfc5cae0a243 emit_data
hash vh1:4e3aa017db1524c8a92c00a8fe277c8ee4ed85dc050fd5f27ec47ac334f83e72 error_message
hash vh1:1cb682a7a6d50d3f471e0189ba4e991eeb1c75028ae1976bb8eeb178d367f726 emit_errors
hash vh1:8dd40c7837fa91ad06c4dd7b05ff944c27207580052b10bc85827b086229a518 unparenthesised
hash vh1:7893f216ff602bf1abd556066e6666d7f28f364a4fe4f7172d4f91dc3973bee2 emit_fields
hash vh1:05adfedc2730e4c6c49d73bfcf4535ac16eadb0e21f26df787ce2a3c7d01b164 emit_instance
hash vh1:e5bfc9b24edb5532e3bae4841f0e4fc9d34eebc3046692d2429a5d3f890df78e emit_member
hash vh1:b53433a32d22e822c2658ef37436325d4c300e03fa2462365cb1f5dd9f69aafe names_a_constructor
hash vh1:0035dfc86dfb730b62880fc77924e24c6cf0d698350d0512ba625312fdc7469e one_field
hash vh1:51aab8d8a509336c0b75f1bfd217e45b587072e48e9e8d5ace959c55d27fa794 emit_record
hash vh1:979a5ca3093e1dcd748112f8c1f2ec206f6fa4ce6d326af4ad87e23d15bb48d3 STRUCT_LIT_WIDTH
hash vh1:2c5405dab04ea5bff730e4a3ffe69b3bc410da67c48f869cc54095dc344e48da STRUCT_VARIANT_WIDTH
