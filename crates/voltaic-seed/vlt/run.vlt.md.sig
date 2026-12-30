# voltaic interface 1.0 — generated, do not edit
edition 4.0
run : i32 ! io + mut at + mut failed + mut written + diverge
arguments : Option<(PathBuf, PathBuf)> ! none + io
report : &Compiled -> () ! io @ compiled shared
tidy : &Path -> () ! io @ dir shared
walk : &Path -> &Path -> Vec<(PathBuf, PathBuf)> ! io + mut at + diverge @ src shared, out shared
hash vh1:4e42625d187426be2f67113f3f146bebc83ac686c2fb45bf5c0038f303c1c597 run
hash vh1:6c3fceb6a336c0e1dd6985ac402312d3bc1ee82d65524a4e9e40e86a717e0b89 arguments
hash vh1:03f5f6f65e743552502fd734888e4d539da835c25f97336c9c324da52322d08f report
hash vh1:4979ff36732d74ad2c36b541805d54849fff299fb771ae3d19dc3bcc8757d997 tidy
hash vh1:765e8bee3a9f5987c39fe12c2a7fef0c23d015519d1de548b81f676196053bc8 walk
