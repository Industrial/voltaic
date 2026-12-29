# voltaic interface 1.0 — generated, do not edit
edition 4.0
refine_program : &[u8] -> Option<(usize, std::time::Duration, bool)> ! none + io @ bytes shared
emit_program : &[u8] -> () @ bytes shared
lex_source : &[u8] -> () @ bytes shared
parse_program : &[u8] -> () @ bytes shared
roundtrip : &[u8] -> Option<String> ! none @ bytes shared
solve_program : &[u8] -> Option<u32> ! none @ bytes shared
FUZZ_TIMEOUT_MS : u64
hash vh1:03c13ae29e836d60e4832bf50c583267795239da5855decff12368e6ac4b339e FUZZ_TIMEOUT_MS
hash vh1:7e10ad08fd37e17bf594c55577292c83f407c7c56c056638a4b11436dc338713 refine_program
hash vh1:0a69a774caa59007d6769a37c1e9c34af261f082503d9621755dae6f9f6778ac emit_program
hash vh1:a40f40b874f93fa6fc16d5cdd46bb7cd565cc232cbbbe143d8589e80e27f6554 lex_source
hash vh1:8ac85b75a6b4e5725f733bbe917ae921c366c136e80c62431242cd79fbd95ff2 parse_program
hash vh1:39054fa442106ad0ff09f044bcaff8dfb91147274e5bc18500f2429ee310ff23 roundtrip
hash vh1:9de455e39c0038c5ee6bcaaf68efc0782a5b9c96cdde0c42cd143922fb4d3d1c solve_program
