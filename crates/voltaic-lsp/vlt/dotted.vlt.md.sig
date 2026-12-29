# voltaic interface 1.0 — generated, do not edit
edition 4.0
segments_at : &str -> usize -> Option<(Vec<(String, (usize, usize))>, usize)> ! none + mut at + mut end + mut start + diverge @ source shared, offset shared
word_start : &str -> usize -> &str -> Option<usize> ! none + mut at + diverge @ source shared, offset shared, word shared
before_is_word : &str -> usize -> bool @ source shared, at shared
step_back : &str -> usize -> Option<(String, (usize, usize))> ! none @ source shared, start shared
step_on : &str -> usize -> Option<(String, (usize, usize))> ! none @ source shared, end shared
is_word : char -> bool @ c shared
item_at : &[Item] -> &[(String, (usize, usize))] -> usize -> Option<&Item> ! none + mut at + mut list + mut owner + diverge @ items shared, chain shared, index shared
owned_by : &Item -> &str -> &str -> bool @ __vlt_a0 shared, owner shared, name shared
dotted_definition : &[Item] -> &str -> usize -> Option<(usize, usize)> ! none + mut at + mut end + mut list + mut owner + mut start + diverge @ items shared, source shared, offset shared
dotted_hover : &[Item] -> &str -> usize -> Option<Hover> ! none + mut at + mut end + mut list + mut owner + mut start + diverge @ items shared, source owned, offset shared
hash vh1:0e004280079ee5078b905927b1a8131bb6c7dd9b4d8bd9742ad8a4d4445ee8a7 Chain
hash vh1:2a55b3a8d43b1a069b0be182b5efeaca8101f56b1a3ed590df5729199dd92e76 segments_at
hash vh1:011454a15e4dc54194d76d62638945a19e457ccbf81b21187634175e02dfb27d item_at
hash vh1:76ce69a0c6e3a063a74bc3f8a3fc7566a2a796bda61d0231879bc1be52669948 dotted_definition
hash vh1:4e239025fa8f17797649f8a19bb34226b871e8eea1ab86a45dfa6441ebc95176 dotted_hover
