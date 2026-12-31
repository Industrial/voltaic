# voltaic interface 1.0 — generated, do not edit
edition 4.0
pattern_text : &Pattern -> String ! mut body + diverge @ pattern shared
binary_of : &Pattern -> Option<BinaryLowering> ! none + mut body + diverge @ pattern shared
field_lets : &Pattern -> Vec<String> ! mut body + diverge @ pattern shared
arm_pattern_text : &Pattern -> usize -> usize -> String ! mut body + diverge @ pattern shared, indent shared, after shared
expanded : &Pattern -> usize -> Pattern ! mut body + diverge @ pattern owned, depth owned
rebuilt : &Pattern -> usize -> Pattern ! mut body + diverge @ pattern shared, depth shared
substituted_field : &BitField -> &str -> &Pattern -> BitField ! diverge @ field shared, param owned, actual owned
substituted_tail : &Pattern -> &str -> &Pattern -> Pattern @ tail shared, param shared, actual shared
substituted : &Pattern -> &str -> &Pattern -> Pattern ! diverge @ body shared, param owned, actual owned
enter : SynonymTable -> SynonymScope @ table shared
lookup : &str -> Option<voltaic_ast::PatternSynonym> ! none @ name shared
drop : SynonymScope -> () @ it unique
get : SynonymTable -> &str -> Option<PatternSynonym> ! none @ it shared, name shared
from_items : &[Item] -> SynonymTable ! diverge @ items shared
enter : PhantomTable -> PhantomScope @ table shared
fields_of : &str -> Vec<String> @ path shared
drop : PhantomScope -> () @ it unique
markers_of : PhantomTable -> &str -> Vec<String> @ it shared, name shared
gather : PhantomTable -> &[Item] -> () ! diverge @ it unique, items shared
from_items : &[Item] -> PhantomTable ! diverge @ items shared
phantom_fields : &DataDecl -> Vec<String> @ decl shared
RUST_MAX_WIDTH : usize
RUST_ARRAY_WIDTH : usize
SynonymScope.previous field
SynonymScope.enter method
SynonymScope.lookup method
SynonymScope.drop method
SynonymTable.by_name field
SynonymTable.get method
SynonymTable.from_items method
PhantomScope.previous field
PhantomScope.enter method
PhantomScope.fields_of method
PhantomScope.drop method
PhantomTable.by_name field
PhantomTable.markers_of method
PhantomTable.gather method
PhantomTable.from_items method
instance Drop SynonymScope
instance Drop PhantomScope
hash vh1:1d76c6495d2b0cacf13b9dcbb82724068a528506be4d5fc11b9a76fdebb994ee pattern_text
hash vh1:e181440e76f8ecb605051f0868adc1e2a62e23d5f10e4379278b877282f5a346 binary_of
hash vh1:7a77c41161f9bdc93f187ea98bc1cee4c30869c646f8bbcb2d453401d6bf85ec field_lets
hash vh1:08d9c4171af0459b769926e423361d38c3e5391a2d6e0f47f477b7340ff8cf52 arm_pattern_text
hash vh1:a7e1f25bb2de39bf78aebe4f85a5c181ae16805dee121c557c9eea30406e3c2e RUST_MAX_WIDTH
hash vh1:5b6172af44a327fedb4511cc92133317f7802ac69e9966645742542faaf80a26 RUST_ARRAY_WIDTH
hash vh1:a6a383d0b751cd9d463b648dcead140a47c5c1f3fe7ca10040657267a85fc5d9 expanded
hash vh1:b559b2b54e28b9b7b0c3b938d6d10a437862b03e43ddf1f48c12db4ccd067c64 rebuilt
hash vh1:04513c6b4badbf524070cc8920a8295c233b8024a0dac4279b13fe446aa8fbca substituted
hash vh1:65ce490822689f049b53e9a7016290abbcc85cbf46fa3ace15fce4bf5eeb1731 SynonymScope
hash vh1:eb67e64a09c01e075f494639be43470f853e8179ff2cbd9cc478b85396516a9d SynonymScope::enter
hash vh1:2c723e9e4f85bf429aaf5a22bb4b26e43a045a37b6ac59421913612b6b966f88 SynonymScope::lookup
hash vh1:d13a87a18e5f6e05af61c61d9c251b2b32fc754ab06e4281f31b8c2bb4a2ecca SynonymTable
hash vh1:34ba9c901cbe77f04796bd399e12e41c1fbf38900c53c2d7b4c5509018fbc383 SynonymTable::get
hash vh1:9504c14f24df30592cd4997cc2537701e7db115b8ae98e200bde9ffe2251cdb9 SynonymTable::from_items
hash vh1:9c1e840674e78372bca7f99153920f88158284517be15804407380ae33a4568a PhantomScope
hash vh1:2249ef7e26db6b931a4e09e44f8d9bfcb7b17eeb7ddd573d47391ef6bfe16eb1 PhantomScope::enter
hash vh1:62c48147335f5039409db3b50854f3a6a1377a28e30ed74a1baab72b1be4abb4 PhantomScope::fields_of
hash vh1:e757ee9e3e25d9c31b0a50c2bf30c2aafef84d318a94bb6ef1fed6a02489398a PhantomTable
hash vh1:89c3de4245e97e73ce688eb2dff612788ff1b635493b10f9784f4e253cd7a039 PhantomTable::markers_of
hash vh1:cca835b8e5bc73bd8366afac235ff8f2c1928208f5d4799f48ec7ee683d1a6a6 PhantomTable::from_items
hash vh1:7e86b44c4c7453f2851d0fcaaef78b32c9cabe090458290734f54532052396de phantom_fields
