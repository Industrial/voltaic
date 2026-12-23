# voltaic 2 signature sidecar — generated, do not edit
ended : &[SqlToken] -> usize -> Result<(), SchemaError> ! fail SchemaError @ ts shared, at shared
optional : &[SqlToken] -> usize -> &[&str] -> usize @ ts shared, at owned, words shared
alter_into : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError + mut column + mut schema @ ts owned, schema owned
alter_type : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError @ ts shared, schema shared
drop_into : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError @ ts shared, schema shared
