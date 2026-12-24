# voltaic 2 signature sidecar — generated, do not edit
map_col : Origin -> usize -> usize @ it shared, gen_col_local shared
len : SourceMap -> usize @ it shared
is_empty : SourceMap -> bool @ it shared
origin : SourceMap -> usize -> Option<&Origin> ! none @ it shared, gen_line shared
resolve : SourceMap -> usize -> usize -> Option<(usize, usize)> ! none + async @ it shared, gen_line shared, gen_col shared
synthetic_lines : SourceMap -> Vec<usize> @ it shared
new : impl Into<String> -> Vec<Option<Origin>> -> SourceMap @ source_path shared, origins owned
render_map : &SourceMap -> String @ map shared
escape_path : &str -> String @ path shared
unescape_path : &str -> Option<String> ! none + diverge @ written shared
parse_map : &str -> Result<SourceMap, String> ! fail String + none + diverge @ text shared
sample_origin : Origin
sample_map : SourceMap
sample : SourceMap
VERSION : u32
Origin.span field
Origin.src_line field
Origin.src_col field
Origin.gen_col field
Origin.map_col method
SourceMap.source_path field
SourceMap.origins field
SourceMap.len method
SourceMap.is_empty method
SourceMap.origin method
SourceMap.resolve method
SourceMap.synthetic_lines method
SourceMap.new method
