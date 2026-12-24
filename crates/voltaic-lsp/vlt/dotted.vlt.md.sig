# voltaic 2 signature sidecar — generated, do not edit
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
