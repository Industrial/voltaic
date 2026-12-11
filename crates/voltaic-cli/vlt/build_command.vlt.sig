# voltaic 2 signature sidecar — generated, do not edit
build_command : &[String] -> Result<(), String> ! fail String + io + mut i + mut input + mut json + mut output + mut plain + mut refine + mut verifiable @ args shared
refused : bool -> bool -> &[voltaic_diag::Diagnostic] -> Result<(), String> ! fail String + io @ json shared, plain owned, diagnostics owned
print_report : &voltaic_diag::Report -> Result<(), String> ! fail String + io @ report shared
default_output : &Path -> PathBuf @ input shared
map_path : &Path -> PathBuf @ output shared
parse_build_args : &[String] -> Result<BuildArgs, String> ! fail String + mut i + mut input + mut json + mut output + mut plain + mut refine + mut verifiable @ args shared
BuildArgs.input field
BuildArgs.output field
BuildArgs.plain field
BuildArgs.json field
BuildArgs.verifiable field
BuildArgs.refine field
