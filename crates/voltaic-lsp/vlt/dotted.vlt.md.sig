# voltaic interface 1.0 — generated, do not edit
edition 4.0
segments_at : &str -> usize -> Option<(Vec<(String, (usize, usize))>, usize)> ! none + mut end + mut start + diverge @ source shared, offset shared
word_start : &str -> usize -> &str -> Option<usize> ! none + diverge @ source shared, offset shared, word shared
word_from : &str -> &str -> usize -> usize -> Option<usize> ! none + diverge @ source owned, word owned, at owned, high owned
before_is_word : &str -> usize -> bool @ source shared, at shared
step_back : &str -> usize -> Option<(String, (usize, usize))> ! none @ source shared, start shared
segment_before : &str -> Option<(String, (usize, usize))> ! none @ rest shared
step_on : &str -> usize -> Option<(String, (usize, usize))> ! none @ source shared, end owned
segment_after : &str -> usize -> usize -> Option<(String, (usize, usize))> ! none @ tail shared, end shared, skip shared
is_word : char -> bool @ c shared
item_at : &[Item] -> &[(String, (usize, usize))] -> usize -> Option<&Item> ! none + diverge @ items owned, chain owned, index owned
item_from : &[Item] -> Option<String> -> &[(String, (usize, usize))] -> usize -> usize -> Option<&Item> ! none + diverge @ list shared, owner shared, chain shared, index shared, at shared
owned_by : &Item -> &str -> &str -> bool @ __vlt_a0 shared, owner shared, name shared
dotted_definition : &[Item] -> &str -> usize -> Option<(usize, usize)> ! none + mut end + mut start + diverge @ items shared, source shared, offset shared
dotted_hover : &[Item] -> &str -> usize -> Option<Hover> ! none + mut end + mut start + diverge @ items shared, source shared, offset shared
hovering : &str -> (usize, usize) -> String -> Hover @ source owned, segment owned, body owned
hash vh1:0e004280079ee5078b905927b1a8131bb6c7dd9b4d8bd9742ad8a4d4445ee8a7 Chain
hash vh1:428a76b6cb8798614f7aebcacd5b6bb5b8265d36bf22d574fc4a5f6235a0544f segments_at
hash vh1:c3414f28609ac711013c64731093ab20b316b5a087fee855a72d085d5eafba17 item_at
hash vh1:37dc5ba989059463a52d50a40cc8428b407fbddc1effc65ec787735814782ef3 dotted_definition
hash vh1:3aac9d2bc2f5d0205101426404e97591df06b9743ee2a6147c4981e7beedec4e dotted_hover
