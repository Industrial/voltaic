# voltaic interface 1.0 — generated, do not edit
edition 4.0
hatch_at : proc_macro2::Span -> &str -> &str -> Hatch @ span shared, what shared, reason shared
slice : &str -> usize -> usize -> String @ source shared, from shared, to shared
spanned : &str -> proc_macro2::Span -> String @ source shared, span shared
dedented : &str -> Vec<String> ! mut least @ text shared
item_hatch : &str -> String ! mut least @ text owned
expr_hatch : &str -> usize -> String ! mut least @ text shared, indent shared
has_comment : &str -> bool ! mut found + mut i + mut quoted + diverge @ text shared
gap_comments : &str -> usize -> Vec<String> @ text shared, indent shared
gap_is_plain : &str -> bool @ text shared
shorten : &impl std::fmt::Display -> String @ shown shared
kept_reason : &Forced -> usize -> Option<&str> ! none @ forced shared, start shared
idiom_at : &Forced -> usize -> bool @ forced shared, start shared
respell_at : &Forced -> usize -> bool @ forced shared, start shared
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
Forced.apart field
hash vh1:b11d528e28b262a7c5f9310bc31f4d6bca6633bfeb4580a69c0596429f9ce10d Hatch
hash vh1:c68b52a04ce0f33cfb1a807570e2dcd60410500d72ca319ff55c278f126ffade hatch_at
hash vh1:3ac3796c3da230594a529ba499036bfccc505413fdb1b57600e73f6648a6856a slice
hash vh1:7063f893fa5630dbaf62cb6c338d79800a9dd0b9d4419de43cc68e34188e37f5 spanned
hash vh1:86232d78d8ef6a386dcf4bd3d45a7b616bb68771625f7aad0274e11577e1d1cf dedented
hash vh1:20b842ed16a6d84d358fedc87b3b1056eb52242a430a45ab96edb5d9106353a1 item_hatch
hash vh1:438d706cfe933cd51df74c73c481a024042d1f51a88cad23245749b72ae8a32d expr_hatch
hash vh1:180df506ea8c461db289a5d8636502570513d614ff1e1219543b09eaaa93ce94 has_comment
hash vh1:78ef1c95054ab66d2bd308212b95a4dd15e7ee6fca20d6dd60325d2e39089fb6 gap_comments
hash vh1:42ddddfd07c483e9544e06ee522ce97be8f1f34fb0842150388a4549da5dc67d gap_is_plain
hash vh1:b6ae9dce68898dd6717075ffb5a714e7e0ba3e04da715e236980bf9eccdb8da9 shorten
hash vh1:b9db70083ae3087ebfcec67c53bc503d47d10eebedafcdfa3a9e28f5ec47c298 Forced
hash vh1:dfb191f8e810ecff14838994b7991f15cf6726a58ddd0e60be220f94fe81eec4 kept_reason
hash vh1:03e70f7ed2e8c95fb50229fc0d6c062727e9f2f1aea4de1a9d9a40f0ac1ac253 idiom_at
hash vh1:e1d37ef3aeaf26818f1a64e673fd74785da7b69e636eff20e951f4fd5ee41011 respell_at
hash vh1:e79413b3c8bf3c6d9c65c589e4cf364b7dc84b2f911e6233e99d7ad65754775c plain_range
hash vh1:f592e928555445bc0d6837203ceefa5ade1353d16c0e457992ebf224f429e13c escalate
hash vh1:f8612f5f5f3fad30783e97e2d6b3ba93eca5fb7166330e15bea2341adc40d9dd MARK
hash vh1:8c916dad8f81dc5c52365881de217caa90f7be20fa44adf2d449a559abdf3e33 mark
hash vh1:72c86f7d1df59dafaa1eddbbf437a12c07b18701bb7ca1551fab11d09ab38d83 unmark
hash vh1:8bca619c6ccbf5a994045680f9104e4b7a21d33a0b5e039c96e791448af5340a one_line
hash vh1:6acae4859cc47d57cf7e6046f7251f6f1ff370e2c6b90564c0717229b1c9bf05 rename_word
hash vh1:9bd8a575229aad76e4d2e906808d153745d867cb528efe459fa7c8c29014d17b RESERVED
