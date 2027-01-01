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
hash vh1:e75021a5a14eadedbd389c58d3170ec779a54402da1c5f0bf5b2f4c1a419bd5b emit_class
hash vh1:16706a2f7a0ffe76965bb28cae45e963a1ec82846ebe15a10b3bb2ef36b3615e ALL_DERIVES
hash vh1:61abdb91939c79733ba2e1bcfafc18e91d07a82b1f6ebc9e482a860b95e4bac6 supported
hash vh1:69f416c85b45d9f453da8d8f0370bdb221d4e5028ecf64d48c10bb8344bd9c81 field_types
hash vh1:8c996d6175dcf355b56b0b54dfca04bfdd0490f01abcc106cd1adb5808d79854 writes_its_own_derives
hash vh1:3bb577e00574a800ffdfb42fe4ba0d19f528977902d081072a925746d05044eb writes_derive
hash vh1:2a16ad60267767950b1b4f8764ed24d09b33434f2c2babaa84606eb5118e71af error_derives
hash vh1:50b3846bb117178c2b6033506cfb1ab361e0d73151224552c59ec403da5e4509 computed_derives
hash vh1:b7cd5f3a307c0719ebb54e8faf73531bd7f03d2b75f128774e5c0eaeee6c77f6 is_copy
hash vh1:b17e81ec731ff82dc5388068699b08f003b3b1b4a45cc3013849e394cab03d0b is_error_type
hash vh1:5bcfe20c5b19c33b63d303d628ee2631d539cf8b20c5d057e652d8af5351d61b payload_types
hash vh1:77e8b3cbb8cb2bddc6a65c7af52e1380a0df0e2e2921b609f70b9f9fb86decd0 as_variant
hash vh1:863d2d5529424d0494e63ec769415351f56473dde0da3b885fed0b05f164cf66 as_errors
hash vh1:9f584adb330d7848c074bf1169f78456214391793635f593d00d5cac80bdda28 emit_data
hash vh1:37c9c3672d6ed4e23048948f5d6b5666279a1917c98a9ccf3793267b923be9b2 error_message
hash vh1:3237effb96d3f3aba27cd9d3450f77250ca2bd01f10ec34f4fe314222f50aa33 emit_errors
hash vh1:1c2c3b67fea4839b5af7332216c75ba4b18dc5341d668000d12c0862ebac44b2 unparenthesised
hash vh1:e586bd70cc45cefab4644a426f3652d8e69f0184306ff30436c5abc5515767aa emit_fields
hash vh1:febe121077a37b3b5f8964cefaaa9f4f4efc277160caec7391676046f5961964 emit_instance
hash vh1:7abdd5f1cb7b9ef998886f9fc72ab011dc46b53f8baca26c0da87057d5b659a7 emit_member
hash vh1:20dfaeffb76e1f4162ca3d59edac5673a6a0800d0d5fe0dcb150b644ff4bc733 names_a_constructor
hash vh1:a24101338f994586b1cb7e5cd2ccd61f10d000d4bbab8d99570a32a542610809 one_field
hash vh1:5c4570b12591e02d7b41468ce252dbd1d615b1c5d2e0fde175397a45a213d45f emit_record
hash vh1:4edb4718141e63c957870444eef3b600806aacd1ae4053308f329929b2500383 STRUCT_LIT_WIDTH
hash vh1:bd99565b5282b24660edc158656cafccd0cd117e8d24bc105639819c13a678b3 STRUCT_VARIANT_WIDTH
