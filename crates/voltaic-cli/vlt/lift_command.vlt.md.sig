# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_command : &[String] -> Result<(), String> ! fail String + io @ args shared
lift_json : &LiftArgs -> &str -> Result<voltaic_lift::Lifted, String> -> Result<(), String> ! fail String + io @ parsed shared, shown shared, lifted shared
report : &str -> &voltaic_lift::Lifted -> String @ shown shared, result shared
parse_lift_args : &[String] -> Result<LiftArgs, String> ! fail String @ args shared
lift_arg : &String -> bool -> &mut LiftArgs -> Result<bool, String> ! fail String + mut parsed @ arg shared, wants_out shared, parsed unique
code_text : voltaic_diag::Code -> String @ code shared
LiftArgs.input field
LiftArgs.out field
LiftArgs.check field
LiftArgs.unverified field
LiftArgs.idiomatic field
LiftArgs.json field
hash vh1:986f55f7d6127680a385fee3a581cd449264bf6f9348ef049a45b26b2075cc6f lift_command
hash vh1:e597dfd36030a25d9affbffa23ed8dbd08574b1a55dfe0d66eb28e011eb3c8bd report
hash vh1:75663a7075b17ae8998bb21bca3ca5f2d0ac0a42638fa499acd4d82c91e731f7 LiftArgs
hash vh1:83d1bda498b63ee5125b38c8526d06ba22bcb8510bd5444ce4c02d5af2822906 parse_lift_args
