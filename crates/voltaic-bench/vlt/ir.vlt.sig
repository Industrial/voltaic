# voltaic 2 signature sidecar — generated, do not edit
function_ir : &str -> &str -> &Path -> Option<String> ! none + io + mut inside + mut rest + diverge @ source shared, name shared, scratch shared
module_ir : &str -> &str -> &Path -> Option<String> ! none + io + mut inside + mut rest + diverge @ source shared, name shared, scratch shared
function_asm : &str -> &str -> &Path -> Option<String> ! none + io + mut inside + mut rest + diverge @ source shared, name shared, scratch shared
compiled : &str -> &str -> &Path -> &str -> &str -> Option<String> ! none + io @ source shared, name shared, scratch shared, emit shared, extension shared
listing_of : &str -> &str -> String ! mut inside @ text shared, name shared
strip_asm_comment : &str -> &str @ line owned
labels_renamed : &str -> String ! mut rest + diverge @ listing owned
renamed_after : &str -> &str -> String ! mut rest + diverge @ listing shared, prefix shared
alpha_renamed : &str -> String ! mut rest + diverge @ body shared
body_of : &str -> &str -> String ! mut inside @ text shared, name shared
bodies_of : &str -> String ! mut inside @ text shared
mark_target : &str -> &str -> String @ source shared, name shared
strip_debug : &str -> &str @ line owned
