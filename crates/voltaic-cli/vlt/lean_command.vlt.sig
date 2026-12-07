# voltaic 2 signature sidecar — generated, do not edit
lean_command : &[String] -> Result<(), String> ! fail String + io + mut input + mut out + mut plain + mut prelude + mut wants_out @ args shared
namespace_of : &Path -> String @ path shared
summary : &Model -> String @ result shared
parse_lean_args : &[String] -> Result<LeanArgs, String> ! fail String + mut input + mut out + mut plain + mut prelude + mut wants_out @ args shared
LeanArgs.input field
LeanArgs.out field
LeanArgs.plain field
LeanArgs.prelude field
