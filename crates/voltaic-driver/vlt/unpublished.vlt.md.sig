# voltaic interface 1.0 — generated, do not edit
edition 4.0
fallible_in : &Path -> &str -> Vec<(String, u8)> ! io + diverge @ dir shared, head shared
written_shape : &str -> u8 @ text shared
gather : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, into shared
hash vh1:ae5804fde7d34426341c6ca4dd618a716222c63c0fda5da28f19dfb360100d5c fallible_in
hash vh1:a7fe49ed1a5c1561dd274f3ba18dc47ccd13caa6fe87a6a9ff5852b1a7344b78 written_shape
