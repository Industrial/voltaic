# voltaic 2 signature sidecar — generated, do not edit
fallible_in : &Path -> &str -> Vec<(String, u8)> ! io + diverge @ dir shared, head shared
written_shape : &str -> u8 @ text shared
gather : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, into shared
