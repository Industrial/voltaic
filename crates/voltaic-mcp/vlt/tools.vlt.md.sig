# voltaic 2 signature sidecar — generated, do not edit
build : &BuildRequest -> Result<BuildResponse, String> ! fail String + io + panic @ request shared
check : &CheckRequest -> Result<CheckResponse, String> ! fail String + io @ request shared
format : &FormatRequest -> Result<FormatResponse, String> ! fail String + io @ request shared
reference : &ReferenceRequest -> Result<ReferenceResponse, String> ! fail String @ request shared
source_map : &SourceMapRequest -> Result<SourceMapResponse, String> ! fail String + io @ request shared
skeleton : &SkeletonRequest -> Result<SkeletonResponse, String> ! fail String + io @ request shared
voltaic_binary : Option<PathBuf> ! none + io
SECTIONS : &[(&str, &str)]
BuildRequest.path field
BuildResponse.schema field
BuildResponse.ok field
BuildResponse.output field
BuildResponse.map field
BuildResponse.diagnostics field
CheckRequest.path field
CheckResponse.schema field
CheckResponse.ok field
CheckResponse.diagnostics field
FormatRequest.path field
FormatResponse.schema field
FormatResponse.ok field
FormatResponse.formatted field
FormatResponse.changed field
FormatResponse.diagnostics field
ReferenceRequest.section field
ReferenceResponse.section field
ReferenceResponse.reference field
SourceMapRequest.path field
SourceMapRequest.line field
SourceMapRequest.column field
SourceMapResponse.source field
SourceMapResponse.line field
SourceMapResponse.column field
SourceMapResponse.reason field
SkeletonRequest.path field
SkeletonRequest.name field
SkeletonResponse.skeleton field
SkeletonResponse.functions field
