# voltaic interface 1.0 — generated, do not edit
edition 4.0
refine_program : &[u8] -> Option<(usize, std::time::Duration, bool)> ! none + io @ bytes shared
emit_program : &[u8] -> () @ bytes shared
lex_source : &[u8] -> () @ bytes shared
parse_program : &[u8] -> () @ bytes shared
roundtrip : &[u8] -> Option<String> ! none @ bytes shared
solve_program : &[u8] -> Option<u32> ! none @ bytes shared
FUZZ_TIMEOUT_MS : u64
hash vh1:f688652355e54b494c579d3f99925c260476fa599a621a9d3a07e0165e1fc104 FUZZ_TIMEOUT_MS
hash vh1:0865dcdfe8dd4b5a315841df2155d76c27c7bc701c8e5557e28b235787f60296 refine_program
hash vh1:c1b143b1d6c4e0006a860596ef0d4dd7e93dacc0c6464e00d049b8dedc6edd11 emit_program
hash vh1:27a3a2fb852ae0b9fb851e78e9d6343dd6bb37939533ec7eeb7837cc8ef1bf3f lex_source
hash vh1:28049eeeb1847b97e6386e956b81dd0da747408fb49949fdab2463dcd74ab6fb parse_program
hash vh1:b447af94efa25eefff0dbcd0f713b070b6bdb93cfa6c98b54636e153b6578571 roundtrip
hash vh1:a16ec18c24f3605090512b531cc92755c8b92b8b483bee775cc74d61c4a974ab solve_program
