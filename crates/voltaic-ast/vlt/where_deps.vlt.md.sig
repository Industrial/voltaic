# voltaic interface 1.0 — generated, do not edit
edition 4.0
where_cycle : &[Stmt] -> Option<Vec<String>> ! none + mut state + diverge @ entries shared
walk : usize -> &[Vec<usize>] -> &mut [u8] -> &mut Vec<usize> -> Option<Vec<usize>> ! none + mut state + diverge @ at shared, graph shared, state unique, path shared
where_edges : &[Stmt] -> Vec<Vec<usize>> @ entries shared
mentions : &Expr -> &[(usize, String)] -> &mut Vec<usize> -> () ! diverge @ e shared, named shared, into shared
operands : &Expr -> Vec<&Expr> @ e shared
hash vh1:eb9e719ebdb685c1409e039105ea299c696983a62d53d5747194e938d7e1a277 where_cycle
hash vh1:8a1d5553ccab4caa8bc7471f3b4d15dda6e6633f6afee97f567a2ad9fc209795 walk
hash vh1:587a5bfb7255342f31b0e85d102fbc5c96f7314821808cfa93fa4d88df39138a where_edges
hash vh1:d09497b0f08c5ef1c8070cb4b8726f7b29f4247ea47510607fdedfe6e50c1324 mentions
hash vh1:ac4ca8936266dcc7efb88b14d7132d91de008b718acfc59c6c7b986854d662a9 operands
