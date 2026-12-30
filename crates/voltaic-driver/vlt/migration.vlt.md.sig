# voltaic interface 1.0 — generated, do not edit
edition 4.0
ended : &[SqlToken] -> usize -> Result<(), SchemaError> ! fail SchemaError @ ts shared, at shared
optional : &[SqlToken] -> usize -> &[&str] -> usize @ ts shared, at owned, words shared
alter_into : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError + mut column + mut schema @ ts owned, schema owned
alter_type : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError @ ts shared, schema shared
drop_into : &[SqlToken] -> &mut Schema -> Result<(), SchemaError> ! fail SchemaError @ ts shared, schema shared
hash vh1:5598ca30fa1ccf238907cdb80cee6a630146d33a0b7bad3706d6b36ca593de6c alter_into
hash vh1:480d838927993cdadfece03ec6f98c012692df536794e036121788674ad28e10 drop_into
