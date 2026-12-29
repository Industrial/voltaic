# voltaic interface 1.0 — generated, do not edit
edition 4.0
ended : &[SqlToken] -> usize -> Result<(), SchemaError> ! fail SchemaError @ ts shared, at shared
optional : &[SqlToken] -> usize -> &[&str] -> usize @ ts shared, at owned, words shared
alter_into : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError + mut column + mut schema @ ts owned, schema owned
alter_type : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError @ ts shared, schema shared
drop_into : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError @ ts shared, schema shared
hash vh1:ca5797696b8b4efbf0ce8efbaec770fd9dd9d899b139e956796ec132f19f9c5f alter_into
hash vh1:393b790ef6e9dd8e8c083dff9a1b44d942011d89669b2f1479c32f8433bc8336 drop_into
