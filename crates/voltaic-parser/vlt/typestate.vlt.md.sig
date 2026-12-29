# voltaic interface 1.0 — generated, do not edit
edition 4.0
owner_args : &Parser -> &[String] -> Vec<String> @ p shared, vars shared
state_args : &Parser -> &str -> &[String] -> Option<Vec<String>> ! none @ p shared, header shared, vars shared
refuse_state_field : &mut Parser -> &str -> () @ p shared, named shared
state_shape : &mut Parser -> &DataDecl -> () @ p shared, decl shared
record_shaped : &ConstructorFields -> bool @ __vlt_a0 shared
hash vh1:36eda552b6ed49c40702113f15634a458494f8eef0737ba2573cb4daf8fedba9 owner_args
hash vh1:746505363129266a30f4ade029b9576a957c2612bb395e347db6c5ba51fd75f0 state_args
hash vh1:643dc5b792c67de97dcac2183a64702cae192abec61baf4e27344e5e62999ad8 refuse_state_field
hash vh1:1af7bf98ff28615adc675f2c16fad7a6d175d8242befad9338a5eccd98ff427b state_shape
