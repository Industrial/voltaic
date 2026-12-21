# voltaic 2 signature sidecar — generated, do not edit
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
