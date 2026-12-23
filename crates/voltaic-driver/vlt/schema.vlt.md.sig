# voltaic 2 signature sidecar — generated, do not edit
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
