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
hash vh1:c9d873a7434d91ae96f0268464fa5f39805849d5abd2b5b67c4ad6afcef727c6 Hatch
hash vh1:5cbe214a2a3e5f892b89e8caf90122267d15cf60cbca71106120b1b4fbdfd6a2 hatch_at
hash vh1:3ac3796c3da230594a529ba499036bfccc505413fdb1b57600e73f6648a6856a slice
hash vh1:7063f893fa5630dbaf62cb6c338d79800a9dd0b9d4419de43cc68e34188e37f5 spanned
hash vh1:86232d78d8ef6a386dcf4bd3d45a7b616bb68771625f7aad0274e11577e1d1cf dedented
hash vh1:20b842ed16a6d84d358fedc87b3b1056eb52242a430a45ab96edb5d9106353a1 item_hatch
hash vh1:438d706cfe933cd51df74c73c481a024042d1f51a88cad23245749b72ae8a32d expr_hatch
hash vh1:47f7cd9635f7a3b273c25f845f0035ba89a7083570b8323520b8ba9486530197 has_comment
hash vh1:78ef1c95054ab66d2bd308212b95a4dd15e7ee6fca20d6dd60325d2e39089fb6 gap_comments
hash vh1:6f883cbb48cc13f33fea3ba4457650958db26cf9528d6479c27d47520867d445 gap_is_plain
hash vh1:b6ae9dce68898dd6717075ffb5a714e7e0ba3e04da715e236980bf9eccdb8da9 shorten
hash vh1:5a5bab6d65eca85562c1bafaca9a292965402affbb8aa49caa0b3ce8443a54ad Forced
hash vh1:3db756594e5df6f8f57baae1fba19d987d02d4ad7961da65ec6c0a7da87ba215 kept_reason
hash vh1:4d9ff2802d8c6a319c7628a07a3a5e1c8e6e7fbe27399e8aaa4396f89c9edc98 idiom_at
hash vh1:025000cd6eae17ba5b34e536e931173f7188b0ae6196b567eedcd0180a10a1c4 plain_range
hash vh1:01893e89f4280ecc98902535123b0992573e8ed65c12b5872be0f933184a2b2e escalate
hash vh1:f8612f5f5f3fad30783e97e2d6b3ba93eca5fb7166330e15bea2341adc40d9dd MARK
hash vh1:8c916dad8f81dc5c52365881de217caa90f7be20fa44adf2d449a559abdf3e33 mark
hash vh1:72c86f7d1df59dafaa1eddbbf437a12c07b18701bb7ca1551fab11d09ab38d83 unmark
hash vh1:8bca619c6ccbf5a994045680f9104e4b7a21d33a0b5e039c96e791448af5340a one_line
hash vh1:7d1ca460adc0880fec0c7be930b41c72f3a15354a402deb6e81c638ee4ea296e rename_word
hash vh1:9bd8a575229aad76e4d2e906808d153745d867cb528efe459fa7c8c29014d17b RESERVED
