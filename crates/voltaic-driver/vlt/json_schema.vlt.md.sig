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
hash vh1:1aa3e797cc10f1668e128dee8bd465dc4ddc228651e9545c96522b065443a0a3 Node::member
hash vh1:2469d37d2bc0b61a19ee1f702c64011b6bcb0be7b4e15292d7074928f08172fd Node::text
hash vh1:79fbcc7277d7198e71b493ccbf7e0e1641ae4a5a044ada44244c5e4e8bbb87b8 Reader
hash vh1:bf258fbdc01b36c8ba2531cb61cdfab65953bc699ab4972cc51847528097b21c parse_json
hash vh1:1fbab0fe912434d0102ff0776b067dc3121fe798da96665af9a87e9d60f635ba read_json_schema
hash vh1:1118fc8d90888e9a632510389361687cae31147a36fe40addbf2c00968f82ab0 json_builtin
