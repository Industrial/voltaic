# voltaic 2 signature sidecar — generated, do not edit
manifest_edition : &Path -> Option<String> ! none + io + mut inside @ source shared
metadata_edition : &str -> Option<String> ! none + mut inside @ manifest shared
crate_edition : &Path -> Result<Edition, ParseFailure> ! fail ParseFailure + io + mut inside @ source shared
edition_key : &Path -> String ! io + mut inside @ source shared
parse_at : &Path -> &str -> Result<Program, ParseFailure> ! fail ParseFailure + io + mut inside @ source shared, text shared
