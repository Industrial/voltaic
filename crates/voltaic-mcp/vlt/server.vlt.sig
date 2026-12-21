# voltaic 2 signature sidecar — generated, do not edit
new : Server
voltaic_check : Server -> Parameters<CheckRequest> -> Result<CallToolResult, ErrorData> ! fail ErrorData + async @ it shared, params shared
voltaic_build : Server -> Parameters<BuildRequest> -> Result<CallToolResult, ErrorData> ! fail ErrorData + async @ it shared, params shared
voltaic_fmt : Server -> Parameters<FormatRequest> -> Result<CallToolResult, ErrorData> ! fail ErrorData + async @ it shared, params shared
voltaic_source_map : Server -> Parameters<SourceMapRequest> -> Result<CallToolResult, ErrorData> ! fail ErrorData + async @ it shared, params shared
voltaic_skeleton : Server -> Parameters<SkeletonRequest> -> Result<CallToolResult, ErrorData> ! fail ErrorData + async @ it shared, params shared
voltaic_reference : Server -> Parameters<ReferenceRequest> -> Result<CallToolResult, ErrorData> ! fail ErrorData @ it shared, params shared
get_info : Server -> ServerConfig ! mut config @ it shared
server_content : Result<T, String> -> Result<CallToolResult, ErrorData> ! fail ErrorData @ outcome shared
Server.new method
Server.voltaic_check method
Server.voltaic_build method
Server.voltaic_fmt method
Server.voltaic_source_map method
Server.voltaic_skeleton method
Server.voltaic_reference method
Server.get_info method
