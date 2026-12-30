# voltaic interface 1.0 — generated, do not edit
edition 4.0
manifest_edition : &Path -> Option<String> ! none + io + mut inside @ source shared
metadata_edition : &str -> Option<String> ! none + mut inside @ manifest shared
crate_edition : &Path -> Result<Edition, ParseFailure> ! fail ParseFailure + io + mut inside @ source shared
edition_key : &Path -> String ! io + mut inside @ source shared
parse_at : &Path -> &str -> Result<Program, ParseFailure> ! fail ParseFailure + io + mut inside @ source shared, text shared
hash vh1:a496b8ee8fbf4cb51b6f836935cee615053f157a69aa4c7d26733a1a6f8c74da manifest_edition
hash vh1:387025eae81f5b25e95e4946944a238836453b763c2a1ccbd90324e96f1ca668 metadata_edition
hash vh1:447b9736eb21019cd9c94267199dedf3cf21eeafb314143d856366c9e0423c57 crate_edition
hash vh1:8d4db8c88af7ed75bedda17694255dfce5d2265a364fd56740dc3f4022434581 edition_key
hash vh1:c3f3e937800065e593a6caff08e36aeedc25d15ae6581bca50ff1d146ab492b8 parse_at
