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
hash vh1:3ddf7ca051f4d16baeab4e560c4f8d6452189671ef4d07fd956ca62805436211 lift_command
hash vh1:e597dfd36030a25d9affbffa23ed8dbd08574b1a55dfe0d66eb28e011eb3c8bd report
hash vh1:75663a7075b17ae8998bb21bca3ca5f2d0ac0a42638fa499acd4d82c91e731f7 LiftArgs
hash vh1:6b87f3794a6d439a581bcc6b9e596a0f4b6dedd655147f87b77643399fbb75ba parse_lift_args
