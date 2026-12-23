# voltaic 2 signature sidecar — generated, do not edit
refine_program : &[u8] -> Option<(usize, std::time::Duration, bool)> ! none + io @ bytes shared
emit_program : &[u8] -> () @ bytes shared
lex_source : &[u8] -> () @ bytes shared
parse_program : &[u8] -> () @ bytes shared
roundtrip : &[u8] -> Option<String> ! none @ bytes shared
solve_program : &[u8] -> Option<u32> ! none @ bytes shared
FUZZ_TIMEOUT_MS : u64
