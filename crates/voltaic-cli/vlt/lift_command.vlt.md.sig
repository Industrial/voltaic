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
hash vh1:4777c93c8ef53eaf04b7b770a9ca8288ea82e3402eb4b0f86afc41e0c546a420 lift_command
hash vh1:9cf192b9fbd9e4347d9b03a5ef53b6de883e7ca182f10fe887e761989c15a35c report
hash vh1:75663a7075b17ae8998bb21bca3ca5f2d0ac0a42638fa499acd4d82c91e731f7 LiftArgs
hash vh1:f212b60283faee67dffb71436eb0acc3383606eaff871f19eac326a4c27d662f parse_lift_args
