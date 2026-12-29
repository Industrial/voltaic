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
hash vh1:6e31d73504f57d2e9c598a2d2793c884d4834f911c51f5cd4b5ccd5b7e871019 build
hash vh1:3205aa3b12e437f353a433de1aef4477500ff83499ca1f069e57442c54535bc9 BuildRequest
hash vh1:e5aa8d4e84bdf0ac373c07484bada5f2d40e508e844a6c257870afbd5d00dccb BuildResponse
hash vh1:64592b99cdd9ef07b9010c2582b98dedc8f3b2ac6cd17faeb0e124b24cf66dd0 check
hash vh1:353d2048bce58d8aeed28700d59b37d9af634cc611f31a89ba0bb0d4924eba1e CheckRequest
hash vh1:5928facca3f072d7ceaf850e2a372e1f259c99320b68bbcbf68c592cf63cde34 CheckResponse
hash vh1:54a6eb1408d2f0cda5b8e960fc5dabc54830b00c07e7b45a9082108548065651 format
hash vh1:1493a1a5b8723b24c8d5c7ae490cc598c3706f88d1acd7135edc0369fff167d3 FormatRequest
hash vh1:1e51ccf53926a76d94d76a47a549a1c7fc84721ba3622ef0efaf7916ead7e86e FormatResponse
hash vh1:239cefc71fa743b32e9bab003d5ef988a9aaf1376bdb439f6168c046e9dc08df SECTIONS
hash vh1:8edbab68ccb3859e2324781bb0cfeb58ebd81cbfd410d29ea51975d822538d04 reference
hash vh1:659b2b5357f131f03abfead1df0526c041db0fa7a17e6fcbfd8771d649685b7c ReferenceRequest
hash vh1:09cc245a282538fbe9fd4cc715d787bf8dd682444a67f8f749f624016b17e9ed ReferenceResponse
hash vh1:60459ec9742ecfc412bff317624613d6e4e52e5b6f8475fab72727e5ecc8adf1 source_map
hash vh1:a83a0d57716649a6ec92fe5f16abb2695fea970a10ac4f06ae8891bdbfbe6333 SourceMapRequest
hash vh1:05abfa85c48621009068569bac9a44670f2c61d85c7ef36dc8be2fc0368a13ed SourceMapResponse
hash vh1:5e38b3894d6995d92901263608478e7ba31b1a4e6f57ab31c77ac00d0a994369 skeleton
hash vh1:11da7c913b93f093e3d54584e98b222b501a550e4a7191f20c6114d347769fe8 voltaic_binary
hash vh1:8d186f58bb9d325fde20464b2a809904bb5c1a0d95e6a9455aa3fcab6c7245a8 SkeletonRequest
hash vh1:59dae81f6e21ae244f91bba1699ebd4ba738156963c983a4eea54668be0f0016 SkeletonResponse
