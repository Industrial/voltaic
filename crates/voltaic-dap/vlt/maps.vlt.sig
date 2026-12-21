# voltaic 2 signature sidecar — generated, do not edit
placed : Mapped -> usize -> Option<(usize, usize)> ! none + mut best @ it shared, line shared
line_of : Mapped -> usize -> Option<usize> ! none + mut n + diverge @ it shared, generated_line shared
lines_between : Mapped -> usize -> usize -> Vec<usize> @ it shared, first shared, last shared
add_root : Maps -> &Path -> () ! io @ it shared, root shared
for_source : Maps -> &Path -> Option<Mapped> ! none + io + mut best + diverge @ it shared, path shared
for_generated : Maps -> &Path -> Option<Mapped> ! none + io @ it shared, path shared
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
