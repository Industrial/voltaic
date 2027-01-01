# voltaic interface 1.0 — generated, do not edit
edition 4.0
refine_program : &[u8] -> Option<(usize, std::time::Duration, bool)> ! none + io @ bytes shared
emit_program : &[u8] -> () @ bytes shared
lex_source : &[u8] -> () @ bytes shared
parse_program : &[u8] -> () @ bytes shared
roundtrip : &[u8] -> Option<String> ! none @ bytes shared
solve_program : &[u8] -> Option<u32> ! none @ bytes shared
FUZZ_TIMEOUT_MS : u64
hash vh1:952588be9c533f3396417373a3d47d43fc5979c6180341a98ec89ac12a655c27 FUZZ_TIMEOUT_MS
hash vh1:cf173c00d4cfec8717a58bf76e97ae175264f829df1d6268b9dae19911e13b7c refine_program
hash vh1:c4d6f4c33e95a2578c8201fbb449df49902f95e449fe818bcc0a97aab5c1d1f8 emit_program
hash vh1:a40f40b874f93fa6fc16d5cdd46bb7cd565cc232cbbbe143d8589e80e27f6554 lex_source
hash vh1:8ac85b75a6b4e5725f733bbe917ae921c366c136e80c62431242cd79fbd95ff2 parse_program
hash vh1:c5b707e9e1143970c4bc76ca3cc01fe2574ec72f90479f15125bbe9a6c8642e3 roundtrip
hash vh1:9de455e39c0038c5ee6bcaaf68efc0782a5b9c96cdde0c42cd143922fb4d3d1c solve_program
