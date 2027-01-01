# voltaic interface 1.0 — generated, do not edit
edition 4.0
where_cycle : &[Stmt] -> Option<Vec<String>> ! none + mut state + diverge @ entries shared
walk : usize -> &[Vec<usize>] -> &mut [u8] -> &mut Vec<usize> -> Option<Vec<usize>> ! none + mut state + diverge @ at shared, graph shared, state unique, path shared
where_edges : &[Stmt] -> Vec<Vec<usize>> @ entries shared
mentions : &Expr -> &[(usize, String)] -> &mut Vec<usize> -> () ! diverge @ e shared, named shared, into shared
operands : &Expr -> Vec<&Expr> @ e shared
hash vh1:d7fc9b286114af9538d2317da6f0fda40f4ce3888499035d0c2c84ab77e02c1a where_cycle
hash vh1:8266dfdcba10f66d93e4bcabd71b7025df6b7d58a9d0e9860eeeb824de73e6ad walk
hash vh1:5d5945f2bdb35520f0bda3916493d6b5296ff9e9add6b5a2a89d03e63fd92a3d where_edges
hash vh1:d09497b0f08c5ef1c8070cb4b8726f7b29f4247ea47510607fdedfe6e50c1324 mentions
hash vh1:ac4ca8936266dcc7efb88b14d7132d91de008b718acfc59c6c7b986854d662a9 operands
