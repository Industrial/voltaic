# voltaic interface 1.0 — generated, do not edit
edition 4.0
run : i32 ! io + mut at + mut failed + mut written + diverge
arguments : Option<(PathBuf, PathBuf)> ! none + io
report : &Compiled -> () ! io @ compiled shared
tidy : &Path -> () ! io @ dir shared
walk : &Path -> &Path -> Vec<(PathBuf, PathBuf)> ! io + mut at + diverge @ src shared, out shared
hash vh1:a471343b4395caa67479a0e4ee1c371ae2c53b3c5f74c029dc9a812de079999d run
hash vh1:8b9af72ebfea1e498bf02e1c3f6aa52fb826aba2264b42e6517c84ce68c76725 arguments
hash vh1:03f5f6f65e743552502fd734888e4d539da835c25f97336c9c324da52322d08f report
hash vh1:4979ff36732d74ad2c36b541805d54849fff299fb771ae3d19dc3bcc8757d997 tidy
hash vh1:765e8bee3a9f5987c39fe12c2a7fef0c23d015519d1de548b81f676196053bc8 walk
