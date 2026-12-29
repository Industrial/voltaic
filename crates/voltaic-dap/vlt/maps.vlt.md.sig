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
hash vh1:975a74e442de059488894638df07319d3763354a8670362a64ef219f25633306 MAX_DEPTH
hash vh1:cdb7cd6a2bc83f935f5738ed79f763289f7a944f034b64ab85ab6b570f27a736 Mapped
hash vh1:bb67957946bdd0b19669c4a7988f6c4a16c84810c3ed39298a079fed01b6d98e Mapped::placed
hash vh1:f4eb44f1e04052abffb5b8d7b578162f2aff3b57cd48467919a2845fa1155fdc Mapped::line_of
hash vh1:a6bd74d6c5648d879307c9a43b1d60c01fd0d411235bb8aa6678de44d88fbe53 Mapped::lines_between
hash vh1:220d99acecb6ba99b3a31ff31c79375ba76aebc0398db1070cf22450f0daed35 Maps
hash vh1:7c3cb41568d6296182922254e4860d2ce98f4d38a1817629d7e2ed3498de91ac Maps::add_root
hash vh1:1e0da2ce0cccec2cb3a3b3a2439bd12923004c124d6da2a2588fdedd29eaba01 Maps::for_source
hash vh1:97ca8732923f989bb1d7d123bf6dfea6d08e17f445616ee2a81bd95da6f4e69f Maps::for_generated
hash vh1:8200d1c96dc630598484ecf5f1414685a4573504f8ce06f8233822d95603f69a Maps::new
hash vh1:5920c888d49f187fd9756c472f04ce58cf88429bb022d0e5df0d582f2574adcc canonical
