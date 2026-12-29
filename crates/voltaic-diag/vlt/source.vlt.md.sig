# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:77fd26a38345dd5e693bb33eb8cbfe0140587e07e5029eb27b5f2d4ae32c9233 Span
hash vh1:be672f882550672868e113f7a7938b3f1909e15f4238bc6994b4594173275619 VERSION
hash vh1:ef1a1974f304e824d375e1f947155d23a468cbe21b7c25800c316f873146ed2b Origin
hash vh1:264c2277313860194a129ffff5482f00c0382a19bdaf97411f24d222df3631f7 Origin::map_col
hash vh1:02ddc3cfa494f6405d97a078758b37c4d1384d60a5096270688ad88746105bec SourceMap
hash vh1:7f856cdc7bf3a2e8e83aa24e18f145cb47a31e5fafc16fd7c2a566041dc2d12e SourceMap::len
hash vh1:50d34f1330752fd230fe66bfcae8d905eb77cc3941bf93510496d261784b260b SourceMap::is_empty
hash vh1:489007e2bdd1182a6b2fe18b57eeab67fbde91b91ef1d0bdec6bee998f923932 SourceMap::origin
hash vh1:62589e20e4c9d8eb2923fde236771475318018690a9b35fc4e2399b032b2b06e SourceMap::resolve
hash vh1:02de3fd7025b5a0bda9f6cbd72585f3a47da8901dd77eee88edebf3706133347 SourceMap::synthetic_lines
hash vh1:7fd59be025cc5a5be90d0b6773ad5afb268bd46567f395a68e7a76c215b74ad6 SourceMap::new
hash vh1:0f0eafa855131c30369c919fefff6d2a92db270e203b48a153e70dbde11f0251 render_map
hash vh1:6789bfa6edd802369331e4da6cfb2c556d5dfa94f6ff425feaa34076cd327e26 parse_map
