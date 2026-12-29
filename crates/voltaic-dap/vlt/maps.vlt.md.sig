# voltaic interface 1.0 — generated, do not edit
edition 4.0
placed : Mapped -> usize -> Option<(usize, usize)> ! none + mut best @ it shared, line shared
line_of : Mapped -> usize -> Option<usize> ! none + mut n + diverge @ it shared, generated_line shared
lines_between : Mapped -> usize -> usize -> Vec<usize> @ it shared, first shared, last shared
add_root : Maps -> &Path -> () ! io @ it unique, root shared
for_source : Maps -> &Path -> Option<Mapped> ! none + io + mut best + diverge @ it unique, path shared
for_generated : Maps -> &Path -> Option<Mapped> ! none + io @ it unique, path shared
load_generated : Maps -> &Path -> Option<Mapped> ! none + io @ it shared, path shared
resolve : Maps -> &Path -> &Path -> PathBuf ! io @ it shared, written owned, base shared
find_source : Maps -> &Path -> Option<PathBuf> ! none + io + mut best + diverge @ it shared, wanted shared
new : Maps
load : &Path -> &Path -> Option<Mapped> ! none + io @ map_path shared, source shared
describes : &Path -> &Path -> bool ! io @ map_path shared, source shared
walk : &Path -> &[String] -> &mut Vec<PathBuf> -> usize -> () ! io + diverge @ dir shared, names shared, found shared, depth shared
modified : &Path -> SystemTime ! io @ path shared
canonical : &Path -> PathBuf ! io @ path shared
with_suffix : &Path -> &str -> PathBuf @ path shared, suffix shared
MAX_DEPTH : usize
Mapped.source field
Mapped.generated field
Mapped.map field
Mapped.placed method
Mapped.line_of method
Mapped.lines_between method
Maps.roots field
Maps.sources field
Maps.generated field
Maps.add_root method
Maps.for_source method
Maps.for_generated method
Maps.load_generated method
Maps.resolve method
Maps.find_source method
Maps.new method
hash vh1:2d0b6936e25778724049a378b515a9786ee745d390b5ed5ad06c15300cb5ded0 MAX_DEPTH
hash vh1:cdb7cd6a2bc83f935f5738ed79f763289f7a944f034b64ab85ab6b570f27a736 Mapped
hash vh1:fd5607e99f1da66689f64f403cce4ad16207c3927a1d2880c0fb337aa7948a59 Mapped::placed
hash vh1:75640d6cefc927bda79f720da51314353e2504826babecf1f947cacef14d9a00 Mapped::line_of
hash vh1:1a29841d228f45fb48bb97e5461ef5f99428a3ec1ac6e508ac6d1f6a9e8d169e Mapped::lines_between
hash vh1:220d99acecb6ba99b3a31ff31c79375ba76aebc0398db1070cf22450f0daed35 Maps
hash vh1:729d8ab8c2d1e72a12131f4e7d34e5e15f42504266cecf45b8003306dc7e685f Maps::add_root
hash vh1:8b38edbefeb0ec522d7c623c929a63a0017343bbcfdc372d8a9c9185284aa20c Maps::for_source
hash vh1:c1aae5d6906405c6d20c1d9e75a3eafa091836b5cac453fdec530b49fe584e77 Maps::for_generated
hash vh1:793837639748eeea393ef4edfb47d6a787acca2890ef1a756e08566f0bc759bd Maps::new
hash vh1:29cfbbbc0ee7ebbc883e52b1135210707606e892d44f43d7c0f484b6a3244bd3 canonical
