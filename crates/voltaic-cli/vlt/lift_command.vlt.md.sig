# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_command : &[String] -> Result<(), String> ! fail String + io + mut check + mut idiomatic + mut input + mut json + mut out + mut refused + mut unverified + mut wants_out @ args shared
lift_json : &LiftArgs -> &str -> Result<voltaic_lift::Lifted, String> -> Result<(), String> ! fail String + io @ parsed shared, shown shared, lifted shared
report : &str -> &voltaic_lift::Lifted -> String @ shown shared, result shared
parse_lift_args : &[String] -> Result<LiftArgs, String> ! fail String + mut check + mut idiomatic + mut input + mut json + mut out + mut refused + mut unverified + mut wants_out @ args shared
code_text : voltaic_diag::Code -> String @ code shared
LiftArgs.input field
LiftArgs.out field
LiftArgs.check field
LiftArgs.unverified field
LiftArgs.idiomatic field
LiftArgs.json field
hash vh1:de1c28e08aa2e02fc9b666064c717e83b0dd6bae0c72abbeb1d5317ccfe63a10 lift_command
hash vh1:e597dfd36030a25d9affbffa23ed8dbd08574b1a55dfe0d66eb28e011eb3c8bd report
hash vh1:75663a7075b17ae8998bb21bca3ca5f2d0ac0a42638fa499acd4d82c91e731f7 LiftArgs
hash vh1:fd812de9243c66d0a712ff3ec13700eb1146377f86405644bfb037a6f667d90d parse_lift_args
