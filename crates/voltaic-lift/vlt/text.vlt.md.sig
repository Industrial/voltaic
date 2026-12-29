# voltaic interface 1.0 — generated, do not edit
edition 4.0
hatch_at : proc_macro2::Span -> &str -> &str -> Hatch @ span shared, what shared, reason shared
slice : &str -> usize -> usize -> String @ source shared, from shared, to shared
spanned : &str -> proc_macro2::Span -> String @ source shared, span shared
dedented : &str -> Vec<String> ! mut least @ text shared
item_hatch : &str -> String ! mut least @ text owned
expr_hatch : &str -> usize -> String ! mut least @ text shared, indent shared
has_comment : &str -> bool ! mut i + mut quoted + diverge @ text shared
gap_comments : &str -> usize -> Vec<String> @ text shared, indent shared
gap_is_plain : &str -> bool @ text shared
shorten : &impl std::fmt::Display -> String @ shown shared
kept_reason : &Forced -> usize -> Option<&str> ! none @ forced shared, start shared
idiom_at : &Forced -> usize -> bool @ forced shared, start shared
plain_range : &mut Forced -> usize -> usize -> bool @ forced shared, from owned, to owned
escalate : &mut Forced -> usize -> bool -> bool @ forced shared, start shared, broken shared
mark : Vec<String> -> usize -> Vec<String> @ lines shared, start shared
unmark : &[String] -> usize -> (String, Vec<(usize, usize, usize)>) @ lines shared, base shared
one_line : &str -> String @ text shared
rename_word : &str -> &str -> &str -> String ! diverge @ text shared, from shared, to shared
MARK : char
RESERVED : &str
Hatch.line field
Hatch.column field
Hatch.what field
Hatch.reason field
Forced.idiomatic field
Forced.literal field
Forced.plain field
Forced.differ field
Forced.broken field
hash vh1:b11d528e28b262a7c5f9310bc31f4d6bca6633bfeb4580a69c0596429f9ce10d Hatch
hash vh1:c68b52a04ce0f33cfb1a807570e2dcd60410500d72ca319ff55c278f126ffade hatch_at
hash vh1:3ac3796c3da230594a529ba499036bfccc505413fdb1b57600e73f6648a6856a slice
hash vh1:4aeb520851a4ee879899bb1c3704be7704fc1b034638e31fd697904394ad21f7 spanned
hash vh1:28bf1d7b0f7c3eea721cfc8e58dd3b56535eeb7fe115b1b11607bb8f4e6d6782 dedented
hash vh1:c257d1945c538997961ebf96ea47596a416e1b15e55311606785684cfd192a2b item_hatch
hash vh1:48dce7c05e6969d12caf26ebeb1ff452475cdee64ef5d0505e71fa9cdaa76836 expr_hatch
hash vh1:33464b43ed0cf1c0b01fe5107d99c480222298a1bc8e858753ddead02c1ef0f5 has_comment
hash vh1:e820472d2ca1fbaada4a49e5b358fa5e4e03613aab83a90b9db7ac5328089c6e gap_comments
hash vh1:6f883cbb48cc13f33fea3ba4457650958db26cf9528d6479c27d47520867d445 gap_is_plain
hash vh1:32101ac2a9447e364190bf8c9c60fc5121a303472482e3e0c575fc87471e5b54 shorten
hash vh1:5a5bab6d65eca85562c1bafaca9a292965402affbb8aa49caa0b3ce8443a54ad Forced
hash vh1:3db756594e5df6f8f57baae1fba19d987d02d4ad7961da65ec6c0a7da87ba215 kept_reason
hash vh1:4d9ff2802d8c6a319c7628a07a3a5e1c8e6e7fbe27399e8aaa4396f89c9edc98 idiom_at
hash vh1:025000cd6eae17ba5b34e536e931173f7188b0ae6196b567eedcd0180a10a1c4 plain_range
hash vh1:01893e89f4280ecc98902535123b0992573e8ed65c12b5872be0f933184a2b2e escalate
hash vh1:6416a8091b5f4e6542f5dc4c922d2fffd923a6831a77de4a94ca2429199fa35a MARK
hash vh1:f9daf4e79ef2c3438ef99c058152b87244f8c09fdab040d89451d3bc6fe8cdd5 mark
hash vh1:76d3740bff89ad546c610b6edbfd71527d1028c6af8e3c8c14bf25bd24a35104 unmark
hash vh1:8bca619c6ccbf5a994045680f9104e4b7a21d33a0b5e039c96e791448af5340a one_line
hash vh1:7623795293454dee48b1191e7a1d68e0ca05ea3b4bd9d6b05d0717d59e8365cb rename_word
hash vh1:bab6d86933d5abfa48bf516edcbcbb6aa0f2b4c7fd3e59171d11516e886a5b74 RESERVED
