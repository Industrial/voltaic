# voltaic interface 1.0 — generated, do not edit
edition 4.0
member : Node -> &str -> Option<&Node> ! none @ it shared, name shared
text : Node -> Option<&str> ! none @ it shared
failure : usize -> String -> SchemaError @ line owned, message owned
peek : &Reader -> Option<char> ! none @ r shared
skip : &mut Reader -> () ! mut r + diverge @ r unique
expect : &mut Reader -> char -> Result<(), SchemaError> ! fail SchemaError + none + mut r + diverge @ r unique, wanted shared
parse_json : &str -> Result<Node, SchemaError> ! fail SchemaError + mut r + diverge @ text shared
value : &mut Reader -> Result<Node, SchemaError> ! fail SchemaError + none + mut r + diverge @ r owned
bare : &mut Reader -> String ! mut r + diverge @ r unique
string : &mut Reader -> Result<String, SchemaError> ! fail SchemaError + mut r + diverge @ r unique
unicode : &mut Reader -> usize -> Result<char, SchemaError> ! fail SchemaError + mut r + diverge @ r unique, start shared
object : &mut Reader -> Result<Node, SchemaError> ! fail SchemaError + none + mut r + diverge @ r unique
list : &mut Reader -> Result<Node, SchemaError> ! fail SchemaError + none + mut r + diverge @ r unique
read_json_schema : &str -> Result<Schema, SchemaError> ! fail SchemaError + mut here + mut list + mut nullable + mut r + diverge @ text shared
declare : &str -> &Node -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError + mut here + mut list + mut nullable + mut r + diverge @ name shared, node shared, schema shared
kinds_of : &Node -> Result<(Vec<String>, bool), SchemaError> ! fail SchemaError @ node shared
is_field : &str -> bool @ name shared
column : &str -> &Node -> bool -> &str -> Result<Column, SchemaError> ! fail SchemaError + none + mut here + mut list + mut nullable + mut r + diverge @ field shared, at shared, optional shared, owner shared
json_builtin : &str -> Option<&str> ! none @ key shared
Json.0 field
Node.value field
Node.line field
Node.member method
Node.text method
Reader.chars field
Reader.at field
Reader.line field
Json.Null variant 0
Json.Bool variant 1
Json.Number variant 1
Json.Text variant 1
Json.List variant 1
Json.Object variant 1
hash vh1:1f5c032a6a750e7c17d084d46d04b982171e69d3275de2d83c69481bd2390124 Json
hash vh1:4660a05a758b36e0b34ee1a3457425ba4d4af649856ff51359fd314a4609562b Node
hash vh1:a05156afebcd2765802e50a91e5754ddea480ef3f5ca52233802e82c489a35ef Node::member
hash vh1:e329683fa321595cf2a0b0cd59331e98993fc9a3183bb4b039c01728292d3cbf Node::text
hash vh1:79fbcc7277d7198e71b493ccbf7e0e1641ae4a5a044ada44244c5e4e8bbb87b8 Reader
hash vh1:2725ac371a471e109fd72497050120fc5979ac47650dfeb77051cfdb78722caf parse_json
hash vh1:d1a8055bcf563b7f3282fd4c2e6fa6ee11cf2ecff8a6e7a8703b56b5f5041bea read_json_schema
hash vh1:484efaa75f3528741cea37d7cda0ae8a0c2ba4fa2f3ac9a87f4e39d425ef64cf json_builtin
