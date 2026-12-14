# voltaic 2 signature sidecar — generated, do not edit
build_command : &[String] -> Result<(), String> ! fail String + io + mut i + mut input + mut output + mut plain + mut refine + mut verifiable + diverge @ args shared
default_output : &Path -> PathBuf @ input shared
map_path : &Path -> PathBuf @ output shared
parse_build_args : &[String] -> Result<BuildArgs, String> ! fail String + mut i + mut input + mut output + mut plain + mut refine + mut verifiable + diverge @ args shared
BuildArgs.input field
BuildArgs.output field
BuildArgs.plain field
BuildArgs.verifiable field
BuildArgs.refine field
