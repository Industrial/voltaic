# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:f80506d945b634ff66f6c5698e0452b2ab79de6bcb4b5e5ebc93968405cda4e9 build
hash vh1:3205aa3b12e437f353a433de1aef4477500ff83499ca1f069e57442c54535bc9 BuildRequest
hash vh1:e5aa8d4e84bdf0ac373c07484bada5f2d40e508e844a6c257870afbd5d00dccb BuildResponse
hash vh1:ba9f950fd91ffa6953b56518a7e5fdeb1ffa11bcd52b379bccad94f73a7d94c9 check
hash vh1:353d2048bce58d8aeed28700d59b37d9af634cc611f31a89ba0bb0d4924eba1e CheckRequest
hash vh1:5928facca3f072d7ceaf850e2a372e1f259c99320b68bbcbf68c592cf63cde34 CheckResponse
hash vh1:60ff15b185bd4f62dfad0109d1b5eb255511a703a39664034348d8c5c21fde32 format
hash vh1:1493a1a5b8723b24c8d5c7ae490cc598c3706f88d1acd7135edc0369fff167d3 FormatRequest
hash vh1:1e51ccf53926a76d94d76a47a549a1c7fc84721ba3622ef0efaf7916ead7e86e FormatResponse
hash vh1:6487c9790107fa47085cf212b64d81c609c1fddab6553d4f523295776b945bbe SECTIONS
hash vh1:39f0cd87be53d92613c9e0782571024f002e63e28a01e3de3a8245f900745c51 reference
hash vh1:659b2b5357f131f03abfead1df0526c041db0fa7a17e6fcbfd8771d649685b7c ReferenceRequest
hash vh1:09cc245a282538fbe9fd4cc715d787bf8dd682444a67f8f749f624016b17e9ed ReferenceResponse
hash vh1:18b14529032a1291d09476f509dc7091e5bdb3d5fc74932ce26e7688cbb8f0dd source_map
hash vh1:a83a0d57716649a6ec92fe5f16abb2695fea970a10ac4f06ae8891bdbfbe6333 SourceMapRequest
hash vh1:05abfa85c48621009068569bac9a44670f2c61d85c7ef36dc8be2fc0368a13ed SourceMapResponse
hash vh1:28a716de3ea413fe3e4600f03e0e7991ec77963cf6ca34bbeb7f102c36d54db1 skeleton
hash vh1:acb848930d1791a9305c400163c1f5e94655fe104032dbecff266da8353b0e61 voltaic_binary
hash vh1:8d186f58bb9d325fde20464b2a809904bb5c1a0d95e6a9455aa3fcab6c7245a8 SkeletonRequest
hash vh1:59dae81f6e21ae244f91bba1699ebd4ba738156963c983a4eea54668be0f0016 SkeletonResponse
