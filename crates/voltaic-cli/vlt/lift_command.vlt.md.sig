# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_command : &[String] -> Result<(), String> ! fail String + io + mut check + mut idiomatic + mut input + mut json + mut out + mut unverified + mut wants_out @ args shared
lift_json : &LiftArgs -> &str -> Result<voltaic_lift::Lifted, String> -> Result<(), String> ! fail String + io @ parsed shared, shown shared, lifted shared
report : &str -> &voltaic_lift::Lifted -> String @ shown shared, result shared
parse_lift_args : &[String] -> Result<LiftArgs, String> ! fail String + mut check + mut idiomatic + mut input + mut json + mut out + mut unverified + mut wants_out @ args shared
code_text : voltaic_diag::Code -> String @ code shared
LiftArgs.input field
LiftArgs.out field
LiftArgs.check field
LiftArgs.unverified field
LiftArgs.idiomatic field
LiftArgs.json field
hash vh1:3e2f1ec29f313d066f5ee12519c2f5a4a0fe60c56ee37c4efac17fd261741800 lift_command
hash vh1:5199666f4c5ed5aa446e52fb614080742365b3d4af869d4154833b6fe8bc0d88 report
hash vh1:75663a7075b17ae8998bb21bca3ca5f2d0ac0a42638fa499acd4d82c91e731f7 LiftArgs
hash vh1:9dcc3d8d3cf933ece1456bbe589e3d16662bc7b75b7e1ca2887fb49bf286d96f parse_lift_args
