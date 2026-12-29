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
hash vh1:14635d74270f3ebecc4b29ecf51043cec6519065a8d1bc094fbdde0c72980445 pattern_text
hash vh1:aa8ed2e67c063bde620505349274d6f9ca6f991c9ecc75b4606b31d604824387 binary_of
hash vh1:47e36f02637034fb10adc81887798e28ae4aeb3738c917b2f4c83406bef68974 field_lets
hash vh1:626dac07561771409d67592f65f5535f004c0346d5f8d0aa3b01ff4715f84345 arm_pattern_text
hash vh1:a7e1f25bb2de39bf78aebe4f85a5c181ae16805dee121c557c9eea30406e3c2e RUST_MAX_WIDTH
hash vh1:5b6172af44a327fedb4511cc92133317f7802ac69e9966645742542faaf80a26 RUST_ARRAY_WIDTH
hash vh1:8c128ab067189b72a7f99496b28558f0a2a485ec6ee3f131b4a0db77ce93e331 expanded
hash vh1:5b2f5f8f8b62f070aa2bb76f08663e355d2248fee37ad17e7ebe08f5db4d8879 rebuilt
hash vh1:e40fb29ffa0ac7563088a739fc71ff8cdfd3dc4b542585537ebce2d3410a8dd5 substituted
hash vh1:65ce490822689f049b53e9a7016290abbcc85cbf46fa3ace15fce4bf5eeb1731 SynonymScope
hash vh1:eb67e64a09c01e075f494639be43470f853e8179ff2cbd9cc478b85396516a9d SynonymScope::enter
hash vh1:2c723e9e4f85bf429aaf5a22bb4b26e43a045a37b6ac59421913612b6b966f88 SynonymScope::lookup
hash vh1:d13a87a18e5f6e05af61c61d9c251b2b32fc754ab06e4281f31b8c2bb4a2ecca SynonymTable
hash vh1:34ba9c901cbe77f04796bd399e12e41c1fbf38900c53c2d7b4c5509018fbc383 SynonymTable::get
hash vh1:29dbeeff0c50453f1aba69337531b676483d6e0c6ac1ecc1c4f190983903243e SynonymTable::from_items
hash vh1:9c1e840674e78372bca7f99153920f88158284517be15804407380ae33a4568a PhantomScope
hash vh1:2249ef7e26db6b931a4e09e44f8d9bfcb7b17eeb7ddd573d47391ef6bfe16eb1 PhantomScope::enter
hash vh1:62c48147335f5039409db3b50854f3a6a1377a28e30ed74a1baab72b1be4abb4 PhantomScope::fields_of
hash vh1:e757ee9e3e25d9c31b0a50c2bf30c2aafef84d318a94bb6ef1fed6a02489398a PhantomTable
hash vh1:89c3de4245e97e73ce688eb2dff612788ff1b635493b10f9784f4e253cd7a039 PhantomTable::markers_of
hash vh1:c003172df5482efe221a6823c33f779612809beb7bed3fc701837bb59a97a5ea PhantomTable::from_items
hash vh1:7e86b44c4c7453f2851d0fcaaef78b32c9cabe090458290734f54532052396de phantom_fields
