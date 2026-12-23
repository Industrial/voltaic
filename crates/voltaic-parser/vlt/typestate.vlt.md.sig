# voltaic 2 signature sidecar — generated, do not edit
owner_args : &Parser -> &[String] -> Vec<String> @ p shared, vars shared
state_args : &Parser -> &str -> &[String] -> Option<Vec<String>> ! none @ p shared, header shared, vars shared
refuse_state_field : &mut Parser -> &str -> () @ p shared, named shared
state_shape : &mut Parser -> &DataDecl -> () @ p shared, decl shared
record_shaped : &ConstructorFields -> bool @ __vlt_a0 shared
