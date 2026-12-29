# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_schema : &str -> Result<Schema, SchemaError> ! fail SchemaError + mut array + mut at + mut column + mut depth + mut i + mut line + mut nullable + mut start + diverge @ text shared
failure : usize -> String -> SchemaError @ line owned, message owned
sql_tokens : &str -> Result<Vec<SqlToken>, SchemaError> ! fail SchemaError + mut i + mut line + diverge @ text shared
is_word : &[SqlToken] -> usize -> &str -> bool @ ts shared, at shared, expected shared
line_at : &[SqlToken] -> usize -> usize @ ts shared, at shared
statement_into : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError + mut array + mut at + mut column + mut depth + mut nullable + mut start + diverge @ ts owned, schema owned
identifier : &[SqlToken] -> usize -> &str -> Result<String, SchemaError> ! fail SchemaError @ ts shared, at shared, what shared
table_of : &[SqlToken] -> Result<Table, SchemaError> ! fail SchemaError + mut array + mut at + mut column + mut depth + mut nullable + mut start + diverge @ ts shared
top_level : &[SqlToken] -> Vec<&[SqlToken]> ! mut depth + mut start @ ts shared
key_names : &[SqlToken] -> Result<Vec<String>, SchemaError> ! fail SchemaError + mut depth + mut start @ part shared
column_of : &[SqlToken] -> Result<Column, SchemaError> ! fail SchemaError + mut array + mut at + mut depth + mut nullable + diverge @ part shared
skip_group : &[SqlToken] -> usize -> usize ! mut at + mut depth + diverge @ part shared, from shared
enum_of : &[SqlToken] -> Result<Enumeration, SchemaError> ! fail SchemaError + mut depth + mut start @ ts shared
pascal : &str -> String ! mut upper @ name shared
builtin : &str -> Option<&str> ! none @ __vlt_a0 shared
canonical : &str -> String @ ty shared
Column.name field
Column.ty field
Column.nullable field
Column.line field
Column.list field
Column.refers field
Table.name field
Table.columns field
Table.line field
Enumeration.name field
Enumeration.labels field
Enumeration.line field
Schema.tables field
Schema.enums field
SchemaError.line field
SchemaError.message field
SqlToken.text field
SqlToken.line field
SqlToken.quoted field
hash vh1:cc20758a5da6e5f8c31e79f241fc8343c77bc895ecb95846be40a8712fe09757 Column
hash vh1:bc5128ebd904eb9692d5bb780f6557537e3aa509247ab4119556086e994677f9 Table
hash vh1:a3dbcb5312f8d95d0c4e0578f30ca0634624259b27cb0b5f6bce1437762d810f Enumeration
hash vh1:201d31a44de7c2393019dedd8d778660109b76f879f57e9f502b821bf4b78048 Schema
hash vh1:b70071afcbecfd3129e6a09d2ed993afeddf12208c2e61f9940c5380b43c3c66 SchemaError
hash vh1:007eedb7530fc93f76122ec9ffbb0891b4ebae9c3d463706a68118f98eda4216 SqlToken
hash vh1:edd45c4d9beaa20a22fc19b9ea3d8dac3edf391f3f556c18113a58e55396de88 parse_schema
hash vh1:45238f60d2172cd7ff6c3366f4d924e4f004b193e0067ec80d900b2f9d29befe failure
hash vh1:cb4a2783e1879c647a96ef7129752918ca44b6d136c970344997277377e55395 sql_tokens
hash vh1:1fc45f8db2299b34f0708004744b7164281ff8d761136b40463e28cab69a332d is_word
hash vh1:d15bb6f61a05e7d4b349a23349f050932c78006f38311db56c820d35f1617af7 identifier
hash vh1:cc0b02798ee490ded6e08bfc908b46689a5670f70341890026e0187d4d8c3dfa top_level
hash vh1:f6b5131e6f39ce0ca6684b80110e55adeebaeed05b3c4c746f096a5064192cc5 column_of
hash vh1:d5a01cd13e9bc3c590939c06a513d7024788a88a9dedcd3d3a25d03210ed22af pascal
hash vh1:c93abfce2e8e53b270f1555e71af9c3b887b5b7cf163a04304533d6db7873be4 builtin
hash vh1:68102f414855dc045e6ff7c9b420fca3d9b4de7856b211c193d175ab15608423 canonical
