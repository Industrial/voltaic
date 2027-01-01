# voltaic interface 1.0 — generated, do not edit
edition 4.0
run : i32 ! io + mut at + mut failed + mut written + diverge
arguments : Option<(PathBuf, PathBuf)> ! none + io
report : &Compiled -> () ! io @ compiled shared
tidy : &Path -> () ! io @ dir shared
walk : &Path -> &Path -> Vec<(PathBuf, PathBuf)> ! io + mut at + diverge @ src shared, out shared
hash vh1:fea52d130b2185ce0eb760e02687d06777a46612503ed8b0f8afa28cd64bfdbc run
hash vh1:6c3fceb6a336c0e1dd6985ac402312d3bc1ee82d65524a4e9e40e86a717e0b89 arguments
hash vh1:03f5f6f65e743552502fd734888e4d539da835c25f97336c9c324da52322d08f report
hash vh1:4979ff36732d74ad2c36b541805d54849fff299fb771ae3d19dc3bcc8757d997 tidy
hash vh1:7edb585a2b717ad401015ac756224e03081c296cbc465ebe153f644c13829640 walk
